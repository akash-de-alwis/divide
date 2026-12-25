import 'package:material_ui/material_ui.dart';

import '../backup/backup_sheets.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_text_field.dart';
import '../widgets/buttons.dart';
import '../widgets/list_row.dart';
import 'sheets.dart';

/// First launch: a greeting, then the owner's name, then the salary.
/// Nothing is saved until the last step.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _name = TextEditingController();
  int _step = 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _go(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
  }

  void _nameDone() {
    if (_name.text.trim().isNotEmpty) _go(2);
  }

  (IconData, String, String) get _heading => switch (_step) {
    0 => (
      Icons.donut_large_rounded,
      'Welcome to DIVIDE',
      'See where your salary goes, month by month.',
    ),
    1 => (
      Icons.person_rounded,
      'What is your name?',
      'DIVIDE uses it to greet you.',
    ),
    _ => (
      Icons.payments_outlined,
      'Hello, ${_name.text.trim()}',
      "How much is this month's salary?",
    ),
  };

  Widget _panel(BuildContext context) => switch (_step) {
    0 => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryButton(label: 'Start', onTap: () => _go(1)),
        const SizedBox(height: 8),
        PrimaryButton.quiet(
          label: 'Restore a backup',
          onTap: () => restoreFromBackup(context),
        ),
      ],
    ),
    1 => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: _name,
          hint: 'Your name',
          maxLength: nameLength,
          capitalization: TextCapitalization.words,
          autofocus: true,
          onSubmitted: _nameDone,
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder(
          valueListenable: _name,
          builder: (_, value, _) => PrimaryButton(
            label: 'Continue',
            onTap: value.text.trim().isEmpty ? null : _nameDone,
          ),
        ),
      ],
    ),
    _ => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalaryForm(
          month: context.readStore.today,
          saveLabel: 'Save and open DIVIDE',
          keyHeight: 46,
          onSave: (month, cents) => context.readStore.finishWelcome(
            _name.text,
            month: month,
            salary: cents,
          ),
        ),
        const SizedBox(height: 8),
        PrimaryButton.quiet(
          label: 'I will add it later',
          onTap: () => context.readStore.finishWelcome(_name.text),
        ),
      ],
    ),
  };

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(_step - 1);
      },
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) => Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: AnimatedSwitcher(
                        duration: AppMotion.standard,
                        child: _Heading(_heading, key: ValueKey(_step)),
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.84,
                ),
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
                ),
                child: AnimatedSize(
                  duration: AppMotion.standard,
                  curve: AppMotion.curve,
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
                    child: KeyedSubtree(
                      key: ValueKey(_step),
                      child: _panel(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.content, {super.key});

  final (IconData, String, String) content;

  @override
  Widget build(BuildContext context) {
    final (icon, title, text) = content;
    return Column(
      children: [
        IconCircle(
          icon: icon,
          size: 72,
          background: AppColors.accent,
          foreground: AppColors.white,
        ),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: appText(28, weight: FontWeight.w700, color: AppColors.white),
        ),
        const SizedBox(height: 8),
        Text(
          text,
          textAlign: TextAlign.center,
          style: appText(15, color: AppColors.mutedOnDark, height: 1.4),
        ),
      ],
    );
  }
}
