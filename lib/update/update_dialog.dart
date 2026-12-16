import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:v_meeting/app/version.dart';
import 'package:v_meeting/l10n/app_localizations.dart';
import 'package:v_meeting/update/release.dart';
import 'package:v_meeting/update/update_controller.dart';
import 'package:v_meeting/update/update_installer.dart';

/// Offers [release] and, when taken, downloads and installs it.
Future<void> showUpdateDialog(
  BuildContext context,
  Release release, {
  UpdateTarget? target,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) =>
      UpdateDialog(release: release, target: target ?? UpdateTarget.current()),
);

enum _Phase { offer, downloading, installing, failed }

class UpdateDialog extends ConsumerStatefulWidget {
  const UpdateDialog({super.key, required this.release, required this.target});

  final Release release;
  final UpdateTarget target;

  @override
  ConsumerState<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends ConsumerState<UpdateDialog> {
  var _phase = _Phase.offer;
  double? _progress;
  UpdateFailure? _failure;
  CancelToken? _cancel;

  ReleaseAsset? get _asset {
    final suffix = widget.target.suffix;
    return suffix == null ? null : widget.release.assetEndingWith(suffix);
  }

  @override
  void dispose() {
    _cancel?.cancel();
    super.dispose();
  }

  Future<void> _update() async {
    final asset = _asset;
    if (asset == null) {
      final page = widget.release.page;
      if (page != null) unawaited(UpdateInstaller.openPage(page));
      Navigator.of(context).pop();
      return;
    }
    final installer = ref.read(updateInstallerProvider);
    final cancel = _cancel = CancelToken();
    setState(() {
      _phase = _Phase.downloading;
      _progress = null;
    });
    try {
      final file = await installer.download(
        asset.url,
        asset.name,
        checksums: widget.release.checksums?.url,
        cancel: cancel,
        onProgress: (progress) {
          if (mounted) setState(() => _progress = progress);
        },
      );
      if (!mounted) return;
      setState(() => _phase = _Phase.installing);
      await installer.install(widget.target.kind, file);
      // Android's installer is up; elsewhere the app has ended.
      if (mounted) Navigator.of(context).pop();
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) return;
      _fail(UpdateFailure.download);
    } on UpdateException catch (error) {
      if (error.detail != null) debugPrint('Update: ${error.detail}');
      _fail(error.failure);
    } catch (error) {
      debugPrint('Update: $error');
      _fail(UpdateFailure.install);
    }
  }

  void _fail(UpdateFailure failure) {
    if (!mounted) return;
    setState(() {
      _phase = _Phase.failed;
      _failure = failure;
    });
  }

  void _stopDownload() {
    _cancel?.cancel();
    Navigator.of(context).pop();
  }

  String _hint(AppLocalizations l10n) {
    if (_asset == null) return l10n.updatePageHint;
    return switch (widget.target.kind) {
      UpdateKind.linuxPackage => l10n.updateLinuxHint,
      UpdateKind.windowsSetup => l10n.updateWindowsHint,
      UpdateKind.androidPackage => l10n.updateAndroidHint,
      UpdateKind.page => l10n.updatePageHint,
    };
  }

  String _failureText(AppLocalizations l10n) => switch (_failure) {
    UpdateFailure.download => l10n.updateFailedDownload,
    UpdateFailure.checksum => l10n.updateFailedChecksum,
    UpdateFailure.cancelledByUser => l10n.updateCancelled,
    UpdateFailure.installPermission => l10n.updateFailedPermission,
    _ => l10n.updateFailedInstall,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final release = widget.release;
    final page = release.page;
    final body = <Widget>[
      Text(l10n.updateCurrent(appVersion)),
      const SizedBox(height: 12),
      switch (_phase) {
        _Phase.offer => Text(_hint(l10n)),
        _Phase.downloading => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _progress == null
                  ? l10n.updateDownloading
                  : '${l10n.updateDownloading} ${(_progress! * 100).round()}%',
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: _progress),
          ],
        ),
        _Phase.installing => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.updateInstalling),
            const SizedBox(height: 8),
            const LinearProgressIndicator(),
          ],
        ),
        _Phase.failed => Text(
          _failureText(l10n),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      },
    ];
    return AlertDialog(
      key: const ValueKey('update-dialog'),
      icon: const Icon(Icons.system_update_alt),
      title: Text(l10n.updateAvailable(release.versionName)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: body,
      ),
      actions: switch (_phase) {
        _Phase.offer || _Phase.failed => [
          if (page != null)
            TextButton(
              key: const ValueKey('update-whats-new'),
              onPressed: () => unawaited(UpdateInstaller.openPage(page)),
              child: Text(l10n.updateWhatsNew),
            ),
          if (_phase == _Phase.offer)
            TextButton(
              key: const ValueKey('update-skip'),
              onPressed: () {
                unawaited(ref.read(updateProvider.notifier).skip(release));
                Navigator.of(context).pop();
              },
              child: Text(l10n.updateSkip),
            ),
          TextButton(
            key: const ValueKey('update-later'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.updateLater),
          ),
          FilledButton(
            key: const ValueKey('update-now'),
            onPressed: _update,
            child: Text(
              _phase == _Phase.failed
                  ? l10n.retry
                  : _asset == null
                  ? l10n.updateOpenPage
                  : l10n.updateNow,
            ),
          ),
        ],
        _Phase.downloading => [
          TextButton(
            key: const ValueKey('update-cancel'),
            onPressed: _stopDownload,
            child: Text(l10n.cancel),
          ),
        ],
        _Phase.installing => const [],
      },
    );
  }
}
