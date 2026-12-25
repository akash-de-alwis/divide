import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/divide_record.dart';
import '../data/month_record.dart';
import '../data/month_report.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../util/month.dart';
import '../widgets/cards.dart';
import '../widgets/donut_chart.dart';
import '../widgets/expandable.dart';
import '../widgets/figure.dart';
import '../widgets/list_row.dart';
import '../widgets/pressable.dart';
import '../widgets/spent_bar.dart';
import '../widgets/warning_box.dart';
import 'log_row.dart';

/// The cards of a month that has something to show.
List<Widget> reportSections(MonthReport report, {required Month today}) => [
  _SummaryCard(record: report.record),
  if (report.record.divides.isNotEmpty) _SharesCard(report: report),
  if (report.divides.isNotEmpty) _DividesCard(report: report),
  _ChangesCard(report: report, isNow: report.month == today),
  SavingsCard(report: report),
];

/// White card with a heading.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard.white(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CardHeader(title: title),
        ...children,
      ],
    ),
  );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.record});

  final MonthRecord record;

  @override
  Widget build(BuildContext context) {
    final income = record.total;
    return _TileCard(
      title: 'Summary',
      note: record.month.label,
      tiles: [
        _Tile(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Income',
          cents: income,
          note: record.extra == 0 || record.salary == null
              ? null
              : '${context.money(record.extra)} extra',
        ),
        _Tile(
          icon: Icons.donut_large_rounded,
          title: 'Total planned',
          cents: record.divided(),
          whole: income,
        ),
        _Tile(
          icon: Icons.north_east_rounded,
          title: 'Total spent',
          cents: record.spent,
          whole: income,
        ),
        _Tile(
          icon: Icons.savings_outlined,
          title: 'Saved',
          cents: record.saved,
          whole: income,
        ),
        _Tile(
          icon: Icons.payments_outlined,
          title: 'Money left',
          cents: record.remaining,
          whole: income,
          warn: income > 0 && record.remaining < 0,
        ),
        _Tile(
          icon: Icons.pie_chart_outline_rounded,
          title: 'Unallocated',
          cents: record.unallocated,
          whole: income,
          warn: record.overBy > 0,
        ),
      ],
    );
  }
}

/// The sums of a whole year.
class YearCard extends StatelessWidget {
  const YearCard({super.key, required this.year, required this.sums});

  final int year;
  final IncomeSummary sums;

  @override
  Widget build(BuildContext context) => _TileCard(
    title: 'Whole year',
    note: '$year',
    tiles: [
      _Tile(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Income',
        cents: sums.total,
        note: sums.extra == 0 || sums.salary == 0
            ? null
            : '${context.money(sums.extra)} extra',
      ),
      _Tile(
        icon: Icons.functions_rounded,
        title: 'Average income',
        cents: sums.average,
        note: 'for each month',
      ),
      _Tile(
        icon: Icons.north_east_rounded,
        title: 'Total spent',
        cents: sums.spent,
        whole: sums.total,
      ),
      _Tile(
        icon: Icons.savings_outlined,
        title: 'Saved',
        cents: sums.saved,
        whole: sums.total,
      ),
    ],
  );
}

/// Two-column grid of light grey tiles.
class _TileCard extends StatelessWidget {
  const _TileCard({
    required this.title,
    required this.note,
    required this.tiles,
  });

