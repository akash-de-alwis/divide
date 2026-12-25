import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/month_record.dart';
import '../theme/app_theme.dart';
import '../util/month.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/figure.dart';
import '../widgets/list_row.dart';
import '../widgets/money_text.dart';
import '../widgets/month_stepper.dart';
import '../widgets/pressable.dart';
import '../widgets/warning_box.dart';
import 'app_tab.dart';
import 'calculator_screen.dart';
import 'month_sheet.dart';
import 'sheets.dart';

String greetingFor(int hour) => switch (hour) {
  >= 5 && < 12 => 'Good morning,',
  >= 12 && < 17 => 'Good afternoon,',
  _ => 'Good evening,',
};

/// One page per month, moved by swiping, the arrows or the month list.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  final ValueChanged<AppTab> onOpenTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final AppStore _store = context.readStore;
  late final _pages = PageController(initialPage: _pageOf(_store.selected));

  /// The page an arrow or another screen is moving to, while it is moving.
  int? _target;

  static int _pageOf(Month month) => month.ordinal - Month.first.ordinal;
  static Month _monthOf(int page) => Month.first + page;

  @override
  void initState() {
    super.initState();
    _store.addListener(_followStore);
  }

  @override
  void dispose() {
    _store.removeListener(_followStore);
    _pages.dispose();
    super.dispose();
  }

  void _followStore() {
    if (!_pages.hasClients) return;
    final page = _pageOf(_store.selected);
    if (page == (_target ?? _pages.page!.round())) return;
    final near = (page - _pages.page!).abs() <= 3;
    if (near && TickerMode.getValuesNotifier(context).value.enabled) {
      _target = page;
      _pages.animateToPage(
        page,
        duration: AppMotion.standard,
        curve: AppMotion.curve,
      );
    } else {
      _target = null;
      _pages.jumpToPage(page);
    }
  }

  /// Pages passed on the way to [_target] are not a choice of the owner.
  void _pageChanged(int page) {
    if (_target == null) _store.select(_monthOf(page));
  }

  bool _scrollEnded(ScrollEndNotification end) {
    if (end.depth == 0) {
      _target = null;
      _store.select(_monthOf(_pages.page!.round()));
    }
    return false;
  }

  Future<void> _chooseMonth() async {
    final month = await showMonthSheet(context, _store.selected);
    if (month != null) _store.select(month);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.paddingOf(context).top + 8,
            16,
            0,
          ),
          child: Column(
            children: [
              _Greeting(name: store.name ?? '', onChooseMonth: _chooseMonth),
              const SizedBox(height: 16),
              MonthStepper(month: store.selected, onChanged: store.select),
            ],
          ),
        ),
        Expanded(
          child: NotificationListener<ScrollEndNotification>(
            onNotification: _scrollEnded,
            child: PageView.builder(
              controller: _pages,
              itemCount: _pageOf(Month.last) + 1,
              onPageChanged: _pageChanged,
              itemBuilder: (_, page) => _MonthPage(
                month: _monthOf(page),
                onAddExtra: () => widget.onOpenTab(AppTab.add),
                onOpenDivides: () => widget.onOpenTab(AppTab.divides),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name, required this.onChooseMonth});

  final String name;
  final VoidCallback onChooseMonth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const IconCircle(
          icon: Icons.person_rounded,
          size: 48,
          background: Color(0xFFFFD2BF),
          foreground: AppColors.accent,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greetingFor(DateTime.now().hour),
                style: appText(13, color: AppColors.mutedOnDark),
              ),
              const SizedBox(height: 2),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appText(
                  17,
                  weight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        CircleIconButton(
          icon: Icons.calculate_outlined,
          label: 'Calculator',
          onTap: () => openCalculator(context, context.readStore.selected),
        ),
        const SizedBox(width: 8),
        CircleIconButton(
          icon: Icons.calendar_today_rounded,
          label: 'Choose month',
          onTap: onChooseMonth,
        ),
      ],
    );
  }
}

class _MonthPage extends StatelessWidget {
  const _MonthPage({
    required this.month,
    required this.onAddExtra,
    required this.onOpenDivides,
  });

  final Month month;
  final VoidCallback onAddExtra;
  final VoidCallback onOpenDivides;

