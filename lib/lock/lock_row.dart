import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_sheet.dart';
import '../widgets/list_row.dart';
import 'phone_lock.dart';

/// Switches the app lock. Both ways need the fingerprint or PIN, so nobody
/// else can do it.
class LockRow extends StatefulWidget {
  const LockRow({super.key});

  @override
  State<LockRow> createState() => _LockRowState();
}

class _LockRowState extends State<LockRow> {
  bool _busy = false;

  Future<void> _toggle() async {
    if (_busy) return;
    _busy = true;
    final store = context.readStore;
    final on = !store.lockOn;
    try {
      if (await phoneHasLock()) {
        final title = on ? 'Turn on the app lock' : 'Turn off the app lock';
        if (!await askPhoneLock(title)) return;
      } else if (on) {
        if (mounted) {
          showNote(
            context,
            'Set a fingerprint or PIN in the settings of your phone first.',
          );
        }
        return;
      }
      await store.saveLock(on: on);
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final on = context.savedStore.lockOn;
    return MergeSemantics(
      child: Semantics(
        toggled: on,
        child: ListRow(
          icon: Icons.fingerprint_rounded,
          title: 'App lock',
          subtitle: 'Your fingerprint or phone PIN',
          showDivider: false,
          onTap: _toggle,
          trailing: ExcludeSemantics(
            child: IgnorePointer(
              child: Switch(
                value: on,
                onChanged: (_) {},
                activeTrackColor: AppColors.accent,
                activeThumbColor: AppColors.white,
                inactiveTrackColor: AppColors.iconCircle,
                inactiveThumbColor: AppColors.white,
                trackOutlineColor: const WidgetStatePropertyAll(
                  Colors.transparent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
