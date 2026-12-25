import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../data/app_store.dart';
import '../data/month_record.dart';
import '../data/month_report.dart';
import '../report/report_pdf.dart';
import '../theme/app_theme.dart';
import '../util/chart_window.dart';
import '../util/month.dart';
import '../widgets/animated_items.dart';
import '../widgets/app_sheet.dart';
import '../widgets/bar_chart.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/empty_card.dart';
import '../widgets/month_stepper.dart';
import '../widgets/period_switch.dart';
import '../widgets/screen_header.dart';
import 'report_sections.dart';
import 'sheets.dart';

enum _Period { week, month, year }

/// The full report of the selected month, below a chart of income against
/// spending. Choosing a month also moves Home to it.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  _Period _period = _Period.month;

  /// The week that was tapped and its month, which it does not outlive.
  (Month, int)? _week;

  final _scroll = ScrollController();

  /// True while the PDF is being made.
  bool _preparing = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _selectYear(int year) {
    final store = context.readStore;
    store.select(Month(year, store.selected.month));
  }

  Future<void> _share() async {
    if (_preparing) return;
    final store = context.readStore;
    final report = MonthReport.of(store, store.selected);
    setState(() => _preparing = true);
    try {
      final pdf = await buildReportPdf(
        report,
        currency: store.currency,
        today: store.todayDay,
      );
      // The share screen may stay open for long, so the button works again.
      if (mounted) setState(() => _preparing = false);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(pdf, mimeType: 'application/pdf')],
          fileNameOverrides: ['DIVIDE ${report.month.label}.pdf'],
        ),
      );
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'divide'),
      );
      if (!mounted) return;
      setState(() => _preparing = false);
      showNote(context, 'The report could not be shared. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final used = [
      for (final record in store.records)
        if (!record.isEmpty) record,
    ]..sort((a, b) => a.month.compareTo(b.month));
    final report = MonthReport.of(store, store.selected);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.paddingOf(context).top + 4,
            16,
            10,
          ),
          child: Column(
            children: [
              ScreenHeader(
                title: 'Report',
                leading: CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Back to Home',
                  onTap: widget.onBack,
                ),
                trailing: report.record.isEmpty
                    ? null
                    : CircleIconButton(
                        icon: Icons.share_outlined,
                        label: 'Share report',
                        onTap: _share,
                      ),
              ),
              MonthStepper(month: store.selected, onChanged: store.select),
            ],
          ),
        ),
        Expanded(
          child: CustomScrollView(
            controller: _scroll,
            slivers: [
              if (used.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.list(
                    children: [
                      _chartCard(store, used),
                      const SizedBox(height: 10),
                      if (_period == _Period.year) ...[
                        YearCard(
                          year: store.selected.year,
                          sums: _yearOf(store, store.selected.year),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  navBarClearance(context),
                ),
                sliver: AnimatedItems<Widget>(
                  // Another month starts from the beginning.
                  key: ValueKey((store.selected, report.record.isEmpty)),
                  items: report.record.isEmpty
                      ? _empty(report, anyUsed: used.isNotEmpty)
                      : [
                          ...reportSections(report, today: store.today),
                          PrimaryButton(
                            label: _preparing
                                ? 'Preparing the PDF…'
                                : 'Share as PDF',
                            onTap: _share,
                          ),
                        ],
                  keyOf: (card) => card.runtimeType,
                  startsEmpty: !_scroll.hasClients || _scroll.offset <= 0,
                  // Cards further down are only built when they come near.
                  layout: (_, shown, builder) => SliverList.builder(
                    itemCount: shown.length,
                    itemBuilder: builder,
                  ),
                  itemBuilder: (_, card, _) => _Kept(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: card,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _empty(MonthReport report, {required bool anyUsed}) => [
    EmptyCard(
      icon: Icons.bar_chart_rounded,
      title: anyUsed
          ? 'Nothing in ${report.month.label}'
          : 'Nothing to report yet',
      text: anyUsed
          ? 'Add a salary, a divide or a cost for this month and its report '
                'appears here.'
          : 'Add your salary and what you spend, and every month gets a '
                'report here.',
      action: PrimaryButton(
        label: 'Add salary',
        onTap: () => showSalarySheet(context, report.month),
      ),
    ),
    if (report.savedInAll != 0) SavingsCard(report: report),
  ];

  Widget _chartCard(AppStore store, List<MonthRecord> used) {
    // The switch overlaps the top edge of the card.
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 29),
          child: AppCard.white(
            padding: const EdgeInsets.fromLTRB(14, 42, 14, 20),
            child: switch (_period) {
              _Period.week => _weekChart(store),
              _Period.month => _monthChart(store, used),
              _Period.year => _yearChart(store, used),
            },
          ),
        ),
        PeriodSwitch(
          options: const [('W', 'Weeks'), ('M', 'Months'), ('Y', 'Years')],
          index: _period.index,
          onSelect: (i) => setState(() => _period = _Period.values[i]),
        ),
      ],
    );
  }

  Widget _weekChart(AppStore store) {
    final month = store.selected;
    final weeks = weeksOf(store.record(month));
    final int selected;
    if (_week case (final chosen, final week)
        when chosen == month && week < weeks.length) {
      selected = week;
    } else if (month == store.today) {
      final now = (store.todayDay.day + 6) ~/ 7;
      selected = weeks.first.short == 'Before' ? now : now - 1;
    } else {
      final first = weeks.indexWhere((w) => w.income != 0 || w.spent != 0);
      selected = first < 0 ? 0 : first;
    }
    return BarChart(
      key: ValueKey((month, 'weeks')),
      data: [
        for (final week in weeks)
          ChartBar(
            short: week.short,
            long: week.long,
            income: week.income,
            spent: week.spent,
          ),
      ],
      selected: selected,
      onSelect: (i) => setState(() => _week = (month, i)),
    );
  }

  Widget _monthChart(AppStore store, List<MonthRecord> used) {
    final newest = used.last.month.compareTo(store.today) > 0
        ? used.last.month
        : store.today;
    final window = chartWindow(
      oldest: used.first.month.ordinal,
      newest: newest.ordinal,
      selected: store.selected.ordinal,
      least: 6,
    );
    final months = [
      for (var i = window.first; i <= window.last; i++) Month.fromOrdinal(i),
    ];
    return BarChart(
      key: ValueKey((window, 'months')),
      data: [
        for (final month in months)
          ChartBar(
            short: month.short,
            long: month.label,
            income: store.record(month).total,
            spent: store.record(month).spent,
          ),
      ],
      selected: months.indexOf(store.selected),
      onSelect: (i) => store.select(months[i]),
    );
  }

  Widget _yearChart(AppStore store, List<MonthRecord> used) {
    final window = chartWindow(
      oldest: used.first.month.year,
      newest: used.last.month.year,
      selected: store.selected.year,
      least: 4,
    );
    return BarChart(
      key: ValueKey((window, 'years')),
      data: [
        for (var year = window.first; year <= window.last; year++)
          if (_yearOf(store, year) case final sums)
            ChartBar(
              short: '$year',
              long: 'Year $year',
              income: sums.total,
              spent: sums.spent,
            ),
      ],
      selected: store.selected.year - window.first,
      onSelect: (i) => _selectYear(window.first + i),
    );
  }

  static IncomeSummary _yearOf(AppStore store, int year) =>
      IncomeSummary(store.records.where((r) => r.month.year == year));
}

/// Remembers a card that was scrolled away, so what was opened in it stays
/// open.
class _Kept extends StatefulWidget {
  const _Kept({required this.child});

  final Widget child;

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
