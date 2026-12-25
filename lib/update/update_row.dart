import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_sheet.dart';
import '../widgets/list_row.dart';
import 'app_updater.dart';
import 'update_sheet.dart';

/// List row that looks for a new version when tapped.
class UpdateRow extends StatefulWidget {
  const UpdateRow({super.key, required this.updater, this.showDivider = true});

  final AppUpdater updater;
  final bool showDivider;

  @override
  State<UpdateRow> createState() => _UpdateRowState();
}

class _UpdateRowState extends State<UpdateRow> {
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
          : const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.mutedOnLight,
            ),
      showDivider: widget.showDivider,
      onTap: _checking ? null : _check,
    );
  }
}
