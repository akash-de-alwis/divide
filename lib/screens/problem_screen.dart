import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../update/app_updater.dart';
import '../update/update_row.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/empty_card.dart';

/// Shown when the saved data cannot be opened. Updating still works from
/// here, so a new version can repair the problem.
class ProblemScreen extends StatelessWidget {
  const ProblemScreen({super.key, required this.updater});

  final AppUpdater updater;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 40),
            const EmptyCard(
              icon: Icons.sync_problem_rounded,
              title: 'Your saved data did not open',
              text:
                  'Nothing has been deleted. Try again, or check for an '
                  'update. Please do not uninstall the app, because that '
                  'would delete your data.',
            ),
            const SizedBox(height: 10),
            AppCard.white(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: UpdateRow(updater: updater, showDivider: false),
            ),
            const SizedBox(height: 16),
            PrimaryButton(label: 'Try again', onTap: context.readStore.load),
          ],
        ),
      ),
    );
  }
}
