import 'package:material_ui/material_ui.dart';

import '../data/app_database.dart';
import '../data/app_store.dart';
import '../data/divide_record.dart';
import '../data/month_record.dart';
import '../theme/app_theme.dart';
import '../util/month.dart';
import '../widgets/app_sheet.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/dark_pill.dart';
import '../widgets/empty_card.dart';
import '../widgets/figure.dart';
import '../widgets/list_row.dart';
import '../widgets/money_text.dart';
import '../widgets/month_stepper.dart';
import '../widgets/pressable.dart';
import '../widgets/reorderable_items.dart';
import '../widgets/screen_header.dart';
import '../widgets/share_bar.dart';
import '../widgets/spent_bar.dart';
import '../widgets/warning_box.dart';
import 'divide_screen.dart';
import 'divide_sheets.dart';
import 'sheets.dart';
import 'template_sheets.dart';
import 'templates_screen.dart';

/// How the selected month's income is divided.
class DividesScreen extends StatelessWidget {
  const DividesScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.paddingOf(context).top + 4,
            16,
            10,
          ),
          child: Column(
            children: [
              ScreenHeader(
                title: 'Divides',
                leading: CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Back to Home',
                  onTap: onBack,
                ),
                trailing: CircleIconButton(
                  icon: Icons.add_rounded,
                  label: 'New divide',
                  onTap: () => showDivideSheet(context, store.selected),
                ),
              ),
              MonthStepper(month: store.selected, onChanged: store.select),
            ],
          ),
        ),
        Expanded(
          child: _MonthDivides(
            key: ValueKey(store.selected),
            month: store.selected,
          ),
        ),
      ],
    );
  }
}

class _MonthDivides extends StatefulWidget {
  const _MonthDivides({super.key, required this.month});

  final Month month;

  @override
  State<_MonthDivides> createState() => _MonthDividesState();
}

class _MonthDividesState extends State<_MonthDivides> {
  /// The order just dragged, shown until it is saved.
  List<DivideRecord>? _moved;

  /// [shown] may still have a removed divide that is closing.
  Future<void> _move(List<DivideRecord> shown, int from, int to) async {
    final saved = {
      for (final d in context.readStore.record(widget.month).divides) d.id,
    };
    final moved = [...shown];
    moved.insert(to, moved.removeAt(from));
    moved.removeWhere((divide) => !saved.contains(divide.id));
    setState(() => _moved = moved);
    try {
      await context.readStore.orderDivides([for (final d in moved) d.id]);
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'divide'),
      );
      if (mounted) showNote(context, 'The new order was not saved.');
    }
    // A later drag may already be waiting to be saved.
    if (mounted && identical(_moved, moved)) setState(() => _moved = null);
  }

  Future<void> _copy(Month from) async {
    await context.readStore.copyDivides(from, widget.month);
    if (mounted) {
      showNote(context, 'Divides copied from ${from.label}.');
    }
  }

  void _open(DivideRecord divide) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => DivideScreen(id: divide.id)),
  );

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final record = store.record(widget.month);
    final divides = _moved ?? record.divides;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.list(
            children: [
              DivideOverview(record: record),
              const SizedBox(height: 10),
              _TemplatePills(month: widget.month),
              const SizedBox(height: 10),
              if (divides.isEmpty)
                _Empty(
                  month: widget.month,
                  copyFrom: store.monthToCopy(widget.month),
                  onCopy: _copy,
                ),
            ],
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, navBarClearance(context)),
          sliver: ReorderableItems(
            items: divides,
            keyOf: (divide) => divide.id,
            onMove: _move,
            itemBuilder: (_, divide, i) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _DivideCard(
                divide: divide,
                handleIndex: divides.length > 1 ? i : null,
                onTap: () => _open(divide),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Unallocated money and how the income is shared.
class DivideOverview extends StatelessWidget {
  const DivideOverview({super.key, required this.record, this.warning});

  final MonthRecord record;

  /// Said in place of the usual warning when too much is divided.
  final String? warning;

  @override
  Widget build(BuildContext context) {
    final over = record.overBy;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Unallocated', style: appText(15, color: AppColors.mutedOnDark)),
          const SizedBox(height: 2),
          BalanceText(
            cents: record.unallocated,
            size: 38,
            color: over > 0 ? AppColors.warningOnDark : AppColors.white,
          ),
          const SizedBox(height: 14),
          ShareBar(
            whole: record.total,
            parts: [
              for (final divide in record.divides)
                (id: divide.id, size: divide.cents, color: divide.colour.color),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Expanded(
                child: Figure(
                  label: 'Income',
                  value: context.money(record.total),
                ),
              ),
              for (final kind in DivideKind.values)
                Expanded(
                  child: Figure(
                    label: kind.label,
                    value: context.money(record.divided(kind)),
                  ),
                ),
            ],
          ),
          if (over > 0) ...[
            const SizedBox(height: 16),
            WarningBox(
              warning ??
                  'You have divided ${context.money(over)} more than your '
                      'income. Make a divide smaller to fix it.',
            ),
          ],
          if (record.total == 0 && record.divides.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              '${record.month.name} has no income yet. Add the salary and '
              'percentages are worked out from it.',
              style: appText(13, color: AppColors.mutedOnDark, height: 1.4),
            ),
            const SizedBox(height: 14),
            ActionPill(
              icon: Icons.payments_outlined,
              label: 'Add salary',
              onTap: () => showSalarySheet(context, record.month),
            ),
          ],
        ],
      ),
    );
  }
}

