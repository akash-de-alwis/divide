import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../backup/backup_reminder.dart';
import '../data/app_store.dart';
import '../data/month_record.dart';
import '../theme/app_theme.dart';
import '../util/month.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/dark_pill.dart';
import '../widgets/list_row.dart';
import '../widgets/money_text.dart';
import '../widgets/month_stepper.dart';
import '../widgets/pressable.dart';
import '../widgets/warning_box.dart';
import 'add_screen.dart';
import 'app_tab.dart';
import 'calculator_screen.dart';
import 'divide_screen.dart';
import 'entries_screen.dart';
import 'log_row.dart';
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

  /// Off while another tab is open.
  ValueListenable<TickerModeData>? _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shown = TickerMode.getValuesNotifier(context);
    if (shown == _shown) return;
    _shown?.removeListener(_shownChanged);
    _shown = shown..addListener(_shownChanged);
  }

  /// Catches up with the month chosen in another tab.
  void _shownChanged() {
    if (!_shown!.value.enabled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _followStore(jump: true);
    });
  }

  @override
  void dispose() {
    _shown?.removeListener(_shownChanged);
    _store.removeListener(_followStore);
    _pages.dispose();
    super.dispose();
  }

  void _followStore({bool jump = false}) {
    // Building the page of another month is a lot of work for a hidden screen.
    if (!_pages.hasClients || !_shown!.value.enabled) return;
    final page = _pageOf(_store.selected);
    if (page == (_target ?? _pages.page!.round())) return;
    final near = (page - _pages.page!).abs() <= 3;
    if (near && !jump && !AppMotion.reduced(context)) {
      _target = page;
      _pages.animateToPage(
        page,
        duration: AppMotion.standard,
        curve: AppMotion.spring,
      );
      _allowTaps();
    } else {
      _target = null;
      _pages.jumpToPage(page);
    }
  }

  /// Pages passed on the way to [_target] are not a choice of the owner.
  void _pageChanged(int page) {
    if (_target == null) _store.select(_monthOf(page));
  }

  bool _scrolled(ScrollNotification scroll) {
    if (scroll.depth != 0) return false;
    if (scroll is ScrollEndNotification) {
      _target = null;
      _store.select(_monthOf(_pages.page!.round()));
    } else if (scroll is ScrollUpdateNotification &&
        scroll.dragDetails == null) {
      _allowTaps();
    }
    return false;
  }

  /// Buttons on a page would otherwise ignore taps until it stands still.
  void _allowTaps() => _pages.position.context.setIgnorePointer(false);

  Future<void> _chooseMonth() async {
    final month = await showMonthSheet(context, _store.selected);
    if (month != null) _store.select(month);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Header(onChooseMonth: _chooseMonth),
        Expanded(
          child: NotificationListener<ScrollNotification>(
            onNotification: _scrolled,
            child: PageView.builder(
              controller: _pages,
              physics: const _MonthPhysics(),
              itemCount: _pageOf(Month.last) + 1,
              onPageChanged: _pageChanged,
              itemBuilder: (_, page) => _MonthPage(
                month: _monthOf(page),
                onOpenDivides: () => widget.onOpenTab(AppTab.divides),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Comes to rest sooner than usual, but as softly.
class _MonthPhysics extends PageScrollPhysics {
  const _MonthPhysics({super.parent});

  @override
  _MonthPhysics applyTo(ScrollPhysics? ancestor) =>
      _MonthPhysics(parent: buildParent(ancestor));

  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
    mass: 0.5,
    stiffness: 200,
    ratio: 1.05,
  );
}

/// The only part of Home that looks different for each selected month, so the
/// pages are left alone while swiping.
class _Header extends StatelessWidget {
  const _Header({required this.onChooseMonth});

  final VoidCallback onChooseMonth;

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 8,
        16,
        0,
      ),
      child: Column(
        children: [
          _Greeting(name: store.name ?? '', onChooseMonth: onChooseMonth),
          const SizedBox(height: 16),
          MonthStepper(month: store.selected, onChanged: store.select),
        ],
      ),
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
          icon: Icons.calendar_today_rounded,
          label: 'Choose month',
          onTap: onChooseMonth,
        ),
      ],
    );
  }
}

