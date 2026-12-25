import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/month_record.dart';
import '../theme/app_theme.dart';
import '../util/chart_window.dart';
import '../util/money.dart';
import '../util/month.dart';
import '../widgets/bar_chart.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/empty_card.dart';
import '../widgets/list_row.dart';
import '../widgets/period_switch.dart';
import '../widgets/screen_header.dart';
import 'month_sheet.dart';

/// Income of each month or year. Choosing a month also moves Home to it.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  bool _byYear = false;

  Future<void> _chooseMonth() async {
    final store = context.readStore;
    final month = await showMonthSheet(context, store.selected);
    if (month != null) store.select(month);
  }

  void _selectYear(int year) {
    final store = context.readStore;
    store.select(Month(year, store.selected.month));
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final filled = [
      for (final record in store.records)
        if (record.total > 0) record,
    ]..sort((a, b) => a.month.compareTo(b.month));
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
            onTap: _chooseMonth,
          ),
        ),
        const SizedBox(height: 10),
        if (filled.isEmpty)
          const EmptyCard(
            icon: Icons.bar_chart_rounded,
            title: 'Nothing to report yet',
            text: 'Add a salary on Home and it will appear here.',
          )
        else ...[
          // The switch overlaps the top edge of the chart card.
          Stack(
            alignment: Alignment.topCenter,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 29),
                child: AppCard.white(
                  padding: const EdgeInsets.fromLTRB(14, 42, 14, 20),
                  child: _byYear
                      ? _yearChart(store, filled)
                      : _monthChart(store, filled),
                ),
              ),
              PeriodSwitch(
                options: const [('M', 'Months'), ('Y', 'Years')],
                index: _byYear ? 1 : 0,
                onSelect: (i) => setState(() => _byYear = i == 1),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _byYear ? _yearSummary(store) : _monthSummary(store),
        ],
      ],
    );
  }

  Widget _monthChart(AppStore store, List<MonthRecord> filled) {
    final newest = filled.last.month.compareTo(store.today) > 0
        ? filled.last.month
        : store.today;
    final window = chartWindow(
      oldest: filled.first.month.ordinal,
      newest: newest.ordinal,
      selected: store.selected.ordinal,
      least: 6,
    );
    final months = [
      for (var i = window.first; i <= window.last; i++) Month.fromOrdinal(i),
    ];
    return BarChart(
      key: ValueKey((window, 'months')),
      totalLabel: 'Total income',
      partLabel: 'Extra income',
      data: [
        for (final month in months)
          ChartBar(
            short: month.short,
            long: month.label,
            total: store.record(month).total,
            part: store.record(month).extra,
          ),
      ],
      selected: months.indexOf(store.selected),
      onSelect: (i) => store.select(months[i]),
    );
  }

  Widget _yearChart(AppStore store, List<MonthRecord> filled) {
    final window = chartWindow(
      oldest: filled.first.month.year,
      newest: filled.last.month.year,
      selected: store.selected.year,
      least: 4,
    );
    return BarChart(
      key: ValueKey((window, 'years')),
      totalLabel: 'Total income',
      partLabel: 'Extra income',
      data: [
        for (var year = window.first; year <= window.last; year++)
          if (_yearOf(store, year) case final sums)
            ChartBar(
              short: '$year',
              long: 'Year $year',
              total: sums.total,
              part: sums.extra,
            ),
      ],
      selected: store.selected.year - window.first,
      onSelect: (i) => _selectYear(window.first + i),
    );
  }

  static IncomeSummary _yearOf(AppStore store, int year) =>
      IncomeSummary(store.records.where((r) => r.month.year == year));

  Widget _monthSummary(AppStore store) {
    final month = store.selected;
    final before = month + -1;
    final earlier = store.record(before).total;
    return _Summary(
      title: month.label,
      sums: IncomeSummary([store.record(month)]),
      last: _Tile(
        icon: Icons.compare_arrows_rounded,
        title: 'Against ${before.short}',
        cents: earlier == 0 ? null : store.record(month).total - earlier,
        showPlus: true,
      ),
    );
  }

  Widget _yearSummary(AppStore store) {
    final sums = _yearOf(store, store.selected.year);
    return _Summary(
      title: 'Year ${store.selected.year}',
      sums: sums,
      last: _Tile(
        icon: Icons.functions_rounded,
        title: 'Average month',
        cents: sums.average,
      ),
    );
  }
}

/// Two-column grid of the income in the selected period.
class _Summary extends StatelessWidget {
  const _Summary({required this.title, required this.sums, required this.last});

  final String title;
  final IncomeSummary sums;
  final Widget last;

  @override
  Widget build(BuildContext context) {
    return AppCard.white(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 14),
            child: CardHeader(
              title: 'Income',
              trailing: Text(
                title,
                style: appText(13, color: AppColors.mutedOnLight),
              ),
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: _Tile(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Total',
                  cents: sums.total,
                ),
              ),
              Expanded(child: last),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: _Tile(
                  icon: Icons.payments_outlined,
                  title: 'Salary',
                  cents: sums.salary,
                  percent: percentOf(sums.salary, sums.total),
                ),
              ),
              Expanded(
                child: _Tile(
                  icon: Icons.add_card_rounded,
                  title: 'Extra income',
                  cents: sums.extra,
                  percent: percentOf(sums.extra, sums.total),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.cents,
    this.percent,
    this.showPlus = false,
  });

  final IconData icon;
  final String title;

  /// Null when there is nothing to compare with.
  final int? cents;
  final int? percent;
  final bool showPlus;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconCircle(
                icon: icon,
                size: 40,
                background: AppColors.ink,
                foreground: AppColors.white,
              ),
              if (percent case final percent?)
                Text(
                  '$percent%',
                  style: appText(12.5, color: AppColors.mutedOnLight),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appText(13, color: AppColors.mutedOnLight),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              switch (cents) {
                final cents? => context.money(cents, showPlus: showPlus),
                null => '–',
              },
              style: appText(15, weight: FontWeight.w700, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
