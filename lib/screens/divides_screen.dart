import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/list_row.dart';
import '../widgets/money_text.dart';
import '../widgets/screen_header.dart';
import 'sheets.dart';

class DividesScreen extends StatefulWidget {
  const DividesScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<DividesScreen> createState() => _DividesScreenState();
}

class _DividesScreenState extends State<DividesScreen> {
  int? _open = 0;

  @override
  Widget build(BuildContext context) {
    final planned = sampleDivides.fold(0, (sum, d) => sum + d.planned);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 4,
        16,
        navBarClearance(context),
      ),
      children: [
        ScreenHeader(
          title: 'Divides',
          leading: CircleIconButton(
            icon: Icons.arrow_back_rounded,
            label: 'Back to Home',
            onTap: widget.onBack,
          ),
          trailing: CircleIconButton(
            icon: Icons.add_rounded,
            label: 'New divide',
            onTap: () => showNewDivideSheet(context),
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Divided this month',
                style: appText(14, color: AppColors.mutedOnDark),
              ),
              const SizedBox(height: 2),
              BalanceText(cents: planned, size: 36),
              const SizedBox(height: 14),
              ProgressLine(
                value: planned / sampleSalary,
                track: AppColors.cardRaised,
              ),
              const SizedBox(height: 10),
              Text(
                '${percentOf(planned, sampleSalary)}% of '
                '${formatMoney(sampleSalary)} salary',
                style: appText(13, color: AppColors.mutedOnDark),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (final (i, divide) in sampleDivides.indexed) ...[
          _DivideCard(
            divide: divide,
            open: _open == i,
            onTap: () => setState(() => _open = _open == i ? null : i),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _DivideCard extends StatelessWidget {
  const _DivideCard({
    required this.divide,
    required this.open,
    required this.onTap,
  });

  final Divide divide;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard.white(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        children: [
          ListRow(
            icon: divide.icon,
            title: divide.name,
            subtitle:
                '${divide.items.length} items • '
                '${formatMoney(divide.planned - divide.spent)} left',
            value: formatMoney(divide.planned),
            showDivider: false,
            onTap: onTap,
            trailing: AnimatedRotation(
              turns: open ? 0.5 : 0,
              duration: AppMotion.standard,
              curve: AppMotion.curve,
              child: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.mutedOnLight,
              ),
            ),
          ),
          ProgressLine(value: divide.spent / divide.planned),
          ClipRect(
            child: AnimatedSize(
              duration: AppMotion.standard,
              curve: AppMotion.curve,
              alignment: Alignment.topCenter,
              child: open
                  ? _SubItems(divide: divide)
                  : const SizedBox(width: double.infinity),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubItems extends StatelessWidget {
  const _SubItems({required this.divide});

  final Divide divide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        spacing: 6,
        children: [
          for (final item in divide.items)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                color: AppColors.tile,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: appText(
                        14,
                        weight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  Text(
                    formatMoney(item.spent),
                    style: appText(
                      14,
                      weight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    ' of ${formatMoney(item.planned)}',
                    style: appText(12, color: AppColors.mutedOnLight),
                  ),
                ],
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: OutlinePill(
                icon: Icons.add_rounded,
                label: 'Add item',
                onTap: () => showNewDivideSheet(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
