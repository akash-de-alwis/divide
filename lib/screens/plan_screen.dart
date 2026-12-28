import 'package:material_ui/material_ui.dart';

import '../data/app_database.dart';
import '../data/app_store.dart';
import '../data/divide_plan.dart';
import '../data/divide_record.dart';
import '../data/month_record.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../util/month.dart';
import '../widgets/app_sheet.dart';
import '../widgets/app_text_field.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/figure.dart';
import '../widgets/list_row.dart';
import '../widgets/reorderable_items.dart';
import '../widgets/screen_header.dart';
import '../widgets/spent_bar.dart';
import '../widgets/warning_box.dart';
import 'divide_screen.dart';
import 'divide_sheets.dart';
import 'divides_screen.dart';
import 'template_sheets.dart';

/// Creates a template, or changes [template].
Future<void> openTemplateEditor(
  BuildContext context, [
  TemplateRecord? template,
]) => Navigator.push(
  context,
  MaterialPageRoute<void>(
    builder: (_) => PlanScreen._(
      title: template == null ? 'New template' : 'Edit template',
      month: context.readStore.selected,
      template: template,
      plans: template?.divides ?? const [],
      kept: null,
    ),
  ),
);

/// Lets the owner change [plans] before they go into [month], beside the
/// divides it keeps. Returns null when the owner goes back instead.
Future<List<DividePlan>?> reviewPlans(
  BuildContext context,
  Month month,
  List<DividePlan> plans,
  List<DivideRecord> kept,
) => Navigator.push(
  context,
  MaterialPageRoute<List<DividePlan>>(
    builder: (_) => PlanScreen._(
      title: 'Check ${month.name}',
      month: month,
      template: null,
      plans: plans,
      kept: kept,
    ),
  ),
);

/// Divides that are changed here without saving, until the button is tapped.
class PlanScreen extends StatefulWidget {
  const PlanScreen._({
    required this.title,
    required this.month,
    required this.template,
    required this.plans,
    required this.kept,
  });

  final String title;
  final Month month;

  /// The template being changed, or null for a new one or for a month.
  final TemplateRecord? template;
  final List<DividePlan> plans;

  /// Divides of [month] that stay, or null when this is about a template.
  final List<DivideRecord>? kept;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

/// A plan with a key that stays the same while it is changed and moved.
typedef _Draft = ({int key, DividePlan plan});

/// A draft with its amounts worked out.
typedef _Row = ({int key, DividePlan plan, DivideRecord divide});

class _PlanScreenState extends State<PlanScreen> {
  late final _name = TextEditingController(text: widget.template?.name)
    ..addListener(() => setState(() {}));
  late List<_Draft> _drafts = [
    for (final (i, plan) in widget.plans.indexed) (key: i, plan: plan),
  ];
  late int _nextKey = _drafts.length;

  /// From then on the template's own name is in use, which is no problem.
  bool _saved = false;

  bool get _ofTemplate => widget.kept == null;

  List<DividePlan> get _plans => [for (final draft in _drafts) draft.plan];

  bool get _changed =>
      !samePlans(widget.plans, _plans) ||
      _name.text.trim() != (widget.template?.name ?? '');

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _put(int key, DividePlan plan) => setState(
    () => _drafts = [
      for (final draft in _drafts)
        draft.key == key ? (key: key, plan: plan) : draft,
    ],
  );

  void _add(DividePlan plan) =>
      setState(() => _drafts = [..._drafts, (key: _nextKey++, plan: plan)]);

  void _remove(int key) => setState(
    () => _drafts = [
      for (final draft in _drafts)
        if (draft.key != key) draft,
    ],
  );

  void _move(List<_Row> shown, int from, int to) {
    final keys = [for (final row in shown) row.key];
    keys.insert(to, keys.removeAt(from));
    final drafts = {for (final draft in _drafts) draft.key: draft};
    setState(() => _drafts = [for (final key in keys) ?drafts[key]]);
  }

  MonthRecord _record(AppStore store) => planMonth(
    widget.month,
    _plans,
    income: _ofTemplate ? 0 : store.record(widget.month).total,
    kept: widget.kept ?? const [],
  );

