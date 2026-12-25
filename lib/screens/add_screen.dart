import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../widgets/app_sheet.dart';
import '../widgets/buttons.dart';
import '../widgets/keypad.dart';
import '../widgets/month_stepper.dart';
import '../widgets/pressable.dart';
import '../widgets/screen_header.dart';
import 'calculator_screen.dart';
import 'sheets.dart';

/// Adds extra income to the selected month.
class AddScreen extends StatefulWidget {
  const AddScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  AmountEntry _entry = const AmountEntry();
  String _note = '';

  Future<void> _editNote() async {
    final note = await showNoteSheet(context, _note);
    if (note != null && mounted) setState(() => _note = note);
  }

  Future<void> _calculate() async {
    final amount = await calculateAmount(
      context,
      month: context.readStore.selected,
      entry: _entry,
    );
    if (amount != null && mounted) setState(() => _entry = amount);
  }

  Future<void> _save() async {
    final store = context.readStore;
    final month = store.selected;
    final cents = _entry.cents;
    await store.addIncome(month, cents, _note);
    if (!mounted) return;
    setState(() {
      _entry = const AmountEntry();
      _note = '';
    });
    widget.onBack();
    final amount = formatMoney(cents, store.currency);
    showNote(context, '$amount added to ${month.label}.');
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final clearance = navBarClearance(context);
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Keys shrink on short phones so the amount always stays visible.
          final fixed = 12 + 4 * 6 + 8 + 56 + clearance;
          final keyHeight = ((constraints.maxHeight * 0.62 - fixed) / 4).clamp(
            38.0,
            60.0,
          );
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ScreenHeader(
                  title: 'Extra income',
                  leading: CircleIconButton(
                    icon: Icons.arrow_back_rounded,
                    label: 'Back to Home',
                    onTap: widget.onBack,
                  ),
                  trailing: CircleIconButton(
                    icon: Icons.calculate_outlined,
                    label: 'Calculator',
                    onTap: _calculate,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: MonthStepper(
                  month: store.selected,
                  onChanged: store.select,
                ),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _AmountDisplay(entry: _entry),
                    ),
                  ),
                ),
              ),
              _NotePill(note: _note, onTap: _editNote),
              const SizedBox(height: 12),
              Container(
                padding: EdgeInsets.fromLTRB(12, 12, 12, clearance),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
                ),
                child: Column(
                  children: [
                    AmountKeypad(
                      entry: _entry,
                      keyHeight: keyHeight,
                      onChanged: (entry) => setState(() => _entry = entry),
                    ),
                    const SizedBox(height: 8),
                    SaveButton(
                      label: 'Add extra income',
                      onSave: _entry.cents == 0 ? null : _save,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NotePill extends StatelessWidget {
  const _NotePill({required this.note, required this.onTap});

  final String note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width - 48,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: const ShapeDecoration(
          color: AppColors.cardRaised,
          shape: StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.edit_note_rounded,
              size: 20,
              color: AppColors.white,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                note.isEmpty ? 'Add a note' : note,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appText(
                  14,
                  weight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay({required this.entry});

  final AmountEntry entry;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          entry.display(context.store.currency),
          style: appText(
            52,
            weight: FontWeight.w600,
            letterSpacing: -1,
            color: entry.text.isEmpty ? AppColors.mutedOnDark : AppColors.white,
          ),
        ),
        Container(
          margin: const EdgeInsets.only(left: 8),
          width: 2,
          height: 46,
          color: AppColors.accent,
        ),
      ],
    );
  }
}
