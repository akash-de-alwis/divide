import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/list_row.dart';
import '../widgets/money_text.dart';
import '../widgets/pressable.dart';
import 'app_tab.dart';
import 'sheets.dart';

String greetingFor(int hour) => switch (hour) {
  >= 5 && < 12 => 'Good morning,',
  >= 12 && < 17 => 'Good afternoon,',
  _ => 'Good evening,',
};

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  final ValueChanged<AppTab> onOpenTab;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 8,
        16,
        navBarClearance(context),
      ),
      children: [
        _Greeting(),
        const SizedBox(height: 26),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Left to spend',
                style: appText(15, color: AppColors.mutedOnDark),
              ),
              const SizedBox(height: 4),
              BalanceText(cents: sampleSalary - sampleSpent),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: ActionPill(
                icon: Icons.south_west_rounded,
                label: 'Salary',
                onTap: () => showSalarySheet(context),
              ),
            ),
            Expanded(
              child: ActionPill(
                icon: Icons.north_east_rounded,
                label: 'Spend',
                onTap: () => onOpenTab(AppTab.add),
              ),
            ),
            CircleIconButton(
              icon: Icons.grid_view_rounded,
              label: 'All divides',
              size: 52,
              onTap: () => onOpenTab(AppTab.divides),
            ),
          ],
        ),
        const SizedBox(height: 26),
        // The white card sits inside the dark panel, sharing its lower corners.
        Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
            children: [
              _DividesStrip(onOpen: () => onOpenTab(AppTab.divides)),
              _RecentCard(onSeeAll: () => onOpenTab(AppTab.report)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Greeting extends StatelessWidget {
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
                sampleMonth,
                style: appText(
                  17,
                  weight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
        CircleIconButton(
          icon: Icons.calendar_today_rounded,
          label: 'Choose month',
          onTap: () => showMonthSheet(context),
        ),
      ],
    );
  }
}

class _DividesStrip extends StatelessWidget {
  const _DividesStrip({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
          child: Text(
            'Your divides',
            style: appText(16, weight: FontWeight.w600, color: AppColors.white),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 18),
          child: Row(
            children: [
              for (final divide in sampleDivides)
                Pressable(
                  onTap: onOpen,
                  child: SizedBox(
                    width: 74,
                    child: Column(
                      children: [
                        _SpentRing(divide: divide),
                        const SizedBox(height: 8),
                        Text(
                          divide.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: appText(12.5, color: AppColors.white),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Divide icon inside a ring showing how much of it is spent.
class _SpentRing extends StatelessWidget {
  const _SpentRing({required this.divide});

  final Divide divide;

  @override
  Widget build(BuildContext context) {
    final percent = percentOf(divide.spent, divide.planned);
    return SizedBox.square(
      dimension: 56,
      child: Stack(
        fit: StackFit.expand,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: percent / 100),
            duration: AppMotion.slow,
            curve: AppMotion.curve,
            builder: (context, value, _) => CircularProgressIndicator(
              value: value,
              strokeWidth: 3,
              strokeAlign: CircularProgressIndicator.strokeAlignInside,
              strokeCap: StrokeCap.round,
              color: AppColors.accent,
              backgroundColor: AppColors.cardRaised,
              semanticsLabel: '${divide.name} spent',
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6),
            child: IconCircle(
              icon: divide.icon,
              size: 44,
              background: AppColors.cardRaised,
              foreground: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentCard extends StatelessWidget {
  const _RecentCard({required this.onSeeAll});

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return AppCard.white(
      child: Column(
        children: [
          CardHeader(
            title: 'Recent activity',
            trailing: Pressable(
              onTap: onSeeAll,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  'See all',
                  style: appText(14, color: AppColors.mutedOnLight),
                ),
              ),
            ),
          ),
          for (final (i, item) in sampleActivity.indexed)
            ListRow(
              icon: item.icon,
              title: item.title,
              subtitle: item.when,
              value: formatMoney(item.cents, showPlus: true),
              showDivider: i < sampleActivity.length - 1,
            ),
        ],
      ),
    );
  }
}
