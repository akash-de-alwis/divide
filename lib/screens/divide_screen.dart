import 'package:material_ui/material_ui.dart';

import '../data/app_database.dart';
import '../data/app_store.dart';
import '../data/divide_record.dart';
import '../data/log_line.dart';
import '../data/month_record.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../widgets/animated_items.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/figure.dart';
import '../widgets/list_row.dart';
import '../widgets/money_text.dart';
import '../widgets/pressable.dart';
import '../widgets/screen_header.dart';
import '../widgets/spent_bar.dart';
import '../widgets/warning_box.dart';
import 'add_screen.dart';
import 'divide_sheets.dart';
import 'entries_screen.dart';
import 'log_row.dart';

/// For example "Savings • 25%", short enough to fit beside the amount.
String describeDivide(DivideRecord divide) {
  final amount = switch (divide.percent) {
    final percent? => formatPercent(percent),
    null => divide.isAuto ? 'Auto' : 'Fixed',
  };
  return '${divide.kind.label} • $amount';
}

/// One divide with its sub-items.
class DivideScreen extends StatefulWidget {
  const DivideScreen({super.key, required this.id});

  final int id;

  @override
  State<DivideScreen> createState() => _DivideScreenState();
}

class _DivideScreenState extends State<DivideScreen> {
  /// Kept, so a removed divide stays visible while the screen closes.
  late (MonthRecord, DivideRecord) _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final found = context.store.findDivide(widget.id);
    if (found != null) _shown = found;
  }

  Future<void> _edit() async {
    final (record, divide) = _shown;
    final removed = await showDivideSheet(context, record.month, divide);
    if (removed && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final (record, divide) = _shown;
    return Scaffold(
      // The keyboard only opens inside sheets, which handle it themselves.
      resizeToAvoidBottomInset: false,
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.paddingOf(context).top + 4,
          16,
          bottomInset(context) + 24,
        ),
        children: [
          ScreenHeader(
            title: record.month.label,
            leading: CircleIconButton(
              icon: Icons.arrow_back_rounded,
              label: 'Back',
              onTap: () => Navigator.pop(context),
            ),
            trailing: CircleIconButton(
              icon: Icons.edit_rounded,
              label: 'Edit divide',
              onTap: _edit,
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconCircle(
                      icon: divide.icon.data,
                      size: 52,
                      background: divide.colour.color,
                      foreground: AppColors.white,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            divide.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: appText(
                              18,
                              weight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            describeDivide(divide),
                            style: appText(13, color: AppColors.mutedOnDark),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  divide.notSet ? 'Planned' : divide.remainingLabel,
                  style: appText(14, color: AppColors.mutedOnDark),
                ),
                const SizedBox(height: 2),
                if (divide.notSet)
                  Text(
                    notSetYet,
                    style: appText(
                      32,
                      weight: FontWeight.w600,
                      letterSpacing: -1,
                      color: AppColors.white,
                    ),
                  )
                else
                  BalanceText(
                    cents: (divide.remaining ?? 0).abs(),
                    size: 40,
                    color: divide.isOverspent
                        ? AppColors.warningOnDark
                        : AppColors.white,
                  ),
                const SizedBox(height: 12),
                SpentLine(divide: divide, onDark: true),
                const SizedBox(height: 14),
                Row(
                  spacing: 12,
                  children: [
                    if (!divide.notSet)
                      Expanded(
                        child: Figure(
                          label: 'Planned',
                          value: context.money(divide.cents),
                        ),
                      ),
                    Expanded(
                      child: Figure(
                        label: divide.spentLabel,
                        value: context.money(divide.spent),
                      ),
                    ),
                  ],
                ),
                UnplannedNote(divide: divide, onDark: true),
                const SizedBox(height: 16),
                ActionPill(
                  icon: Icons.add_rounded,
                  label: divide.isSavings ? 'Put in or take out' : 'Add cost',
                  onTap: () => openAddCost(context, divide: divide.id),
                ),
                if (divide.percent != null && record.total == 0) ...[
                  const SizedBox(height: 14),
                  Text(
                    'Worked out when ${record.month.name} has income.',
                    style: appText(13, color: AppColors.mutedOnDark),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          _SubItemsCard(divide: divide),
          const SizedBox(height: 10),
          _EntriesCard(record: record, divide: divide),
        ],
      ),
    );
  }
}

class _SubItemsCard extends StatelessWidget {
  const _SubItemsCard({required this.divide});

  final DivideRecord divide;

  /// For example "Rs 100.00 left", short enough to fit beside the plan.
  String _left(BuildContext context, SubItem item) {
    final spent = divide.spentOn(item);
    final planned = item.cents;
    if (planned == null) {
      return '${context.money(spent)} ${divide.isSavings ? 'saved' : 'spent'}';
    }
    final left = planned - spent;
    return switch ((left >= 0, divide.isSavings)) {
      (true, false) => '${context.money(left)} left',
      (true, true) => '${context.money(left)} left to save',
      (false, false) => '${context.money(-left)} overspent',
      (false, true) => '${context.money(-left)} extra saved',
    };
  }

  @override
  Widget build(BuildContext context) {
    final items = divide.items;
    return AppCard.white(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: 'Sub-items',
            trailing: OutlinePill(
              icon: Icons.add_rounded,
              label: 'Add sub-item',
              onTap: () => showSubItemSheet(context, divide),
            ),
          ),
          const SizedBox(height: 4),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                divide.isAuto
                    ? 'Add the parts of ${divide.name}, such as Bus and Train '
                          'inside Transport. Their total becomes its amount.'
                    : 'Split ${divide.name} into smaller parts if you like, '
                          'such as Bus and Train inside Transport.',
                textAlign: TextAlign.center,
                style: appText(14, color: AppColors.mutedOnLight, height: 1.4),
              ),
            ),
          AnimatedItems(
            items: items,
            keyOf: (item) => item.id,
            itemBuilder: (context, item, _) => ListRow(
              icon: divide.icon.data,
              title: item.name,
              subtitle: _left(context, item),
              warn: switch (item.cents) {
                final cents? =>
                  divide.spentOn(item) > cents && !divide.isSavings,
                null => false,
              },
              value: switch (item.cents) {
                final cents? => context.money(cents),
                null => noAmountSet,
              },
              onTap: () => showSubItemSheet(context, divide, item),
            ),
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 16),
            SubItemsTotal(divide: divide),
          ],
        ],
      ),
    );
  }
}

