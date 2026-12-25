import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../widgets/app_sheet.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/keypad.dart';
import '../widgets/list_row.dart';
import '../widgets/pressable.dart';
import '../widgets/screen_header.dart';
import 'sheets.dart';

class AddScreen extends StatefulWidget {
  const AddScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  AmountEntry _entry = const AmountEntry();
  DivideChoice _choice = (
    divide: sampleDivides.first,
    item: sampleDivides.first.items.first,
  );

  Future<void> _pickDivide() async {
    final choice = await showDividePicker(context);
    if (choice != null && mounted) setState(() => _choice = choice);
  }

  void _save() {
    setState(() => _entry = const AmountEntry());
    showPreviewNote(context);
  }

  @override
  Widget build(BuildContext context) {
    final clearance = navBarClearance(context);
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Keys shrink on short phones so the amount always stays visible.
          final fixed = 12 + 4 * 6 + 8 + 56 + clearance;
          final keyHeight = ((constraints.maxHeight * 0.64 - fixed) / 4).clamp(
            38.0,
            60.0,
          );
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ScreenHeader(
                  title: 'Add spending',
                  leading: CircleIconButton(
                    icon: Icons.arrow_back_rounded,
                    label: 'Back to Home',
                    onTap: widget.onBack,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _DivideSelector(choice: _choice, onTap: _pickDivide),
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
                    PrimaryButton(
                      label: 'Add spending',
                      onTap: _entry.cents == 0 ? null : _save,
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

class _DivideSelector extends StatelessWidget {
  const _DivideSelector({required this.choice, required this.onTap});

  final DivideChoice choice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: AppCard(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            IconCircle(
              icon: choice.divide.icon,
              size: 44,
              background: AppColors.cardRaised,
              foreground: AppColors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    choice.item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: appText(
                      15,
                      weight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${choice.divide.name} • '
                    '${formatMoney(choice.item.planned - choice.item.spent)} left',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: appText(12, color: AppColors.mutedOnDark),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.mutedOnDark,
            ),
            const SizedBox(width: 8),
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
          entry.display,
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
