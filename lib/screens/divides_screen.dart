import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/empty_card.dart';
import '../widgets/screen_header.dart';

/// Holds the place of the divides until they can be created.
class DividesScreen extends StatelessWidget {
  const DividesScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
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
            onTap: onBack,
          ),
        ),
        const SizedBox(height: 12),
        const EmptyCard(
          icon: Icons.donut_large_rounded,
          title: 'Divides are coming soon',
          text:
              'After a later update you can split your salary here into parts '
              'such as Transport, Savings and Food.',
        ),
      ],
    );
  }
}