/// Opens the templates, and saves the month's divides into one.
class _TemplatePills extends StatelessWidget {
  const _TemplatePills({required this.month});

  final Month month;

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        DarkPill(
          icon: Icons.bookmarks_outlined,
          label: 'Templates',
          onTap: () => openTemplates(context, month),
        ),
        if (store.templateToUpdate(month) case final template?)
          DarkPill(
            icon: Icons.sync_rounded,
            label: 'Update template',
            onTap: () => showUpdateTemplateSheet(context, month, template),
          ),
        if (store.record(month).divides.isNotEmpty)
          DarkPill(
            icon: Icons.bookmark_add_outlined,
            label: 'Save this month as template',
            onTap: () => showSaveAsTemplateSheet(context, month),
          ),
      ],
    );
  }
}

/// Offers the ways to begin a month: a template, the month before, or nothing.
class _Empty extends StatelessWidget {
  const _Empty({
    required this.month,
    required this.copyFrom,
    required this.onCopy,
  });

  final Month month;
  final Month? copyFrom;
  final Future<void> Function(Month from) onCopy;

  @override
  Widget build(BuildContext context) {
    void create() => showDivideSheet(context, month);
    final templates = context.store.templates;
    final copyFrom = this.copyFrom;
    if (templates.isEmpty && copyFrom == null) {
      return EmptyCard(
        icon: Icons.donut_large_rounded,
        title: 'Divide your income',
        text:
            'Create a divide for each thing your money is for, such as '
            'Transport, Savings and Food.',
        action: PrimaryButton(label: 'Create a divide', onTap: create),
      );
    }
    final suggested =
        templates.length == 1 || (templates.firstOrNull?.isDefault ?? false)
        ? templates.first
        : null;
    Future<void> choose() async {
      final chosen = await showTemplateChoice(context);
      if (chosen != null && context.mounted) {
        await startWithTemplate(context, month, chosen);
      }
    }

    return EmptyCard(
      // With templates there are up to four buttons to show.
      icon: templates.isEmpty ? Icons.copy_all_rounded : null,
      title: 'Start ${month.name}',
      text: switch (copyFrom) {
        final from? when templates.isEmpty =>
          'Copy the divides and sub-items of ${from.label}. Percentages are '
              'worked out again for this month, and ${from.name} stays as it '
              'is.',
        _ => 'Percentages are worked out from the income of ${month.name}.',
      },
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (suggested != null)
            SaveButton(
              label: 'Use ${suggested.name}',
              onSave: () => startWithTemplate(context, month, suggested),
            ),
          if (templates.length > 1)
            suggested == null
                ? PrimaryButton(label: 'Choose a template', onTap: choose)
                : PrimaryButton.quiet(
                    label: 'Choose another template',
                    onTap: choose,
                  ),
          if (copyFrom case final from?)
            templates.isEmpty
                ? SaveButton(
                    label: 'Copy from ${from.label}',
                    onSave: () => onCopy(from),
                  )
                : SaveButton.quiet(
                    label: 'Copy from ${from.label}',
                    onSave: () => onCopy(from),
                  ),
          PrimaryButton.quiet(label: 'Start empty', onTap: create),
        ],
      ),
    );
  }
}

class _DivideCard extends StatelessWidget {
  const _DivideCard({
    required this.divide,
    required this.handleIndex,
    required this.onTap,
  });

  final DivideRecord divide;

  /// Place in the list for the drag handle, or null for no handle.
  final int? handleIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard.white(
      padding: const EdgeInsets.fromLTRB(16, 3, 16, 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: ListRow(
                  icon: divide.icon.data,
                  iconColor: divide.colour.color,
                  title: divide.name,
                  subtitle: describeDivide(divide),
                  showDivider: false,
                  onTap: onTap,
                ),
              ),
              if (handleIndex case final index?)
                DragHandle(index: index, name: divide.name),
            ],
          ),
          Pressable(
            onTap: onTap,
            pressedScale: 0.98,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                children: [
                  SpentSummary(divide: divide),
                  if (divide.overBy > 0) ...[
                    const SizedBox(height: 12),
                    SubItemsWarning(divide: divide),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
