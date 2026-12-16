import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:v_meeting/app/rounded_window.dart';
import 'package:window_manager/window_manager.dart';

/// How the app's window looks while this computer shares its screen.
enum ShareWindowMode {
  /// The usual meeting window.
  normal,

  /// See-through over the whole shared screen, with the sharing bar on it
  /// and the drawings under the pen.
  cover,

  /// Only the sharing bar, in a small window that stays on top.
  bar,
}

/// Turns the app's one window into the sharing bar and back.
///
/// The window is kept out of the shared picture where the system allows it
/// (Windows 10 2004 and later). Linux has no such thing: there the bar and
/// the drawings are in the picture when the whole screen is shared.
class ShareWindow {
  ShareWindow({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('reisub_meeting/share_overlay');

  final MethodChannel _channel;

  /// Whether the window is the sharing bar now; the title bar that slides
  /// in at the top and the rounded corners step aside meanwhile.
  static final active = ValueNotifier<bool>(false);

  /// The small window of [ShareWindowMode.bar], in logical pixels.
  static const barSize = Size(720, 120);

  static bool get _windows =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;
  static bool get _linux =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;

  /// Whether this desktop can have the bar at all.
  static bool get supported => _windows || _linux;

  /// Whether the window can lie see-through over the screen: always on
  /// Windows, and on Linux only where the window is see-through already
  /// (Wayland; see linux/runner/my_application.cc).
  static bool get canCover => _windows || RoundedWindow.supported;

  /// Linux covers the screen only while the pen or eraser is in hand: a
  /// click through it raises the window underneath on GNOME, so the cover
  /// would not stay. The rest of the time it is the small bar.
  static bool get coversOnlyWhileDrawing => !_windows;

  /// Whether the window is see-through, so the bar alone shows.
  static bool get seeThrough => RoundedWindow.supported;

  ShareWindowMode mode = ShareWindowMode.normal;

  /// Whether the system keeps the window out of the shared picture.
  bool excludedFromCapture = false;

  Rect? _savedBounds;
  bool _savedMaximized = false;
  Future<void> _queue = Future.value();

  /// Runs window changes one after another: a later change waits for an
  /// earlier one to finish.
  Future<void> _serial(Future<void> Function() change) {
    final next = _queue.then((_) => change()).catchError((Object error) {
      debugPrint('Sharing bar: $error');
    });
    _queue = next;
    return next;
  }

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      return null;
    }
  }

  /// Covers the shared screen ([screenId] from the screen picker) or shows
  /// only the bar.
  Future<void> enter(ShareWindowMode next, {String? screenId}) => _serial(
    () async {
      if (!supported || next == ShareWindowMode.normal || next == mode) return;
      if (mode == ShareWindowMode.normal) {
        _savedMaximized = await windowManager.isMaximized();
        if (_savedMaximized) await windowManager.unmaximize();
        _savedBounds = await windowManager.getBounds();
      }
      active.value = true;
      await windowManager.setAlwaysOnTop(true);
      if (next == ShareWindowMode.cover) {
        await _invoke<void>('setTransparent', true);
        if (_windows) {
          // Full screen covers the monitor the window is on: first onto
          // the shared one.
          if (screenId != null) {
            await _invoke<bool>('moveToScreen', {'screenId': screenId});
          }
          await windowManager.setFullScreen(true);
        } else {
          // A full-screen window shows black on GNOME; a maximized one
          // stays see-through.
          await windowManager.maximize();
        }
      } else {
        if (mode == ShareWindowMode.cover) {
          await _invoke<void>('setInteractiveRegion', null);
          if (_windows) {
            await windowManager.setFullScreen(false);
            await _invoke<void>('setTransparent', false);
          } else {
            await windowManager.unmaximize();
          }
        } else if (!_windows) {
          // No frame or shadow around the bar.
          await _invoke<void>('setTransparent', true);
        }
        await windowManager.setSize(_barSize);
        await windowManager.setAlignment(barAlignment);
        _barPlaced = false;
      }
      excludedFromCapture =
          await _invoke<bool>('setExcludedFromCapture', true) ?? false;
      mode = next;
      await windowManager.show();
    },
  );

  /// Gives the window back to the meeting, as it was.
  Future<void> leave() => _serial(() async {
    if (mode == ShareWindowMode.normal) return;
    final was = mode;
    mode = ShareWindowMode.normal;
    await _invoke<void>('setInteractiveRegion', null);
    await _invoke<void>('setExcludedFromCapture', false);
    if (was == ShareWindowMode.cover && _windows) {
      await windowManager.setFullScreen(false);
    } else if (was == ShareWindowMode.cover) {
      await windowManager.unmaximize();
    }
    await _invoke<void>('setTransparent', false);
    await windowManager.setAlwaysOnTop(false);
    final bounds = _savedBounds;
    if (bounds != null) await windowManager.setBounds(bounds);
    if (_savedMaximized) await windowManager.maximize();
    excludedFromCapture = false;
    active.value = false;
    await windowManager.show();
    await windowManager.focus();
  });

  /// Done once every window change asked for so far is.
  Future<void> get settled => _queue;

  Size _barSize = barSize;
  bool _barPlaced = false;

  /// Where the bar goes on the screen: the bottom left corner.
  static const barAlignment = Alignment.bottomLeft;

  /// Sizes the bar's window to the bar, as wide as its buttons need.
  Future<void> fitBar(Size size) => _serial(() async {
    if ((size.width - _barSize.width).abs() < 1 &&
        (size.height - _barSize.height).abs() < 1) {
      return;
    }
    _barSize = size;
    if (mode != ShareWindowMode.bar) return;
    await windowManager.setSize(size);
    // Into the corner once it has its size; after that it stays where the
    // person moves it. (Wayland lets no app place its window.)
    if (!_barPlaced) {
      _barPlaced = true;
      await windowManager.setAlignment(barAlignment);
    }
  });

  /// Where clicks land on the window, in logical pixels within it; the
  /// rest of the screen keeps working underneath. Null takes them all.
  Future<void> setInteractiveRegion(List<Rect>? rects) => _serial(() async {
    if (mode != ShareWindowMode.cover) return;
    await _invoke<void>(
      'setInteractiveRegion',
      rects == null
          ? null
          : [
              for (final rect in rects)
                [rect.left, rect.top, rect.width, rect.height],
            ],
    );
  });
}
