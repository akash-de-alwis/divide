import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/cards.dart';
import '../widgets/dark_pill.dart';
import 'backup_sheets.dart';

/// A quiet card on Home, about once a month, that suggests a backup. It opens
/// and closes smoothly and takes no space in between.
class BackupReminder extends StatelessWidget {
  const BackupReminder({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.savedStore;
    return AnimatedSize(
      duration: AppMotion.standard,
      curve: AppMotion.curve,
      alignment: Alignment.topCenter,
      child: store.backupDue
          ? Padding(
              padding: const EdgeInsets.only(top: 14),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Time for a backup',
                      style: appText(
                        16,
                        weight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      store.lastBackup == null
                          ? 'Your data is only on this phone. A backup keeps '
                                'it safe if you lose the phone.'
                          : 'Your last backup is about a month old.',
                      style: appText(
                        13,
                        color: AppColors.mutedOnDark,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        DarkPill(
                          icon: Icons.cloud_upload_outlined,
                          label: 'Back up',
                          selected: true,
                          onTap: () => showBackupSheet(context),
                        ),
                        DarkPill(label: 'Later', onTap: store.remindLater),
                      ],
                    ),
                  ],
                ),
              ),
            )
          : const SizedBox(width: double.infinity),
    );
  }
}