  PlanTarget get _target =>
      (record: _record(context.readStore), ofTemplate: _ofTemplate);

  void _editDivide([_Row? row]) {
    FocusScope.of(context).unfocus();
    showPlanDivideSheet(
      context,
      _target,
      divide: row?.divide,
      onSave: (details) {
        final named = details.trimmed();
        row == null
            ? _add(DividePlan(named))
            : _put(row.key, DividePlan(named, row.plan.items));
      },
      onRemove: row == null ? null : () => _remove(row.key),
    );
  }

  /// Changes the sub-item at [index], or adds one.
  void _editItem(_Row row, [int? index]) {
    FocusScope.of(context).unfocus();
    void put(List<ItemPlan> items) =>
        _put(row.key, DividePlan(row.plan.details, items));
    final items = row.plan.items;
    showPlanItemSheet(
      context,
      _target,
      row.divide,
      item: index == null ? null : row.divide.items[index],
      onSave: (item) => put([
        for (final (i, old) in items.indexed) i == index ? item : old,
        if (index == null) item,
      ]),
      onRemove: () => put([
        for (final (i, old) in items.indexed)
          if (i != index) old,
      ]),
    );
  }

  Future<void> _save() async {
    if (_ofTemplate) {
      final id = widget.template?.id;
      await context.readStore.saveTemplate(_name.text, _plans, id: id);
      if (!mounted) return;
      _saved = true;
      showNote(context, 'Template saved.');
      Navigator.pop(context);
    } else {
      Navigator.pop(context, _plans);
    }
  }

  Future<void> _askToLeave() async {
    FocusScope.of(context).unfocus();
    final leave = await showAppSheet<bool>(
      context,
      title: 'Leave without saving?',
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'What you changed here will be lost.',
              style: appText(14, color: AppColors.mutedOnLight, height: 1.4),
            ),
          ),
          PrimaryButton(
            label: 'Keep editing',
            onTap: () => Navigator.pop(context, false),
          ),
          PrimaryButton.quiet(
            label: 'Leave without saving',
            onTap: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if ((leave ?? false) && mounted) Navigator.pop(context);
  }

  /// Why it cannot be saved yet, or null when it can.
  String? _problem(AppStore store) =>
      (_ofTemplate && !_saved
          ? templateNameProblem(store, _name.text, except: widget.template?.id)
          : null) ??
      (_drafts.isEmpty ? 'Add a divide first' : null);

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final record = _record(store);
    final rows = [
      for (final (i, draft) in _drafts.indexed)
        (
          key: draft.key,
          plan: draft.plan,
          divide: record.divides[(widget.kept?.length ?? 0) + i],
        ),
    ];
    final problem = _problem(store);
    return PopScope(
      canPop: !_changed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askToLeave();
      },
      child: Scaffold(
        // Only the name at the top is typed here, above the keyboard.
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                MediaQuery.paddingOf(context).top + 4,
                16,
                10,
              ),
              child: ScreenHeader(
                title: widget.title,
                leading: CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Back',
                  onTap: () => Navigator.maybePop(context),
                ),
                trailing: CircleIconButton(
                  icon: Icons.add_rounded,
                  label: 'New divide',
                  onTap: _editDivide,
                ),
              ),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    sliver: SliverToBoxAdapter(
                      child: _ofTemplate
                          ? _TemplateCard(
                              name: _name,
                              divides: record.divides,
                              onAdd: _editDivide,
                            )
                          : _ReviewCard(record: record, kept: widget.kept!),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: ReorderableItems<_Row>(
                      items: rows,
                      keyOf: (row) => row.key,
                      onMove: _move,
                      itemBuilder: (_, row, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _PlanCard(
                          divide: row.divide,
                          handleIndex: rows.length > 1 ? i : null,
                          onTap: () => _editDivide(row),
                          onItem: (index) => _editItem(row, index),
                          onAddItem: () => _editItem(row),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                10,
                16,
                14 + bottomInset(context),
              ),
              child: SaveButton(
                label:
                    problem ??
                    (_ofTemplate
                        ? 'Save template'
                        : record.overBy > 0
                        ? 'Save anyway'
                        : 'Save to ${widget.month.name}'),
                onSave: problem == null ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The template's name and what its divides add up to.
class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.name,
    required this.divides,
    required this.onAdd,
  });

  final TextEditingController name;
  final List<DivideRecord> divides;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    // Without income, percentages have no amount.
    final amounts = divides.fold(0, (sum, d) => sum + d.cents);
    final percent = divides.fold(0, (sum, d) => sum + (d.percent ?? 0));
    return AppCard.white(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: name,
            hint: 'Name, such as Normal month',
            maxLength: templateNameLength,
          ),
          const SizedBox(height: 16),
          if (divides.isEmpty) ...[
            Text(
              'Add the divides you want in every month that uses this '
              'template, such as Transport, Savings and Food.',
              textAlign: TextAlign.center,
              style: appText(14, color: AppColors.mutedOnLight, height: 1.4),
            ),
            const SizedBox(height: 16),
            PrimaryButton.quiet(label: 'Add a divide', onTap: onAdd),
          ] else
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: Figure(
                    label: 'Fixed and Auto',
                    value: context.money(amounts),
                    onLight: true,
                  ),
                ),
                Expanded(
                  child: Figure(
                    label: 'Percentages',
                    value: formatPercent(percent),
                    warn: percent > 10000,
                    onLight: true,
                  ),
                ),
              ],
            ),
          if (percent > 10000) ...[
            const SizedBox(height: 14),
            const WarningBox('The percentages are more than 100% together.'),
          ],
        ],
      ),
    );
  }
}

