import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../util/month.dart';
import '../widgets/app_sheet.dart';
import '../widgets/buttons.dart';
import '../widgets/pressable.dart';

/// Lets the owner choose any month. Returns null when closed.
Future<Month?> showMonthSheet(BuildContext context, Month current) =>
    showAppSheet<Month>(
      context,
      title: 'Choose a month',
      builder: (_) => _MonthGrid(current: current),
    );

class _MonthGrid extends StatefulWidget {
  const _MonthGrid({required this.current});

  final Month current;

  @override
  State<_MonthGrid> createState() => _MonthGridState();
}

class _MonthGridState extends State<_MonthGrid> {
  late int _year = widget.current.year;

  void _step(int years) {
    final year = _year + years;
    if (Month(year, 1).isAllowed) setState(() => _year = year);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            CircleIconButton(
              icon: Icons.chevron_left_rounded,
              label: 'Year before',
              onLight: true,
              onTap: () => _step(-1),
            ),
            Expanded(
              child: Text(
                '$_year',
                textAlign: TextAlign.center,
                style: appText(
                  18,
                  weight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
            CircleIconButton(
              icon: Icons.chevron_right_rounded,
              label: 'Year after',
              onLight: true,
              onTap: () => _step(1),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (var row = 0; row < 4; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              spacing: 8,
              children: [
                for (var column = 1; column <= 3; column++)
                  Expanded(
                    child: _MonthTile(
                      month: Month(_year, row * 3 + column),
                      selected:
                          Month(_year, row * 3 + column) == widget.current,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _MonthTile extends StatelessWidget {
  const _MonthTile({required this.month, required this.selected});

  final Month month;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final total = context.store.record(month).total;
    final isToday = month == context.store.today;
    return Pressable(
      onTap: () => Navigator.pop(context, month),
      selected: selected,
      child: AnimatedContainer(
        duration: AppMotion.quick,
        height: 66,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : AppColors.tile,
          borderRadius: BorderRadius.circular(AppRadius.tile),
          border: isToday && !selected
              ? Border.all(color: AppColors.accent, width: 1.5)
              : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Text(
                month.short,
                style: appText(
                  15,
                  weight: FontWeight.w600,
                  color: selected ? AppColors.white : AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                total == 0 ? '–' : compactMoney(total),
                style: appText(
                  12,
                  color: selected ? AppColors.white : AppColors.mutedOnLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
