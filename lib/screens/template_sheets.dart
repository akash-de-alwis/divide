import 'package:material_ui/material_ui.dart';

import '../data/app_database.dart';
import '../data/app_store.dart';
import '../data/divide_plan.dart';
import '../theme/app_theme.dart';
import '../util/month.dart';
import '../widgets/app_sheet.dart';
import '../widgets/buttons.dart';
import '../widgets/list_row.dart';
import 'plan_screen.dart';
import 'sheets.dart';

const templateNameLength = 30;

/// Why [name] cannot be given to a template, or null when it can. The template
/// with the id [except] may keep its own.
String? templateNameProblem(AppStore store, String name, {int? except}) {
  final wanted = name.trim().toLowerCase();
  if (wanted.isEmpty) return 'Type a name first';
  final taken = store.templates.any(
    (t) => t.id != except && t.name.toLowerCase() == wanted,
  );
  return taken ? 'Another template has this name' : null;
}

String countDivides(int count) => '$count ${count == 1 ? 'divide' : 'divides'}';

/// For example "Food, Fuel and 3 more".
String namesOf(List<String> names) {
  const most = 3;
  if (names.length > most + 1) {
    return '${names.take(most).join(', ')} and ${names.length - most} more';
  }
  if (names.length < 2) return names.join();
  return '${names.take(names.length - 1).join(', ')} and ${names.last}';
}

/// Runs [save] and tells the owner when it did not work.
Future<bool> trySaving(
  BuildContext context,
  Future<void> Function() save,
) async {
  try {
    await save();
    return true;
  } on Object catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack, library: 'divide'),
    );
    if (context.mounted) showNote(context, 'Not saved. Please try again.');
    return false;
  }
}

/// Puts the divides of [template] into [month]. Asks first when the month has
/// divides, and lets the owner change amounts that need too much. Returns
/// whether they were added.
Future<bool> startWithTemplate(
  BuildContext context,
  Month month,
  TemplateRecord template,
) async {
  final store = context.readStore;
  final TemplateUse? use = store.record(month).divides.isEmpty
      ? TemplateUse.start
      : await showAppSheet(
          context,
          title: 'Use ${template.name}',
          builder: (_) => _UseQuestion(month: month, template: template),
        );
  if (use == null || !context.mounted) return false;

  final record = store.record(month);
  final kept = [
    for (final divide in record.divides)
      if (use != TemplateUse.replace || divide.entries.isNotEmpty) divide,
  ];
  var plans = missingPlans(template.divides, kept);
  final result = planMonth(month, plans, income: record.total, kept: kept);
  if (plans.isNotEmpty && result.overBy > 0) {
    final reviewed = await reviewPlans(context, month, plans, kept);
    if (reviewed == null || !context.mounted) return false;
    plans = reviewed;
  }
  final saved = await trySaving(
    context,
    () => store.usePlans(month, plans, use: use, template: template.id),
  );
  if (saved && context.mounted) {
    showNote(context, '${month.name} now uses ${template.name}.');
  }
  return saved;
}

/// Asks what to do with the divides that the month has already.
class _UseQuestion extends StatelessWidget {
  const _UseQuestion({required this.month, required this.template});

  final Month month;
  final TemplateRecord template;

