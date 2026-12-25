import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/backup.dart';
import '../theme/app_theme.dart';
import '../util/month.dart';
import '../widgets/app_sheet.dart';
import '../widgets/buttons.dart';
import '../widgets/warning_box.dart';
import 'backup_files.dart';

/// Explains where to keep the file, then saves it there.
Future<void> showBackupSheet(BuildContext context) async {
  final saved = await showAppSheet<bool>(
    context,
    title: 'Back up your data',
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Text(
          'DIVIDE puts a copy of everything into one file. Google Drive is a '
          'good place for it, because the file is still there if you lose '
          'your phone.',
        ),
        const SizedBox(height: 10),
        const _Text(
          'Anyone who has the file can read your amounts, so keep it private.',
        ),
        const SizedBox(height: 18),
        SaveButton(
          label: 'Choose where to save',
          onSave: () => _backUp(context),
        ),
      ],
    ),
  );
  if (saved == true && context.mounted) showNote(context, 'Backup saved.');
}

Future<void> _backUp(BuildContext context) async {
  final store = context.readStore;
  final day = '${dayId(store.todayDay)}';
  final date =
      '${day.substring(0, 4)}-${day.substring(4, 6)}-${day.substring(6)}';
  final bytes = await store.makeBackup();
  if (!await saveBackupFile('DIVIDE backup $date.divide', bytes)) return;
  await store.backupSaved();
  if (context.mounted) Navigator.pop(context, true);
}

/// Lets the owner choose a backup, shows what is in it, and asks before it
/// replaces anything.
Future<void> restoreFromBackup(BuildContext context) async {
  final Backup backup;
  try {
    final bytes = await openBackupFile();
    if (bytes == null) return;
    backup = await readBackup(bytes);
  } on BackupException catch (e) {
    if (context.mounted) showNote(context, e.message);
    return;
  } on PlatformException {
    if (context.mounted) {
      showNote(context, 'The file could not be opened. Please try again.');
    }
    return;
  }
  if (!context.mounted) return;
  final undo = await showAppSheet<Future<void> Function()>(
    context,
    title: 'Restore this backup?',
    builder: (_) => _RestoreForm(backup),
  );
  if (undo != null && context.mounted) {
    showNote(context, 'Your backup is restored.', onUndo: undo);
  }
}

class _RestoreForm extends StatefulWidget {
  const _RestoreForm(this.backup);

  final Backup backup;

  @override
  State<_RestoreForm> createState() => _RestoreFormState();
}

class _RestoreFormState extends State<_RestoreForm> {
  /// Read once, so the sheet does not change while it closes.
  late final _replaces = context.readStore.hasData;
  late final _now = _amount(
    context.readStore.monthCount,
    context.readStore.entryCount,
  );

  static String _amount(int months, int entries) =>
      '$months ${months == 1 ? 'month' : 'months'}, '
      '$entries ${entries == 1 ? 'entry' : 'entries'}';

  Future<void> _restore() async {
    final undo = await context.readStore.restore(widget.backup);
    if (mounted) Navigator.pop(context, undo);
  }

  @override
  Widget build(BuildContext context) {
    final (:data, :made) = widget.backup;
    // The same months and entries as the store counts.
    final months = {
      for (final month in data.months)
        if (month.salaryCents != null) month.id,
      for (final income in data.incomes) income.month,
      for (final divide in data.divides) divide.month,
      for (final entry in data.entries) entry.month,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.tile,
            borderRadius: BorderRadius.circular(AppRadius.tile),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Side(
                'In the backup of ${formatDay(made)} ${made.year}',
                _amount(
                  months.length,
                  data.entries.length + data.incomes.length,
                ),
              ),
              if (_replaces) ...[
                const SizedBox(height: 14),
                _Side('On this phone now', _now),
              ],
            ],
          ),
        ),
        if (_replaces) ...[
          const SizedBox(height: 12),
          const WarningBox(
            'The backup replaces everything that is in DIVIDE now.',
          ),
        ],
        const SizedBox(height: 18),
        SaveButton(
          label: _replaces ? 'Replace with the backup' : 'Restore',
          onSave: _restore,
        ),
        const SizedBox(height: 8),
        PrimaryButton.quiet(
          label: 'Cancel',
          onTap: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

class _Side extends StatelessWidget {
  const _Side(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: appText(13, color: AppColors.mutedOnLight)),
      const SizedBox(height: 3),
      Text(
        value,
        style: appText(16, weight: FontWeight.w700, color: AppColors.ink),
      ),
    ],
  );
}

class _Text extends StatelessWidget {
  const _Text(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: appText(15, color: AppColors.mutedOnLight, height: 1.45),
  );
}
