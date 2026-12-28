import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/divide_plan.dart';
import '../theme/app_theme.dart';
import '../util/month.dart';
import '../widgets/animated_items.dart';
import '../widgets/app_sheet.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/empty_card.dart';
import '../widgets/list_row.dart';
import '../widgets/pressable.dart';
import '../widgets/screen_header.dart';
import 'plan_screen.dart';
import 'template_sheets.dart';

/// Opens the templates, which can be used for [month].
Future<void> openTemplates(BuildContext context, Month month) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => TemplatesScreen(month: month)),
);

class TemplatesScreen extends StatefulWidget {
  const TemplatesScreen({super.key, required this.month});

  final Month month;

  @override
  State<TemplatesScreen> createState() => _TemplatesScreenState();
}

/// What can be done with a template. Deleting happens in the sheet itself.
enum _Action { use, edit, rename, duplicate, setDefault }

class _TemplatesScreenState extends State<TemplatesScreen> {
  Future<void> _open(TemplateRecord template) async {
    final action = await showAppSheet<_Action>(
      context,
      title: template.name,
      builder: (_) => _Actions(month: widget.month, template: template),
    );
    if (action == null || !mounted) return;
    final store = context.readStore;
    switch (action) {
      case _Action.use:
        final used = await startWithTemplate(context, widget.month, template);
        if (used && mounted) Navigator.pop(context);
      case _Action.edit:
        await openTemplateEditor(context, template);
      case _Action.rename:
        await showRenameTemplateSheet(context, template);
      case _Action.duplicate:
        await trySaving(
          context,
          () => store.saveTemplate(
            _copyName(store, template.name),
            template.divides,
          ),
        );
      case _Action.setDefault:
        await trySaving(
          context,
          () =>
              store.setDefaultTemplate(template.isDefault ? null : template.id),
        );
    }
  }

  /// For example "Normal month copy", or "Normal month copy 2" when that is
  /// taken.
  static String _copyName(AppStore store, String name) {
    for (var i = 1; ; i++) {
      final end = i == 1 ? ' copy' : ' copy $i';
      final room = templateNameLength - end.length;
      final start = name.characters.length > room
          ? name.characters.take(room).toString().trimRight()
          : name;
      if (templateNameProblem(store, '$start$end') == null) return '$start$end';
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final templates = store.templates;
    final month = widget.month;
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
            title: 'Templates',
            leading: CircleIconButton(
              icon: Icons.arrow_back_rounded,
              label: 'Back',
              onTap: () => Navigator.pop(context),
            ),
            trailing: CircleIconButton(
              icon: Icons.add_rounded,
              label: 'New template',
              onTap: () => openTemplateEditor(context),
            ),
          ),
          const SizedBox(height: 12),
          if (templates.isEmpty)
            EmptyCard(
              icon: Icons.bookmarks_outlined,
              title: 'Make your first template',
              text:
                  'A template keeps a set of divides with their sub-items, so '
                  'you can start any month with it. You can have several, such '
                  'as Normal month and Festival month.',
              action: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  if (store.record(month).divides.isNotEmpty)
                    PrimaryButton(
                      label: 'Save ${month.name} as template',
                      onTap: () => showSaveAsTemplateSheet(context, month),
                    ),
                  PrimaryButton.quiet(
                    label: 'Create from scratch',
                    onTap: () => openTemplateEditor(context),
                  ),
                ],
              ),
            ),
          AnimatedItems(
            items: templates,
            keyOf: (template) => template.id,
            itemBuilder: (_, template, _) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _TemplateCard(
                template: template,
                onTap: () => _open(template),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template, required this.onTap});

  final TemplateRecord template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    pressedScale: 0.98,
    child: AppCard.white(
      padding: const EdgeInsets.fromLTRB(16, 3, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListRow(
            icon: template.isDefault
                ? Icons.star_rounded
                : Icons.bookmark_outline_rounded,
            iconColor: template.isDefault ? AppColors.accent : null,
            title: template.name,
            subtitle: describeTemplate(template),
            trailing: const Icon(
              Icons.more_horiz_rounded,
              color: AppColors.mutedOnLight,
            ),
            showDivider: false,
          ),
          // The looks of the divides, to tell templates apart quickly.
          ExcludeSemantics(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final DividePlan(:details) in template.divides.take(14))
                  IconCircle(
                    icon: details.icon.data,
                    size: 32,
                    background: details.colour.color,
                    foreground: AppColors.white,
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Actions extends StatelessWidget {
  const _Actions({required this.month, required this.template});

  final Month month;
  final TemplateRecord template;

  @override
  Widget build(BuildContext context) {
    void choose(_Action action) => Navigator.pop(context, action);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryButton(
          label: 'Use for ${month.label}',
          onTap: () => choose(_Action.use),
        ),
        const SizedBox(height: 6),
        for (final (action, icon, label) in [
          (_Action.edit, Icons.edit_outlined, 'Edit'),
          (_Action.rename, Icons.title_rounded, 'Rename'),
          (_Action.duplicate, Icons.copy_rounded, 'Duplicate'),
          (
            _Action.setDefault,
            template.isDefault
                ? Icons.star_rounded
                : Icons.star_outline_rounded,
            template.isDefault ? 'Stop using as default' : 'Make default',
          ),
        ])
          ListRow(icon: icon, title: label, onTap: () => choose(action)),
        const SizedBox(height: 14),
        Text(
          'Editing or deleting a template never changes your months.',
          textAlign: TextAlign.center,
          style: appText(13, color: AppColors.mutedOnLight, height: 1.4),
        ),
        const SizedBox(height: 14),
        RemoveButton(
          label: 'Delete this template',
          onRemove: () async {
            await context.readStore.deleteTemplate(template.id);
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ],
    );
  }
}
