import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../widgets/bar_chart.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/list_row.dart';
import '../widgets/period_switch.dart';
import '../widgets/screen_header.dart';
import 'sheets.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  static const _periods = [sampleWeeks, sampleMonths, sampleYears];

  int _period = 1;
  int _selected = sampleMonths.length - 1;

  @override
  Widget build(BuildContext context) {
    final data = _periods[_period];
    final current = data[_selected];
    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 4,
        16,
        navBarClearance(context),
      ),
      children: [
        ScreenHeader(
          title: 'Report',
          leading: CircleIconButton(
            icon: Icons.arrow_back_rounded,
            label: 'Back to Home',
            onTap: widget.onBack,
          ),
          trailing: CircleIconButton(
            icon: Icons.calendar_today_rounded,
            label: 'Choose month',
            onTap: () => showMonthSheet(context),
          ),
        ),
        const SizedBox(height: 10),
        // The switch overlaps the top edge of the chart card.
        Stack(
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 29),
              child: AppCard.white(
                padding: const EdgeInsets.fromLTRB(14, 42, 14, 20),
                child: BarChart(
                  key: ValueKey(_period),
                  data: data,
                  selected: _selected,
                  incomeLabel: _period == 0 ? 'Salary share' : 'Salary',
                  onSelect: (i) => setState(() => _selected = i),
                ),
              ),
            ),
            PeriodSwitch(
              index: _period,
              onSelect: (i) => setState(() {
                _period = i;
                _selected = _periods[i].length - 1;
              }),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _Breakdown(period: current),
      ],
    );
  }
}

/// Two-column grid of what each divide used in the selected period.
class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.period});

  final PeriodTotals period;

  @override
  Widget build(BuildContext context) {
    final shares = shareAcrossDivides(period.spent);
    final tiles = [
      for (final (i, divide) in sampleDivides.indexed)
        _BreakdownTile(divide: divide, cents: shares[i], total: period.spent),
    ];
    return AppCard.white(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 14),
            child: CardHeader(
              title: 'Where it went',
              trailing: Text(
                period.long,
                style: appText(13, color: AppColors.mutedOnLight),
              ),
            ),
          ),
          for (var i = 0; i < tiles.length; i += 2)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(child: tiles[i]),
                  Expanded(
                    child: i + 1 < tiles.length
                        ? tiles[i + 1]
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BreakdownTile extends StatelessWidget {
  const _BreakdownTile({
    required this.divide,
    required this.cents,
    required this.total,
  });

  final Divide divide;
  final int cents;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.tile,
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconCircle(
            icon: divide.icon,
            size: 40,
            background: AppColors.ink,
            foreground: AppColors.white,
          ),
          const SizedBox(height: 12),
          Text(
            divide.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appText(15, weight: FontWeight.w600, color: AppColors.ink),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                '${percentOf(cents, total)}%',
                style: appText(12.5, color: AppColors.mutedOnLight),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    formatMoney(cents),
                    style: appText(
                      14,
                      weight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
