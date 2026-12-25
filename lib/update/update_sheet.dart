import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../app_version.dart';
import '../theme/app_theme.dart';
import '../widgets/app_sheet.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import 'app_updater.dart';

/// Offers [update]. Returns false when something else is already open on top.
bool showUpdateSheet(
  BuildContext context,
  AppUpdater updater,
  AppUpdate update,
) {
  if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
  showAppSheet<void>(
    context,
    title: 'Update to ${update.version}',
    builder: (_) => _UpdateSteps(updater: updater, update: update),
  );
  return true;
}

enum _Step { offer, permission, downloading, installing, notInstalled, failed }

class _UpdateSteps extends StatefulWidget {
  const _UpdateSteps({required this.updater, required this.update});

  final AppUpdater updater;
  final AppUpdate update;

  @override
  State<_UpdateSteps> createState() => _UpdateStepsState();
}

class _UpdateStepsState extends State<_UpdateSteps> {
  _Step _step = _Step.offer;
  int _received = 0;
  String _problem = '';
  DownloadHandle? _download;

  @override
  void dispose() {
    // Closing the sheet stops the download.
    _download?.cancel();
    super.dispose();
  }

  void _go(_Step step) {
    if (mounted) setState(() => _step = step);
  }

  /// Runs permission, download and install in order, showing any problem.
  Future<void> _start({bool askPermission = false}) async {
    final updater = widget.updater;
    try {
      final allowed = askPermission
          ? await updater.askToAllowInstalls()
          : await updater.canInstall();
      if (!mounted) return;
      if (!allowed) return _go(_Step.permission);

      final handle = _download = DownloadHandle();
      _received = 0;
      _go(_Step.downloading);
      final File apk = await updater.download(
        widget.update,
        handle: handle,
        onProgress: (received) {
          if (mounted) setState(() => _received = received);
        },
      );
      if (!mounted || handle.cancelled) return;

      _go(_Step.installing);
      await updater.install(apk);
      _go(_Step.notInstalled);
    } on UpdateException catch (e) {
      _problem = e.message;
      _go(_Step.failed);
    }
  }

  void _close() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppMotion.standard,
      curve: AppMotion.curve,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: AppMotion.standard,
        switchInCurve: AppMotion.curve,
        // Only the new step sets the height, so the sheet resizes smoothly.
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [
            for (final child in previous)
              Positioned(left: 0, right: 0, top: 0, child: child),
            ?current,
          ],
        ),
        child: KeyedSubtree(key: ValueKey(_step), child: _content()),
      ),
    );
  }

  Widget _content() => switch (_step) {
    _Step.offer => _StepLayout(
      message:
          'You have $appVersion. The download is ${_mb(widget.update.size)} MB.',
      details: _Changes(widget.update.changes),
      action: 'Update',
      onAction: _start,
      onClose: _close,
    ),
    _Step.permission => _StepLayout(
      message:
          'Android needs your permission before DIVIDE can install its own '
          'updates. You only do this once.',
      details: const _Changes([
        'Tap Open settings below.',
        'Turn on the switch, or choose Always allow.',
        'Press back to return here. The update then continues.',
      ], numbered: true),
      action: 'Open settings',
      onAction: () => _start(askPermission: true),
      onClose: _close,
    ),
    _Step.downloading => _StepLayout(
      message:
          'Downloading ${_mb(_received)} of ${_mb(widget.update.size)} MB. '
          'Keep DIVIDE open.',
      details: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: ProgressLine(value: _received / widget.update.size),
      ),
      closeLabel: 'Cancel',
      onClose: _close,
    ),
    _Step.installing => _StepLayout(
      message:
          'Tap Update on the Android screen. If Google Play Protect asks, tap '
          'Scan app. DIVIDE closes while it installs, so open it again '
          'afterwards.',
      onClose: _close,
    ),
    _Step.notInstalled => _StepLayout(
      message:
          'The update was not installed. Nothing has changed, and you can '
          'try again whenever you like.',
      action: 'Install',
      onAction: _start,
      onClose: _close,
    ),
    _Step.failed => _StepLayout(
      message: _problem,
      action: 'Try again',
      onAction: _start,
      onClose: _close,
    ),
  };

  static String _mb(int bytes) => (bytes / 1000000).toStringAsFixed(0);
}

class _StepLayout extends StatelessWidget {
  const _StepLayout({
    required this.message,
    required this.onClose,
    this.details,
    this.action,
    this.onAction,
    this.closeLabel = 'Later',
  });

  final String message;
  final Widget? details;
  final String? action;
  final VoidCallback? onAction;
  final String closeLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          message,
          style: appText(15, color: AppColors.mutedOnLight, height: 1.45),
        ),
        const SizedBox(height: 16),
        if (details case final details?) ...[
          details,
          const SizedBox(height: 16),
        ],
        if (action case final action?) ...[
          PrimaryButton(label: action, onTap: onAction),
          const SizedBox(height: 8),
        ],
        PrimaryButton.quiet(label: closeLabel, onTap: onClose),
      ],
    );
  }
}

/// Light grey tile with one line per change, or numbered steps.
class _Changes extends StatelessWidget {
  const _Changes(this.lines, {this.numbered = false});

  final List<String> lines;
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty) return const SizedBox.shrink();
    final style = appText(15, color: AppColors.ink, height: 1.4);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
      decoration: BoxDecoration(
        color: AppColors.tile,
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!numbered)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'What changed',
                style: appText(
                  13,
                  weight: FontWeight.w600,
                  color: AppColors.mutedOnLight,
                ),
              ),
            ),
          for (final (i, line) in lines.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    child: Text(numbered ? '${i + 1}.' : '•', style: style),
                  ),
                  Expanded(child: Text(line, style: style)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