/// The sub-items' total. It is the amount of an Auto divide; any other divide
/// is compared with it, with a warning when the total is higher.
class SubItemsTotal extends StatelessWidget {
  const SubItemsTotal({super.key, required this.divide});

  final DivideRecord divide;

  @override
  Widget build(BuildContext context) {
    final over = divide.overBy;
    final total = context.money(divide.itemsTotal);
    final empty = divide.emptyItems;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (divide.isAuto)
          Text(
            'Total of sub-items: ${divide.plannedText(context)}',
            style: appText(13, weight: FontWeight.w600, color: AppColors.ink),
          )
        else
          ..._compared(context, total, over),
        if (empty > 0) ...[
          const SizedBox(height: 4),
          Text(
            '$empty ${empty == 1 ? 'sub-item has' : 'sub-items have'} '
            'no amount yet',
            style: appText(12.5, color: AppColors.mutedOnLight),
          ),
        ],
      ],
    );
  }

  List<Widget> _compared(BuildContext context, String total, int over) => [
    ProgressLine(
      value: divide.cents == 0 ? 0 : divide.itemsTotal / divide.cents,
      color: over > 0 ? AppColors.warning : divide.colour.color,
    ),
    const SizedBox(height: 8),
    Text(
      divide.cents == 0
          ? 'Sub-items: $total'
          : 'Sub-items: $total of ${context.money(divide.cents)}',
      style: appText(12.5, color: AppColors.mutedOnLight),
    ),
    if (over > 0) ...[
      const SizedBox(height: 10),
      SubItemsWarning(divide: divide),
    ] else if (divide.cents > 0) ...[
      const SizedBox(height: 2),
      Text(
        '${context.money(divide.left)} not given to a sub-item',
        style: appText(12.5, weight: FontWeight.w600, color: AppColors.ink),
      ),
    ],
  ];
}

class SubItemsWarning extends StatelessWidget {
  const SubItemsWarning({super.key, required this.divide});

  final DivideRecord divide;

  @override
  Widget build(BuildContext context) => WarningBox(
    'The sub-items are ${context.money(divide.overBy)} more than '
    '${divide.name} has.',
  );
}

/// The newest entries of the divide.
class _EntriesCard extends StatelessWidget {
  const _EntriesCard({required this.record, required this.divide});

  final MonthRecord record;
  final DivideRecord divide;

  @override
  Widget build(BuildContext context) {
    final lines = [
      for (final line in record.lines)
        if (line case EntryLine(divide: final own?) when own.id == divide.id)
          line,
    ];
    final shown = lines.take(5).toList();
    return AppCard.white(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: 'Recent entries',
            trailing: lines.isEmpty
                ? null
                : SeeAllButton(
                    onTap: () =>
                        openEntries(context, record.month, divide: divide.name),
                  ),
          ),
          const SizedBox(height: 4),
          if (lines.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                divide.isSavings
                    ? 'Nothing put in or taken out yet.'
                    : 'Nothing spent yet.',
                textAlign: TextAlign.center,
                style: appText(14, color: AppColors.mutedOnLight),
              ),
            ),
          LogRows(lines: shown),
        ],
      ),
    );
  }
}

/// Quiet text button in the corner of a white card.
class SeeAllButton extends StatelessWidget {
  const SeeAllButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 0, 6),
      child: Text(
        'See all',
        style: appText(14, weight: FontWeight.w600, color: AppColors.ink),
      ),
    ),
  );
}
