import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:v_meeting/desktop/share_overlay.dart';
import 'package:v_meeting/l10n/app_localizations.dart';
import 'package:v_meeting/meeting/annotation/annotation_board.dart';
import 'package:v_meeting/meeting/annotation/annotation_layer.dart';
import 'package:v_meeting/meeting/annotation/annotation_tools.dart';
import 'package:v_meeting/meeting/meeting_session.dart';
import 'package:v_meeting/widgets/glass.dart';
import 'package:window_manager/window_manager.dart';

/// What the window shows while this computer shares its screen: the
/// sharing bar, and in [ShareWindowMode.cover] the drawings over the whole
/// screen.
class SharingScreenView extends StatefulWidget {
  const SharingScreenView({
    super.key,
    required this.session,
    required this.window,
    required this.onToggleMicrophone,
    required this.onBackToMeeting,
    this.onHide,
  });

  final MeetingSession session;
  final ShareWindow window;
  final VoidCallback onToggleMicrophone;
  final VoidCallback onBackToMeeting;

  /// Puts the bar away while the sharing goes on; null offers no such thing.
  final VoidCallback? onHide;

  @override
  State<SharingScreenView> createState() => _SharingScreenViewState();
}

class _SharingScreenViewState extends State<SharingScreenView> {
  final _barKey = GlobalKey();

  /// Where the bar sits on the covered screen; null for the bottom left.
  Offset? _barAt;
  List<Rect>? _sentRegion = const [];

  AnnotationController get _annotations => widget.session.annotations;
  bool get _covering => widget.window.mode == ShareWindowMode.cover;

  @override
  void initState() {
    super.initState();
    _annotations.addListener(_onChanged);
  }