  @override
  Widget build(BuildContext context) {
    final divides = context.store.record(month).divides;
    final missing = missingPlans(template.divides, divides);
    final kept = [
      for (final divide in divides)
        if (divide.entries.isNotEmpty) divide.name,
    ];
    final removed = [
      for (final divide in divides)
        if (divide.entries.isEmpty) divide.name,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Text(
          '${month.name} already has ${countDivides(divides.length)}. '
          'Your costs are never deleted.',
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: missing.isEmpty
              ? 'Nothing is missing'
              : 'Add only the missing ones',
          onTap: missing.isEmpty
              ? null
              : () => Navigator.pop(context, TemplateUse.add),
        ),
        const SizedBox(height: 8),
        _Text(
          missing.isEmpty
              ? '${month.name} has every divide of this template.'
              : 'Adds ${namesOf([for (final p in missing) p.details.name])}. '
                    'The others stay as they are.',
        ),
        const SizedBox(height: 18),
        PrimaryButton.quiet(
          label: 'Replace them',
          onTap: () => Navigator.pop(context, TemplateUse.replace),
        ),
        const SizedBox(height: 8),
        _Text(
          [
            if (removed.isNotEmpty) 'Removes ${namesOf(removed)}.',
            if (kept.isNotEmpty)
              '${namesOf(kept)} ${kept.length == 1 ? 'has' : 'have'} costs '
                  'and will stay.',
          ].join(' '),
        ),
        const SizedBox(height: 18),
        PrimaryButton.quiet(
          label: 'Cancel',
          onTap: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

/// Lets the owner choose one of the templates. Returns null when closed.
Future<TemplateRecord?> showTemplateChoice(BuildContext context) =>
    showAppSheet<TemplateRecord>(
      context,
      title: 'Choose a template',
      builder: (context) => Column(
        children: [
          for (final template in context.store.templates)
            ListRow(
              icon: Icons.bookmark_outline_rounded,
              title: template.name,
              subtitle: describeTemplate(template),
              onTap: () => Navigator.pop(context, template),
            ),
        ],
      ),
    );

/// For example "5 divides • Default".
String describeTemplate(TemplateRecord template) =>
    '${countDivides(template.divides.length)}'
    '${template.isDefault ? ' • Default' : ''}';

/// Makes a new template of the divides of [month].
Future<void> showSaveAsTemplateSheet(BuildContext context, Month month) async {
  final store = context.readStore;
  final count = countDivides(store.record(month).divides.length);
  final name = await showAppSheet<String>(
    context,
    title: 'Save this month as template',
    builder: (context) => TextSheetForm(
      initial: '',
      hint: 'Name, such as Normal month',
      maxLength: templateNameLength,
      buttonLabel: 'Save template',
      note:
          'Saves the $count of ${month.name} with their sub-items and '
          'amounts. Your salary and costs are not saved in it.',
      problemOf: (text) => templateNameProblem(store, text),
      onSave: (text) async {
        await store.saveMonthAsTemplate(month, text);
        if (context.mounted) Navigator.pop(context, text);
      },
    ),
  );
  if (name != null && context.mounted) {
    showNote(context, '$name is saved in Templates.');
  }
}

Future<void> showRenameTemplateSheet(
  BuildContext context,
  TemplateRecord template,
) => showAppSheet<void>(
  context,
  title: 'Rename template',
  builder: (context) => TextSheetForm(
    initial: template.name,
    hint: 'Name, such as Normal month',
    maxLength: templateNameLength,
    buttonLabel: 'Save name',
    problemOf: (text) =>
        templateNameProblem(context.readStore, text, except: template.id),
    onSave: (text) async {
      await context.readStore.renameTemplate(template.id, text);
      if (context.mounted) Navigator.pop(context);
    },
  ),
);

/// Asks before [template] gets the divides that [month] has now.
Future<void> showUpdateTemplateSheet(
  BuildContext context,
  Month month,
  TemplateRecord template,
) async {
  final updated = await showAppSheet<bool>(
    context,
    title: 'Update ${template.name}?',
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Text(
          'The template will have the same divides, sub-items and amounts as '
          '${month.label}. Your months do not change.',
        ),
        const SizedBox(height: 18),
        SaveButton(
          label: 'Update template',
          onSave: () async {
            await context.readStore.updateTemplate(template, month);
            if (context.mounted) Navigator.pop(context, true);
          },
        ),
        const SizedBox(height: 8),
        PrimaryButton.quiet(
          label: 'Cancel',
          onTap: () => Navigator.pop(context),
        ),
      ],
    ),
  );
  if ((updated ?? false) && context.mounted) {
    showNote(context, '${template.name} is updated.');
  }
}

class _Text extends StatelessWidget {
  const _Text(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: appText(14, color: AppColors.mutedOnLight, height: 1.4),
  );
}