/// The month as it would be, with a warning while it needs too much.
class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.record, required this.kept});

  final MonthRecord record;
  final List<DivideRecord> kept;

  @override
  Widget build(BuildContext context) {
    final month = record.month.name;
    final fixed = record.divides.fold(
      0,
      (sum, d) => d.percent == null ? sum + d.cents : sum,
    );
    final (what, over) = fixed > record.total
        ? ('The fixed amounts are', fixed - record.total)
        : ('The divides are', record.overBy);
    final staying = kept.fold(0, (sum, d) => sum + d.cents);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DivideOverview(
          record: record,
          warning:
              '$what ${context.money(over)} more than the income of $month. '
              'Tap a divide to change or remove it. Nothing is saved yet.',
        ),
        if (kept.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 2),
            child: Text(
              'This includes ${context.money(staying)} for what stays in '
              '$month: ${namesOf([for (final d in kept) d.name])}.',
              style: appText(13, color: AppColors.mutedOnDark, height: 1.4),
            ),
          ),
      ],
    );
  }
}

/// One divide with its sub-items, all of them open to change.
class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.divide,
    required this.handleIndex,
    required this.onTap,
    required this.onItem,
    required this.onAddItem,
  });

  final DivideRecord divide;
  final int? handleIndex;
  final VoidCallback onTap;
  final ValueChanged<int> onItem;
  final VoidCallback onAddItem;

  String _value(BuildContext context, SubItem item) => switch (item.cents) {
    final cents? => context.money(cents),
    null => noAmountSet,
  };

  @override
  Widget build(BuildContext context) => AppCard.white(
    padding: const EdgeInsets.fromLTRB(16, 3, 16, 16),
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
                value: divide.percent != null && divide.cents == 0
                    ? null
                    : divide.plannedText(context),
                showDivider: false,
                onTap: onTap,
              ),
            ),
            if (handleIndex case final index?)
              DragHandle(index: index, name: divide.name),
          ],
        ),
        for (final (i, item) in divide.items.indexed)
          ListRow(
            icon: divide.icon.data,
            title: item.name,
            value: _value(context, item),
            onTap: () => onItem(i),
          ),
        if (divide.items.isNotEmpty) ...[
          const SizedBox(height: 14),
          SubItemsTotal(divide: divide),
        ],
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinePill(
            icon: Icons.add_rounded,
            label: 'Add sub-item',
            onTap: onAddItem,
          ),
        ),
      ],
    ),
  );
}