class _MonthPage extends StatelessWidget {
  const _MonthPage({required this.month, required this.onOpenDivides});

  final Month month;
  final VoidCallback onOpenDivides;

  @override
  Widget build(BuildContext context) {
    final record = context.savedStore.record(month);
    final tooLittle = record.total > 0 && record.remaining < 0;
    return ListView(
      padding: EdgeInsets.fromLTRB(16, 22, 16, navBarClearance(context)),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Money remaining',
                style: appText(15, color: AppColors.mutedOnDark),
              ),
              const SizedBox(height: 4),
              BalanceText(
                cents: record.remaining,
                color: tooLittle ? AppColors.warningOnDark : AppColors.white,
              ),
              const SizedBox(height: 4),
              Text(
                record.total == 0
                    ? 'Add the salary on any day, whenever it arrives.'
                    : '${context.money(record.spent)} spent'
                          '${record.saved == 0 ? '' : ' • ${context.money(record.saved)} saved'}'
                          '\nfrom ${context.money(record.total)} income',
                style: appText(13, color: AppColors.mutedOnDark, height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: ActionPill(
                icon: Icons.north_east_rounded,
                label: 'Add cost',
                onTap: () => openAddCost(context),
              ),
            ),
            Expanded(
              child: ActionPill(
                icon: Icons.south_west_rounded,
                label: record.salary == null ? 'Add salary' : 'Edit salary',
                onTap: () => showSalarySheet(context, month),
              ),
            ),
            CircleIconButton(
              icon: Icons.calculate_outlined,
              label: 'Calculator',
              size: 52,
              onTap: () => openCalculator(context, month),
            ),
          ],
        ),
        if (record.overBy > 0) ...[
          const SizedBox(height: 14),
          Pressable(
            onTap: onOpenDivides,
            pressedScale: 0.98,
            child: WarningBox(
              'You have divided ${context.money(record.overBy)} more than '
              'your income.',
            ),
          ),
        ],
        if (month == context.savedStore.today) const BackupReminder(),
        const SizedBox(height: 20),
        // The white card sits inside the dark panel, sharing its lower corners.
        Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
            children: [
              _QuickRow(month: month, onOpenDivides: onOpenDivides),
              _RecentCard(record: record),
            ],
          ),
        ),
      ],
    );
  }
}

/// The divides used most. Tapping one goes straight to the amount.
class _QuickRow extends StatelessWidget {
  const _QuickRow({required this.month, required this.onOpenDivides});

  static const _count = 5;

  final Month month;
  final VoidCallback onOpenDivides;

  @override
  Widget build(BuildContext context) {
    final divides = context.savedStore.mostUsed(month).take(_count).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Quick add',
            style: appText(
              15,
              weight: FontWeight.w600,
              color: AppColors.mutedOnDark,
            ),
          ),
          const SizedBox(height: 14),
          if (divides.isEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: DarkPill(
                icon: Icons.donut_large_rounded,
                label: 'Set up divides for ${month.name}',
                onTap: onOpenDivides,
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final divide in divides)
                  Expanded(
                    child: Pressable(
                      onTap: () => openAddCost(context, divide: divide.id),
                      child: Column(
                        children: [
                          IconCircle(
                            icon: divide.icon.data,
                            size: 50,
                            background: divide.colour.color,
                            foreground: AppColors.white,
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Text(
                              divide.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: appText(12, color: AppColors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                // Fewer divides keep the same places from the left.
                for (var i = divides.length; i < _count; i++) const Spacer(),
              ],
            ),
        ],
      ),
    );
  }
}

/// The newest costs, savings and income of the month.
class _RecentCard extends StatelessWidget {
  const _RecentCard({required this.record});

  final MonthRecord record;

  @override
  Widget build(BuildContext context) {
    final lines = record.lines.take(6).toList();
    return AppCard.white(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: 'Recent entries',
            trailing: SeeAllButton(
              onTap: () => openEntries(context, record.month),
            ),
          ),
          const SizedBox(height: 4),
          if (lines.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Nothing added for ${record.month.label} yet.',
                textAlign: TextAlign.center,
                style: appText(14, color: AppColors.mutedOnLight),
              ),
            ),
          LogRows(lines: lines),
        ],
      ),
    );
  }
}
