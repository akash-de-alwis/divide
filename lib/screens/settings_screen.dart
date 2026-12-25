import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../app_version.dart';
import '../theme/app_theme.dart';
import '../update/app_updater.dart';
import '../update/update_sheet.dart';
import '../util/money.dart';
import '../widgets/app_sheet.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/list_row.dart';
import '../widgets/screen_header.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.onBack,
    required this.updater,
  });

  final VoidCallback onBack;
  final AppUpdater updater;

  static const _chevron = Icon(
    Icons.chevron_right_rounded,
    color: AppColors.mutedOnLight,
  );

  @override
  Widget build(BuildContext context) {
    final refreshRate = View.of(context).display.refreshRate.round();
    void preview() => showPreviewNote(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 4,
        16,
        navBarClearance(context),
      ),
      children: [
        ScreenHeader(
          title: 'Settings',
          leading: CircleIconButton(
            icon: Icons.arrow_back_rounded,
            label: 'Back to Home',
            onTap: onBack,
          ),
        ),
        const SizedBox(height: 12),
        AppCard.white(
          child: Column(
            children: [
              const CardHeader(title: 'Money'),
              ListRow(
                icon: Icons.payments_outlined,
                title: 'Currency',
                subtitle: 'Symbol shown with amounts',
                value: currencySymbol,
                trailing: _chevron,
                onTap: preview,
              ),
              ListRow(
                icon: Icons.event_outlined,
                title: 'Month starts on',
                subtitle: 'Usually your payday',
                value: '1st',
                trailing: _chevron,
                showDivider: false,
                onTap: preview,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AppCard.white(
          child: Column(
            children: [
              const CardHeader(title: 'App'),
              const ListRow(
                icon: Icons.info_outline_rounded,
                title: 'Version',
                subtitle: 'Design preview with sample data',
                value: appVersion,
              ),
              _UpdateRow(updater: updater),
              ListRow(
                icon: Icons.speed_rounded,
                title: 'Screen speed',
                subtitle: 'The fastest your phone offers',
                value: '$refreshRate Hz',
              ),
              ListRow(
                icon: Icons.description_outlined,
                title: 'Licences',
                subtitle: 'Font and software used in the app',
                trailing: _chevron,
                showDivider: false,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'DIVIDE',
                  applicationVersion: appVersion,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UpdateRow extends StatefulWidget {
  const _UpdateRow({required this.updater});

  final AppUpdater updater;

  @override
  State<_UpdateRow> createState() => _UpdateRowState();
}

class _UpdateRowState extends State<_UpdateRow> {
  bool _checking = false;

  Future<void> _check() async {
    setState(() => _checking = true);
    try {
      final update = await widget.updater.check();
      if (!mounted) return;
      if (update == null) {
        showNote(context, 'You have the newest version.');
      } else {
        showUpdateSheet(context, widget.updater, update);
      }
    } on UpdateException catch (e) {
      if (mounted) showNote(context, e.message);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListRow(
      icon: Icons.system_update_rounded,
      title: 'Check for updates',
      subtitle: _checking ? 'Checking...' : 'Also checked once a day',
      trailing: _checking
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : SettingsScreen._chevron,
      onTap: _checking ? null : _check,
    );
  }
}

/// Adds the bundled font's licence to the licences page.
void registerFontLicence() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Plus Jakarta Sans'], text);
  });
}
