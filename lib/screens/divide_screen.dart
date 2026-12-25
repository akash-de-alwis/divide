import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/divide_record.dart';
import '../data/month_record.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/list_row.dart';
import '../widgets/money_text.dart';
import '../widgets/screen_header.dart';
import '../widgets/warning_box.dart';
import 'divide_sheets.dart';

/// For example "Savings • 25%", short enough to fit beside the amount.
String describeDivide(DivideRecord divide) => switch (divide.percent) {
  final percent? => '${divide.kind.label} • ${formatPercent(percent)}',
  null => '${divide.kind.label} • Fixed',
};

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
          MediaQuery.paddingOf(context).bottom + 24,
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
                BalanceText(cents: divide.cents, size: 40),
                if (divide.percent != null && record.total == 0) ...[
                  const SizedBox(height: 6),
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
        ],
      ),
    );
  }
}

class _SubItemsCard extends StatelessWidget {
  const _SubItemsCard({required this.divide});

  final DivideRecord divide;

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
                'Split ${divide.name} into smaller parts if you like, '
                'such as Bus and Train inside Transport.',
                textAlign: TextAlign.center,
                style: appText(14, color: AppColors.mutedOnLight, height: 1.4),
              ),
            )
          else ...[
            for (final item in items)
              ListRow(
                icon: divide.icon.data,
                title: item.name,
                value: context.money(item.cents),
                onTap: () => showSubItemSheet(context, divide, item),
              ),
            const SizedBox(height: 16),
            SubItemsTotal(divide: divide),
          ],
        ],
      ),
    );
  }
}

/// The sub-items' total against the divide, with a warning when it is higher.
class SubItemsTotal extends StatelessWidget {
  const SubItemsTotal({super.key, required this.divide});

  final DivideRecord divide;

  @override
  Widget build(BuildContext context) {
    final over = divide.overBy;
    final total = context.money(divide.itemsTotal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
          WarningBox(
            'The sub-items are ${context.money(over)} more than '
            '${divide.name} has.',
          ),
        ] else if (divide.cents > 0) ...[
          const SizedBox(height: 2),
          Text(
            '${context.money(divide.left)} left',
            style: appText(12.5, weight: FontWeight.w600, color: AppColors.ink),
          ),
        ],
      ],
    );
  }
}