  @override
  Widget build(BuildContext context) {
    final record = context.store.record(month);
    return ListView(
      padding: EdgeInsets.fromLTRB(16, 22, 16, navBarClearance(context)),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total income',
                style: appText(15, color: AppColors.mutedOnDark),
              ),
              const SizedBox(height: 4),
              BalanceText(cents: record.total),
            ],
          ),
        ),
        const SizedBox(height: 20),
        AnimatedSize(
          duration: AppMotion.standard,
          curve: AppMotion.curve,
          alignment: Alignment.topCenter,
          child: record.salary == null
              ? _AddSalaryCard(month: month)
              : Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: ActionPill(
                        icon: Icons.edit_rounded,
                        label: 'Edit salary',
                        onTap: () => showSalarySheet(context, month),
                      ),
                    ),
                    Expanded(
                      child: ActionPill(
                        icon: Icons.add_rounded,
                        label: 'Add extra',
                        onTap: onAddExtra,
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 20),
        // The white card sits inside the dark panel, sharing its lower corners.
        Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Figure(
                        label: 'Salary',
                        value: switch (record.salary) {
                          final salary? => context.money(salary),
                          null => 'Not added yet',
                        },
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        label: 'Extra income',
                        value: context.money(record.extra),
                      ),
                    ),
                  ],
                ),
              ),
              _DividesPart(record: record, onTap: onOpenDivides),
              _EntriesCard(record: record, onAddExtra: onAddExtra),
            ],
          ),
        ),
      ],
    );
  }
}

/// How much of the income is divided. Opens the divides.
class _DividesPart extends StatelessWidget {
  const _DividesPart({required this.record, required this.onTap});

  final MonthRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        child: Column(
          children: [
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Figure(
                    label: 'Divided',
                    value: context.money(record.divided()),
                  ),
                ),
                Expanded(
                  child: Figure(
                    label: 'Unallocated',
                    value: context.money(record.unallocated),
                    warn: record.overBy > 0,
                  ),
                ),
              ],
            ),
            if (record.overBy > 0) ...[
              const SizedBox(height: 14),
              WarningBox(
                'You have divided ${context.money(record.overBy)} more than '
                'your income.',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shown until the month has a salary, on whatever day that is.
class _AddSalaryCard extends StatelessWidget {
  const _AddSalaryCard({required this.month});

  final Month month;

  @override
  Widget build(BuildContext context) {
    final thisMonth = month == context.store.today;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const IconCircle(
                icon: Icons.payments_outlined,
                background: AppColors.cardRaised,
                foreground: AppColors.white,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  thisMonth
                      ? "Add this month's salary"
                      : "Add ${month.name}'s salary",
                  style: appText(
                    17,
                    weight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Any day is fine. Add it whenever it arrives.',
            style: appText(14, color: AppColors.mutedOnDark, height: 1.4),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Add salary',
            onTap: () => showSalarySheet(context, month),
          ),
        ],
      ),
    );
  }
}

class _EntriesCard extends StatelessWidget {
  const _EntriesCard({required this.record, required this.onAddExtra});

  final MonthRecord record;
  final VoidCallback onAddExtra;

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final income in record.incomes)
        ListRow(
          icon: Icons.add_card_rounded,
          title: income.note.isEmpty ? 'Extra income' : income.note,
          subtitle: formatDay(income.addedAt.toLocal()),
          value: context.money(income.cents, showPlus: true),
          onTap: () => showIncomeSheet(context, income),
        ),
      if (record.salary case final salary?)
        ListRow(
          icon: Icons.payments_outlined,
          title: 'Salary',
          subtitle: formatDay(record.salaryAddedAt!),
          value: context.money(salary, showPlus: true),
          showDivider: false,
          onTap: () => showSalarySheet(context, record.month),
        ),
    ];
    return AppCard.white(
      child: Column(
        children: [
          CardHeader(
            title: 'Income',
            // With a salary, the orange button above does this.
            trailing: record.salary == null
                ? OutlinePill(
                    icon: Icons.add_rounded,
                    label: 'Add extra',
                    onTap: onAddExtra,
                  )
                : null,
          ),
          const SizedBox(height: 4),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Nothing added for ${record.month.label} yet.',
                textAlign: TextAlign.center,
                style: appText(14, color: AppColors.mutedOnLight),
              ),
            )
          else
            ...rows,
        ],
      ),
    );
  }
}
