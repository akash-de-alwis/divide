import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../app_version.dart';
import '../backup/backup_sheets.dart';
import '../data/app_store.dart';
import '../lock/lock_row.dart';
import '../theme/app_theme.dart';
import '../update/app_updater.dart';
import '../update/update_row.dart';
import '../util/month.dart';
import '../util/screen_speed.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/list_row.dart';
import '../widgets/screen_header.dart';
import 'sheets.dart';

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
    final store = context.store;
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
              const CardHeader(title: 'You'),
              ListRow(
                icon: Icons.person_outline_rounded,
                title: 'Name',
                subtitle: store.name,
                trailing: _chevron,
                onTap: () => showNameSheet(context),
              ),
              ListRow(
                icon: Icons.payments_outlined,
                title: 'Currency',
                subtitle: 'Symbol shown with amounts',
                value: store.currency,
                trailing: _chevron,
                showDivider: false,
                onTap: () => showCurrencySheet(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        AppCard.white(
          child: Column(
            children: [
              const CardHeader(title: 'Your data'),
              ListRow(
                icon: Icons.cloud_upload_outlined,
                title: 'Back up',
                subtitle: switch (store.lastBackup) {
                  final day? => 'Last: ${shortDay(day, store.todayDay)}',
                  null => 'No backup yet',
                },
                trailing: _chevron,
                onTap: () => showBackupSheet(context),
              ),
              ListRow(
                icon: Icons.settings_backup_restore_rounded,
                title: 'Restore a backup',
                subtitle: 'From a file you saved before',
                trailing: _chevron,
                onTap: () => restoreFromBackup(context),
              ),
              const LockRow(),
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
                subtitle: 'The one installed now',
                value: appVersion,
              ),
              UpdateRow(updater: updater),
              const _SpeedRow(),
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

/// The refresh rate the screen has right now. It changes while watching, for
/// example when the battery saver is switched on.
class _SpeedRow extends StatelessWidget {
  const _SpeedRow();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: screenSpeed,
    builder: (context, speed, _) {
      final now = speed?.now ?? View.of(context).display.refreshRate.round();
      final highest = speed?.highest ?? now;
      return ListRow(
        icon: Icons.speed_rounded,
        title: 'Screen speed',
        // Phones round differently, such as 119 for 120.
        subtitle: now >= highest - 2
            ? 'The fastest your phone offers'
            : 'Your phone can do $highest Hz',
        value: '$now Hz',
      );
    },
  );
}

/// Adds the bundled font's licence to the licences page.
void registerFontLicence() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Plus Jakarta Sans'], text);
  });
}