  final String title;
  final String note;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return AppCard.white(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 14),
            child: CardHeader(
              title: title,
              trailing: Text(
                note,
                style: appText(13, color: AppColors.mutedOnLight),
              ),
            ),
          ),
          for (var i = 0; i < tiles.length; i += 2)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    Expanded(child: tiles[i]),
                    Expanded(child: tiles[i + 1]),
                  ],
                ),
              ),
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
    this.whole = 0,
    this.note,
    this.warn = false,
  });

  final IconData icon;
  final String title;
  final int cents;

  /// Shows which part of this amount it is, unless either is not above zero.
  final int whole;

  /// Small line below the amount.
  final String? note;
  final bool warn;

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
            children: [
              IconCircle(
                icon: icon,
                size: 40,
                background: AppColors.ink,
                foreground: AppColors.white,
              ),
              const SizedBox(width: 6),
              if (whole > 0 && cents > 0)
                Expanded(
                  child: Text(
                    '${groupDigits('${percentOf(cents, whole)}')}%',
                    maxLines: 1,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: appText(12.5, color: AppColors.mutedOnLight),
                  ),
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
              context.money(cents),
              style: appText(
                15,
                weight: FontWeight.w700,
                color: warn ? AppColors.warning : AppColors.ink,
              ),
            ),
          ),
          if (note case final note?) ...[
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                note,
                style: appText(12, color: AppColors.mutedOnLight),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// How the salary was divided. Tapping a piece or its name shows it in the
/// middle of the ring.
class _SharesCard extends StatefulWidget {
  const _SharesCard({required this.report});

  final MonthReport report;

  @override
  State<_SharesCard> createState() => _SharesCardState();
}

class _SharesCardState extends State<_SharesCard> {
  int? _selected;

  void _select(int i) => setState(() => _selected = _selected == i ? null : i);

  @override
  Widget build(BuildContext context) {
    final MonthReport(:record, :whole) = widget.report;
    final shares = [
      for (final divide in record.divides)
        (name: divide.name, cents: divide.cents, color: divide.colour.color),
      if (record.unallocated > 0)
        (
          name: 'Unallocated',
          cents: record.unallocated,
          color: AppColors.iconCircle,
        ),
    ];
    final selected = switch (_selected) {
      final i? when i < shares.length => i,
      _ => null,
    };
    final (name, cents) = switch (selected) {
      final i? => (shares[i].name, shares[i].cents),
      null when whole > record.total => ('Planned', whole),
      null => ('Income', whole),
    };
    return _Section(
      title: 'How it was divided',
      children: [
        if (whole > 0) ...[
          const SizedBox(height: 18),
          Center(
            child: ExcludeSemantics(
              child: DonutChart(
                parts: [
                  for (final share in shares)
                    (size: share.cents, color: share.color),
                ],
                selected: selected,
                onSelect: _select,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textScaler: TextScaler.noScaling,
                      style: appText(13, color: AppColors.mutedOnLight),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        context.money(cents),
                        style: appText(
                          17,
                          weight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    if (selected != null)
                      Text(
                        '${percentOf(cents, whole)}%',
                        textScaler: TextScaler.noScaling,
                        style: appText(13, color: AppColors.mutedOnLight),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        for (final (i, share) in shares.indexed)
          _ShareRow(
            name: share.name,
            cents: share.cents,
            percent: percentOf(share.cents, whole),
            color: share.color,
            selected: i == selected,
            onTap: () => _select(i),
          ),
        if (record.overBy > 0) ...[
          const SizedBox(height: 10),
          WarningBox(
            'You divided ${context.money(record.overBy)} more than your '
            'income.',
          ),
        ],
        if (record.total == 0) ...[
          const SizedBox(height: 10),
          Text(
            '${record.month.name} has no income yet. Percentages are worked '
            'out when it is added.',
            style: appText(13, color: AppColors.mutedOnLight, height: 1.4),
          ),
        ],
      ],
    );
  }
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({
    required this.name,
    required this.cents,
    required this.percent,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final int cents;
  final int percent;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    selected: selected,
    pressedScale: 0.98,
    child: AnimatedContainer(
      duration: AppMotion.quick,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: ShapeDecoration(
        color: selected ? AppColors.tile : AppColors.white,
        shape: const StadiumBorder(),
      ),
      child: Row(
        children: [
          Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: appText(14, color: AppColors.ink),
            ),
          ),
          const SizedBox(width: 8),
          Text('$percent%', style: appText(13, color: AppColors.mutedOnLight)),
          const SizedBox(width: 10),
          // One width for all, so the percentages stand in a column.
          SizedBox(
            width: 112,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                context.money(cents),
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
    ),
  );
}

/// Every divide, planned against spent. Tapping one opens its sub-items and
/// entries.
class _DividesCard extends StatelessWidget {
  const _DividesCard({required this.report});

  final MonthReport report;

  @override
  Widget build(BuildContext context) => _Section(
    title: 'Planned and spent',
    children: [
      const SizedBox(height: 4),
      for (final (i, divide) in report.divides.indexed)
        DecoratedBox(
          key: ValueKey(divide.divide?.id),
          decoration: BoxDecoration(
            border: i < report.divides.length - 1
                ? const Border(bottom: BorderSide(color: AppColors.line))
                : null,
          ),
          child: Expandable(
            header: (open, turns, toggle) => Pressable(
              onTap: toggle,
              expanded: open,
              pressedScale: 0.98,
              child: _DivideHeader(report: divide, turns: turns),
            ),
            builder: (_) => _DivideDetails(report: divide),
          ),
        ),
    ],
  );
}

class _DivideHeader extends StatelessWidget {
  const _DivideHeader({required this.report, required this.turns});

  final DivideReport report;
  final Animation<double> turns;

  @override
  Widget build(BuildContext context) {
    final divide = report.divide;
    return Column(
      children: [
        ListRow(
          icon: divide?.icon.data ?? Icons.receipt_long_outlined,
          iconColor: divide?.colour.color,
          title: divide?.name ?? 'No divide',
          subtitle: switch (divide) {
            null => 'Not planned',
            DivideRecord(cents: 0) => 'Plan not known yet',
            DivideRecord(:final cents) => 'of ${context.money(cents)}',
          },
          value: context.money(report.spent),
          warn: divide?.isOverspent ?? false,
          showDivider: false,
          trailing: Padding(
            padding: const EdgeInsets.only(left: 6),
            child: RotationTransition(
              turns: turns,
              child: const Icon(
                Icons.expand_more_rounded,
                color: AppColors.mutedOnLight,
              ),
            ),
          ),
        ),
        if (divide != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: SpentLine(divide: divide),
          ),
      ],
    );
  }
}

class _DivideDetails extends StatelessWidget {
  const _DivideDetails({required this.report});

  final DivideReport report;

  @override
  Widget build(BuildContext context) {
    final divide = report.divide;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (divide != null) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Expanded(
                child: Figure(
                  label: 'Planned',
                  value: context.money(divide.cents),
                  onLight: true,
                ),
              ),
              Expanded(
                child: Figure(
                  label: divide.spentLabel,
                  value: context.money(divide.spent),
                  onLight: true,
                ),
              ),
              Expanded(
                child: Figure(
                  label: divide.remainingLabel,
                  value: switch (divide.remaining) {
                    final remaining? => context.money(remaining.abs()),
                    null => '–',
                  },
                  warn: divide.isOverspent,
                  onLight: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        for (final item in report.items) ...[
          if (divide != null && divide.items.isNotEmpty)
            _ItemHeader(report: item, isSavings: divide.isSavings),
          for (final (i, line) in item.lines.indexed)
            LogRow(line: line, showDivider: i < item.lines.length - 1),
        ],
        if (!report.hasEntries)
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 18),
            child: Text(
              divide?.isSavings ?? false
                  ? 'Nothing put in or taken out.'
                  : 'Nothing spent.',
              textAlign: TextAlign.center,
              style: appText(13, color: AppColors.mutedOnLight),
            ),
          ),
      ],
    );
  }
}

/// Name of a sub-item with what was spent of its plan.
class _ItemHeader extends StatelessWidget {
  const _ItemHeader({required this.report, required this.isSavings});

  final ItemReport report;
  final bool isSavings;

  @override
  Widget build(BuildContext context) {
    final item = report.item;
    final spent = context.money(report.spent);
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.tile,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            child: Text(
              item?.name ?? 'Without a sub-item',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: appText(
                13.5,
                weight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                item == null ? spent : '$spent of ${context.money(item.cents)}',
                style: appText(
                  12.5,
                  color: item != null && !isSavings && report.spent > item.cents
                      ? AppColors.warning
                      : AppColors.mutedOnLight,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Every amount against the month before.
class _ChangesCard extends StatelessWidget {
  const _ChangesCard({required this.report, required this.isNow});

  final MonthReport report;

  /// Whether the month is still going on.
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final before = report.previous.month;
    final changes = report.changes;
    if (report.previous.isEmpty) {
      return _Section(
        title: 'Compared with ${before.name}',
        children: [
          const SizedBox(height: 10),
          Text(
            'Nothing was added for ${before.label}, so there is nothing to '
            'compare with.',
            style: appText(14, color: AppColors.mutedOnLight, height: 1.4),
          ),
        ],
      );
    }
    return _Section(
      title: 'Compared with ${before.name}',
      children: [
        const SizedBox(height: 4),
        if (isNow)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: Text(
              '${report.month.name} is not over yet.',
              style: appText(13, color: AppColors.mutedOnLight),
            ),
          ),
        if (changes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'No money came in or went out in either month.',
              style: appText(14, color: AppColors.mutedOnLight),
            ),
          ),
        for (final (i, change) in changes.indexed)
          ListRow(
            icon: switch (change.now.compareTo(change.before)) {
              > 0 => Icons.north_east_rounded,
              < 0 => Icons.south_east_rounded,
              _ => Icons.east_rounded,
            },
            title: change.title,
            subtitle: 'Was ${context.money(change.before)}',
            value: context.money(change.now),
            showDivider: i < changes.length - 1,
          ),
      ],
    );
  }
}

class SavingsCard extends StatelessWidget {
  const SavingsCard({super.key, required this.report});

  final MonthReport report;

  @override
  Widget build(BuildContext context) => _Section(
    title: 'Savings',
    children: [
      const SizedBox(height: 14),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Expanded(
            child: Figure(
              label: 'Saved this month',
              value: context.money(report.record.saved),
              onLight: true,
            ),
          ),
          Expanded(
            child: Figure(
              label: 'Saved in all months',
              value: context.money(report.savedInAll),
              onLight: true,
            ),
          ),
        ],
      ),
    ],
  );
}