  @override
  void dispose() {
    _annotations.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  /// Clicks reach the bar only, unless the pen or eraser is in hand: then
  /// the whole screen is the drawing's.
  void _updateRegion() {
    if (!_covering || !mounted) return;
    List<Rect>? region;
    if (_annotations.tool == AnnotationTool.none) {
      final box = _barKey.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return;
      // Where the bar is on screen, scaled down or not.
      region = [
        MatrixUtils.transformRect(
          box.getTransformTo(null),
          Offset.zero & box.size,
        ),
      ];
    }
    if (_sameRegion(region, _sentRegion)) return;
    _sentRegion = region;
    unawaited(widget.window.setInteractiveRegion(region));
  }

  static bool _sameRegion(List<Rect>? a, List<Rect>? b) {
    if (a == null || b == null) return a == b;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// The pen covers the screen where the window can; elsewhere (a shared
  /// window, Linux without a see-through window) it is the meeting's
  /// picture of the screen that is drawn on.
  bool get _canCover =>
      ShareWindow.canCover &&
      !(widget.session.screenShareChoice?.isWindow ?? false);

  void _toggleTools() {
    if (_annotations.tool != AnnotationTool.none) {
      _annotations.setTool(AnnotationTool.none);
      return;
    }
    _annotations.setTool(AnnotationTool.pen);
    if (!_canCover) widget.onBackToMeeting();
  }

  /// Sizes the bar's own window to the bar.
  void _fitBar() {
    if (_covering || !mounted) return;
    final box = _barKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    unawaited(widget.window.fitBar(box.size + const Offset(8, 8)));
  }

  void _drag(DragUpdateDetails details, Size screen) {
    final box = _barKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final start = _barAt ?? box.localToGlobal(Offset.zero);
    final next = start + details.delta;
    setState(
      () => _barAt = Offset(
        next.dx.clamp(0.0, screen.width - box.size.width),
        next.dy.clamp(0.0, screen.height - box.size.height),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateRegion();
      _fitBar();
    });
    final bar = ShareControlBar(
      key: _barKey,
      session: widget.session,
      penTools: _covering,
      toolsOpen:
          _covering &&
          _annotations.tool != AnnotationTool.none &&
          _annotations.canDraw,
      visibleToOthers:
          !widget.window.excludedFromCapture &&
          !(widget.session.screenShareChoice?.isWindow ?? false),
      onToggleTools: _toggleTools,
      onToggleMicrophone: widget.onToggleMicrophone,
      onBackToMeeting: widget.onBackToMeeting,
      onHide: widget.onHide,
      onDragStart: _covering ? null : () => windowManager.startDragging(),
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screen = constraints.biggest;
          if (!_covering) {
            // A small window of its own, sized to the bar: see-through
            // around its round ends where the window can be.
            return ColoredBox(
              color: ShareWindow.seeThrough ? Colors.transparent : glassSmoke,
              child: OverflowBox(
                minWidth: 0,
                maxWidth: double.infinity,
                minHeight: 0,
                maxHeight: double.infinity,
                child: bar,
              ),
            );
          }
          final at = _barAt;
          return Stack(
            children: [
              Positioned.fill(child: AnnotationLayer(controller: _annotations)),
              if (at == null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    // A narrow screen gets a smaller bar, not a cut one.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _movable(bar, screen),
                    ),
                  ),
                )
              else
                Positioned(
                  left: at.dx,
                  top: at.dy,
                  child: _movable(bar, screen),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _movable(Widget bar, Size screen) => GestureDetector(
    behavior: HitTestBehavior.deferToChild,
    onPanUpdate: (details) => _drag(details, screen),
    child: bar,
  );
}

/// Microphone, camera, computer audio, drawing, back to the meeting and
/// stop: what the person sharing needs while the meeting is out of sight.
class ShareControlBar extends StatelessWidget {
  const ShareControlBar({
    super.key,
    required this.session,
    required this.penTools,
    required this.toolsOpen,
    required this.visibleToOthers,
    required this.onToggleTools,
    required this.onToggleMicrophone,
    required this.onBackToMeeting,
    this.onHide,
    this.onDragStart,
  });

  final MeetingSession session;

  /// Whether the pen can draw on the screen itself.
  final bool penTools;
  final bool toolsOpen;

  /// Whether the bar shows in the shared picture.
  final bool visibleToOthers;
  final VoidCallback onToggleTools;
  final VoidCallback onToggleMicrophone;
  final VoidCallback onBackToMeeting;
  final VoidCallback? onHide;

  /// Moves the bar's window; null when the bar moves on the screen itself.
  final VoidCallback? onDragStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final micLocked = session.microphoneLocked;
    final micOn = session.isMicEnabled && !micLocked;
    final cameraOn = session.isCameraEnabled;
    final computerAudio = session.computerAudioShared;
    final annotations = session.annotations;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Tooltip(
          message: l10n.shareBarMove,
          child: GestureDetector(
            onPanStart: onDragStart == null ? null : (_) => onDragStart!(),
            child: const MouseRegion(
              cursor: SystemMouseCursors.move,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                child: Icon(
                  Icons.drag_indicator_rounded,
                  color: Colors.white54,
                ),
              ),
            ),
          ),
        ),
        _BarButton(
          key: const ValueKey('share-bar-microphone'),
          icon: micLocked
              ? Icons.lock_rounded
              : micOn
              ? Icons.mic_rounded
              : Icons.mic_off_rounded,
          tooltip: micOn ? l10n.muteMicrophone : l10n.unmuteMicrophone,
          off: !micOn,
          onPressed: onToggleMicrophone,
        ),
        _BarButton(
          key: const ValueKey('share-bar-camera'),
          icon: cameraOn ? Icons.videocam_rounded : Icons.videocam_off_rounded,
          tooltip: cameraOn ? l10n.turnCameraOff : l10n.turnCameraOn,
          off: !cameraOn,
          onPressed: () => unawaited(session.toggleCamera()),
        ),
        _BarButton(
          key: const ValueKey('share-bar-computer-audio'),
          icon: computerAudio == true
              ? Icons.volume_up_rounded
              : Icons.volume_off_rounded,
          tooltip: computerAudio == null
              ? l10n.computerAudioUnavailable
              : computerAudio
              ? l10n.computerAudioOn
              : l10n.computerAudioOff,
          off: computerAudio != true,
          onPressed: computerAudio == null
              ? null
              : () => unawaited(session.setComputerAudioShared(!computerAudio)),
        ),
        if (annotations.canDraw)
          _BarButton(
            key: const ValueKey('share-bar-draw'),
            icon: Icons.draw_rounded,
            tooltip: toolsOpen ? l10n.annotationDone : l10n.annotationDraw,
            selected: toolsOpen,
            onPressed: onToggleTools,
          ),
        if (visibleToOthers)
          Tooltip(
            message: l10n.shareBarVisibleToOthers,
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(
                Icons.visibility_rounded,
                color: Colors.amberAccent,
                size: 20,
              ),
            ),
          ),
        if (onHide != null)
          _BarButton(
            key: const ValueKey('share-bar-hide'),
            icon: Icons.visibility_off_rounded,
            tooltip: l10n.shareBarHide,
            onPressed: onHide,
          ),
        const SizedBox(width: 4),
        TextButton.icon(
          key: const ValueKey('share-bar-back'),
          onPressed: onBackToMeeting,
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          icon: const Icon(Icons.open_in_full_rounded, size: 18),
          label: Text(l10n.shareBarBackToMeeting),
        ),
        FilledButton.icon(
          key: const ValueKey('share-bar-stop'),
          onPressed: session.changingScreenShare
              ? null
              : () => unawaited(session.stopScreenShare()),
          style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
          icon: const Icon(Icons.stop_screen_share_rounded, size: 18),
          label: Text(l10n.stopScreenSharing),
        ),
      ],
    );
    return GlassSurface(
      radius: 24,
      blur: true,
      tint: glassSmoke,
      // In a window of its own the shadow would be cut at the edges.
      shadow: penTools,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          row,
          if (toolsOpen)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: AnnotationTools(controller: annotations, pen: penTools),
            ),
        ],
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.off = false,
    this.selected = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool off;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      color: Colors.white,
      disabledColor: Colors.white38,
      style: IconButton.styleFrom(
        backgroundColor: selected
            ? const Color(0xFF8A5CFF)
            : off
            ? Colors.redAccent.withValues(alpha: 0.35)
            : Colors.white10,
      ),
      icon: Icon(icon, size: 22),
    );
  }
}
