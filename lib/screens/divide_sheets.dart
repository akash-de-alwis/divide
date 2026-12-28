import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_database.dart';
import '../data/app_store.dart';
import '../data/divide_look.dart';
import '../data/divide_plan.dart';
import '../data/divide_record.dart';
import '../data/month_record.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../util/month.dart';
import '../widgets/amount_preview.dart';
import '../widgets/app_sheet.dart';
import '../widgets/app_text_field.dart';
import '../widgets/buttons.dart';
import '../widgets/choice_switch.dart';
import '../widgets/keypad.dart';
import '../widgets/figure.dart';
import '../widgets/list_row.dart';
import '../widgets/pressable.dart';
import '../widgets/spent_bar.dart';

const divideNameLength = 30;

/// Creates a divide in [month], or changes [divide]. Returns true when the
/// divide was removed.
Future<bool> showDivideSheet(
  BuildContext context,
  Month month, [
  DivideRecord? divide,
]) async =>
    await showAppSheet<bool>(
      context,
      title: divide == null ? 'New divide' : 'Edit divide',
      builder: (context) => _DivideForm(
        month: month,
        divide: divide,
        onSave: (details) => divide == null
            ? context.readStore.addDivide(month, details)
            : context.readStore.updateDivide(divide.id, details),
        onRemove: () => context.readStore.deleteDivide(divide!.id),
      ),
    ) ??
    false;

/// Where divides are changed that are not saved in a month: in a template, or
/// before a template is used.
typedef PlanTarget = ({MonthRecord record, bool ofTemplate});

/// Like [showDivideSheet], but gives the answer to [onSave] and [onRemove].
Future<void> showPlanDivideSheet(
  BuildContext context,
  PlanTarget target, {
  DivideRecord? divide,
  required ValueChanged<DivideDetails> onSave,
  VoidCallback? onRemove,
}) => showAppSheet<bool>(
  context,
  title: divide == null ? 'New divide' : 'Edit divide',
  builder: (_) => _DivideForm(
    month: target.record.month,
    target: target,
    divide: divide,
    onSave: (details) async => onSave(details),
    onRemove: () async => onRemove?.call(),
  ),
);

/// How the amount of a divide is decided, in the order of the switch.
enum _Mode { auto, fixed, percent }

class _DivideForm extends StatefulWidget {
  const _DivideForm({
    required this.month,
    required this.divide,
    required this.onSave,
    required this.onRemove,
    this.target,
  });

  final Month month;
  final DivideRecord? divide;
  final Future<void> Function(DivideDetails details) onSave;
  final Future<void> Function() onRemove;

  /// Null for a divide that is saved in [month].
  final PlanTarget? target;

  @override
  State<_DivideForm> createState() => _DivideFormState();
}

class _DivideFormState extends State<_DivideForm> {
  late final _name = TextEditingController(text: widget.divide?.name);
  late DivideIcon _icon = widget.divide?.icon ?? DivideIcon.wallet;
  late DivideColour _colour = widget.divide?.colour ?? _unusedColour();
  late DivideKind _kind = widget.divide?.kind ?? DivideKind.spending;
  late _Mode _mode = switch (widget.divide) {
    DivideRecord(percent: _?) => _Mode.percent,
    DivideRecord(isAuto: false) => _Mode.fixed,
    _ => _Mode.auto,
  };

  bool get _isPercent => _mode == _Mode.percent;

  // Kept apart, so switching there and back loses nothing.
  late var _fixed = AmountEntry.fromCents(widget.divide?.saved.fixedCents ?? 0);
  late var _percent = AmountEntry.fromCents(widget.divide?.percent ?? 0);

  AmountEntry get _entry => _isPercent ? _percent : _fixed;

  /// As saved now, because the calculator can change the sub-items while this
  /// sheet is open.
  DivideRecord? get _saved => switch (widget.divide) {
    final divide? => context.readStore.findDivide(divide.id)?.$2 ?? divide,
    null => null,
  };

  /// The month's divides, or those being changed with it.
  MonthRecord _record(AppStore store) =>
      widget.target?.record ?? store.record(widget.month);

  DivideColour _unusedColour() {
    final used = {
      for (final divide in _record(context.readStore).divides) divide.colour,
    };
    return DivideColour.values.firstWhere(
      (colour) => !used.contains(colour),
      orElse: () => DivideColour.orange,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _chooseLook() async {
    FocusScope.of(context).unfocus();
    final look = await showAppSheet<(DivideIcon, DivideColour)>(
      context,
      title: 'Icon and colour',
      builder: (_) => _LookForm(icon: _icon, colour: _colour),
    );
    if (look == null || !mounted) return;
    setState(() {
      _icon = look.$1;
      _colour = look.$2;
    });
  }

  void _type(AmountEntry entry) {
    FocusScope.of(context).unfocus();
    // Keys that would go above 100% are ignored.
    if (_isPercent && entry.cents > 10000) return;
    setState(() => _isPercent ? _percent = entry : _fixed = entry);
  }

  Future<void> _save() async {
    final saved = _saved;
    if (_mode == _Mode.auto && saved != null && _autoChanges(saved)) {
      final agreed = await showAppSheet<bool>(
        context,
        title: 'Switch to Auto?',
        builder: (_) => _AutoQuestion(divide: saved),
      );
      if (agreed != true || !mounted) return;
    }
    final details = DivideDetails(
      name: _name.text,
      icon: _icon,
      colour: _colour,
      kind: _kind,
      fixedCents: _mode == _Mode.fixed ? _fixed.cents : null,
      percentPoints: _isPercent ? _percent.cents : null,
    );
    await widget.onSave(details);
    if (mounted) Navigator.pop(context, false);
  }

  Future<void> _remove() async {
    await widget.onRemove();
    if (mounted) Navigator.pop(context, true);
  }

  /// Whether Auto would change the amount that was typed for [divide].
  static bool _autoChanges(DivideRecord divide) =>
      !divide.isAuto &&
      // A percentage without income is an amount that is not known yet.
      (divide.cents == 0 || divide.cents != divide.itemsTotal);

  /// What the amount means for the month, and whether it is too much.
  (String, bool) _hint() {
    final record = _record(context.store);
    final divide = _saved;
    final total = divide?.itemsTotal ?? 0;
    if (_mode == _Mode.auto && total == 0) {
      return ('Add sub-items to it, and their total is its amount', false);
    }
    if (widget.target?.ofTemplate ?? false) {
      return (
        switch (_mode) {
          _Mode.auto => 'Changes with its sub-items',
          _Mode.fixed => 'The same amount in every month',
          _Mode.percent => "Worked out from each month's income",
        },
        false,
      );
    }
    if (record.total == 0) {
      return _isPercent
          ? ('Worked out when ${widget.month.name} has income', false)
          : ('${widget.month.name} has no income yet', false);
    }
    final cents = switch (_mode) {
      _Mode.auto => total,
      _Mode.fixed => _fixed.cents,
      _Mode.percent => percentShare(record.total, _percent.cents),
    };
    final left = record.unallocated + (divide?.cents ?? 0) - cents;
    final amount = _isPercent ? '${context.money(cents)} • ' : '';
    return left < 0
        ? ('$amount${context.money(-left)} more than you have left', true)
        : ('$amount${context.money(left)} left to divide', false);
  }

  @override
  Widget build(BuildContext context) {
    final (hint, tooMuch) = _hint();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Pressable(
              onTap: _chooseLook,
              label: 'Choose icon and colour',
              child: _LookBadge(icon: _icon, colour: _colour),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                controller: _name,
                hint: 'Name, such as Food',
                maxLength: divideNameLength,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ChoiceSwitch(
          options: [for (final kind in DivideKind.values) kind.label],
          index: _kind.index,
          onSelect: (i) => setState(() => _kind = DivideKind.values[i]),
        ),
        const SizedBox(height: 8),
        ChoiceSwitch(
          options: const ['Auto', 'Fixed amount', 'Percentage'],
          index: _mode.index,
          onSelect: (i) => setState(() => _mode = _Mode.values[i]),
        ),
        const SizedBox(height: 6),
        if (_mode == _Mode.auto)
          _AutoAmount(cents: _saved?.itemsTotal ?? 0)
        else
          AmountPreview(
            entry: _entry,
            isPercent: _isPercent,
            month: widget.month,
            divide: widget.divide?.id,
            ofMonth: widget.target == null,
            onChanged: _type,
          ),
        _Hint(hint, warn: tooMuch),
        const SizedBox(height: 10),
        AnimatedSize(
          duration: AppMotion.standard,
          curve: AppMotion.curve,
          alignment: Alignment.topCenter,
          child: _mode == _Mode.auto
              ? const SizedBox(width: double.infinity)
              : AmountKeypad(entry: _entry, keyHeight: 48, onChanged: _type),
        ),
        const SizedBox(height: 8),
        _NamedSaveButton(
          name: _name,
          label: widget.divide == null ? 'Create divide' : 'Save changes',
          onSave: _mode != _Mode.auto && _entry.cents == 0 ? null : _save,
        ),
        if (widget.divide case final divide?) ...[
          if (divide.entries.isNotEmpty) ...[
            const SizedBox(height: 12),
            _Hint(
              'If you remove it, what you spent stays in the list '
              'without a divide.',
              warn: false,
            ),
          ],
          const SizedBox(height: 8),
          RemoveButton(label: 'Remove this divide', onRemove: _remove),
        ],
      ],
    );
  }
}

/// The total of the sub-items, in the place of an amount to type.
class _AutoAmount extends StatelessWidget {
  const _AutoAmount({required this.cents});

  final int cents;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 58,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            cents == 0 ? notSetYet : context.money(cents),
            style: appText(
              cents == 0 ? 30 : 42,
              weight: FontWeight.w600,
              letterSpacing: -1,
              color: cents == 0 ? AppColors.mutedOnLight : AppColors.ink,
            ),
          ),
        ),
      ),
      Text(
        'Auto: total of sub-items',
        textAlign: TextAlign.center,
        style: appText(14, weight: FontWeight.w600, color: AppColors.ink),
      ),
      const SizedBox(height: 4),
    ],
  );
}

/// Shows the typed amount beside the total of the sub-items, before Auto
/// replaces one with the other. Returns true when the owner agrees.
class _AutoQuestion extends StatelessWidget {
  const _AutoQuestion({required this.divide});

  final DivideRecord divide;

  @override
  Widget build(BuildContext context) {
    final total = divide.itemsTotal;
    final amount = context.money(divide.cents);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.tile,
            borderRadius: BorderRadius.circular(AppRadius.tile),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              Figure(
                label: 'The amount you typed',
                value: switch (divide.percent) {
                  final percent? when divide.cents == 0 => formatPercent(
                    percent,
                  ),
                  final percent? => '${formatPercent(percent)} • $amount',
                  null => amount,
                },
                onLight: true,
              ),
              Figure(
                label: 'Total of its sub-items',
                value: total == 0 ? notSetYet : context.money(total),
                onLight: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          total == 0
              ? '${divide.name} will have no amount until a sub-item has one. '
                    'The amount you typed is removed.'
              : '${divide.name} will be ${context.money(total)}, and changes '
                    'with its sub-items. The amount you typed is removed.',
          style: appText(14, color: AppColors.mutedOnLight, height: 1.4),
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Switch to Auto',
          onTap: () => Navigator.pop(context, true),
        ),
        const SizedBox(height: 8),
        PrimaryButton.quiet(
          label: 'Cancel',
          onTap: () => Navigator.pop(context, false),
        ),
      ],
    );
  }
}

/// Coloured icon with a small pencil, showing that it can be changed.
class _LookBadge extends StatelessWidget {
  const _LookBadge({required this.icon, required this.colour});

  final DivideIcon icon;
  final DivideColour colour;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconCircle(
          icon: icon.data,
          size: 56,
          background: colour.color,
          foreground: AppColors.white,
        ),
        Positioned(
          right: -3,
          bottom: -3,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.ink,
              border: Border.all(color: AppColors.white, width: 2),
            ),
            child: const Icon(
              Icons.edit_rounded,
              size: 12,
              color: AppColors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text, {required this.warn});

  final String text;
  final bool warn;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: appText(
      13,
      weight: warn ? FontWeight.w700 : FontWeight.w500,
      color: warn ? AppColors.warning : AppColors.mutedOnLight,
    ),
  );
}

/// Save button that also waits for a name.
class _NamedSaveButton extends StatelessWidget {
  const _NamedSaveButton({
    required this.name,
    required this.label,
    required this.onSave,
  });

  final TextEditingController name;
  final String label;
  final Future<void> Function()? onSave;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: name,
    builder: (context, value, _) {
      final unnamed = value.text.trim().isEmpty;
      return SaveButton(
        label: unnamed && onSave != null ? 'Type a name first' : label,
        onSave: unnamed ? null : onSave,
      );
    },
  );
}

class _LookForm extends StatefulWidget {
  const _LookForm({required this.icon, required this.colour});

  final DivideIcon icon;
  final DivideColour colour;

  @override
  State<_LookForm> createState() => _LookFormState();
}

class _LookFormState extends State<_LookForm> {
  late DivideIcon _icon = widget.icon;
  late DivideColour _colour = widget.colour;

  static const _columns = 5;

  /// Rows of five equal cells.
  Widget _grid(List<Widget> cells) => Column(
    children: [
      for (var row = 0; row < cells.length; row += _columns)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              for (var i = row; i < row + _columns; i++)
                Expanded(
                  child: i < cells.length
                      ? Center(child: cells[i])
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
    ],
  );

  void _choose(VoidCallback change) {
    HapticFeedback.selectionClick();
    setState(change);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _grid([
          for (final colour in DivideColour.values)
            Pressable(
              label: colour.label,
              selected: colour == _colour,
              onTap: () => _choose(() => _colour = colour),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colour.color,
                ),
                child: AnimatedOpacity(
                  duration: AppMotion.quick,
                  opacity: colour == _colour ? 1 : 0,
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 10),
        _grid([
          for (final icon in DivideIcon.values)
            Pressable(
              label: icon.label,
              selected: icon == _icon,
              onTap: () => _choose(() => _icon = icon),
              child: AnimatedContainer(
                duration: AppMotion.quick,
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: icon == _icon ? _colour.color : AppColors.tile,
                ),
                child: Icon(
                  icon.data,
                  size: 23,
                  color: icon == _icon ? AppColors.white : AppColors.ink,
                ),
              ),
            ),
        ]),
        const SizedBox(height: 8),
        PrimaryButton(
          label: 'Use this look',
          onTap: () => Navigator.pop(context, (_icon, _colour)),
        ),
      ],
    );
  }
}

/// Adds a sub-item to [divide], or changes [item].
Future<void> showSubItemSheet(
  BuildContext context,
  DivideRecord divide, [
  SubItem? item,
]) => showAppSheet<void>(
  context,
  title: item == null ? 'New sub-item in ${divide.name}' : 'Edit sub-item',
  builder: (context) => _SubItemForm(
    divide: divide,
    item: item,
    onSave: (name, cents) => item == null
        ? context.readStore.addSubItem(divide.id, name, cents)
        : context.readStore.updateSubItem(item.id, name, cents),
    onRemove: () => context.readStore.deleteSubItem(item!.id),
  ),
);

/// Like [showSubItemSheet], but gives the answer to [onSave] and [onRemove].
Future<void> showPlanItemSheet(
  BuildContext context,
  PlanTarget target,
  DivideRecord divide, {
  SubItem? item,
  required ValueChanged<ItemPlan> onSave,
  VoidCallback? onRemove,
}) => showAppSheet<void>(
  context,
  title: item == null ? 'New sub-item in ${divide.name}' : 'Edit sub-item',
  builder: (_) => _SubItemForm(
    divide: divide,
    item: item,
    target: target,
    onSave: (name, cents) async => onSave((name: name.trim(), cents: cents)),
    onRemove: () async => onRemove?.call(),
  ),
);

class _SubItemForm extends StatefulWidget {
  const _SubItemForm({
    required this.divide,
    required this.item,
    required this.onSave,
    required this.onRemove,
    this.target,
  });

  final DivideRecord divide;

  /// Null for a new sub-item.
  final SubItem? item;
  final Future<void> Function(String name, int? cents) onSave;
  final Future<void> Function() onRemove;

  /// Null for a sub-item that is saved in a month.
  final PlanTarget? target;

  @override
  State<_SubItemForm> createState() => _SubItemFormState();
}

class _SubItemFormState extends State<_SubItemForm> {
  late final _name = TextEditingController(text: widget.item?.name);
  late var _entry = AmountEntry.fromCents(widget.item?.cents ?? 0);

  /// As saved now, because the calculator can change every sub-item while
  /// this sheet is open.
  late DivideRecord _divide = widget.divide;
  late SubItem? _item = widget.item;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final divide = context.store.findDivide(widget.divide.id)?.$2;
    if (divide == null) return;
    _divide = divide;
    for (final item in divide.items) {
      if (item.id != _item?.id) continue;
      if (item.cents != _item!.cents) {
        _entry = AmountEntry.fromCents(item.cents ?? 0);
      }
      _item = item;
    }
  }

  void _type(AmountEntry entry) {
    FocusScope.of(context).unfocus();
    setState(() => _entry = entry);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await widget.onSave(_name.text, _entry.cents == 0 ? null : _entry.cents);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _remove() async {
    await widget.onRemove();
    if (mounted) Navigator.pop(context);
  }

  /// What the typed amount means for the divide, and whether it is too much.
  (String, bool) _hint() {
    final divide = _divide;
    if (_entry.cents == 0) {
      return ('Leave it empty if you do not know the cost yet', false);
    }
    final more = _entry.cents - (_item?.cents ?? 0);
    if (divide.isAuto) {
      final record =
          widget.target?.record ??
          context.store.record(Month.fromId(divide.saved.month));
      final left = record.unallocated - more;
      final total = context.money(divide.cents + more);
      return record.total > 0 && left < 0
          ? ('${context.money(-left)} more than you have left to divide', true)
          : ('${divide.name} will be $total', false);
    }
    if (divide.cents == 0) {
      return widget.target?.ofTemplate ?? false
          ? ("${divide.name} is worked out from each month's income", false)
          : ('The divide gets its amount when the month has income', false);
    }
    final left = divide.left - more;
    return left < 0
        ? ('${context.money(-left)} more than ${divide.name} has', true)
        : ('${context.money(left)} left in ${divide.name}', false);
  }

  @override
  Widget build(BuildContext context) {
    final divide = _divide;
    final (hint, tooMuch) = _hint();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: _name,
          hint: 'Name, such as Bus',
          maxLength: divideNameLength,
        ),
        const SizedBox(height: 8),
        AmountPreview(
          entry: _entry,
          month: Month.fromId(divide.saved.month),
          divide: divide.id,
          ofMonth: widget.target == null,
          onChanged: _type,
        ),
        _Hint(hint, warn: tooMuch),
        const SizedBox(height: 12),
        AmountKeypad(entry: _entry, keyHeight: 52, onChanged: _type),
        const SizedBox(height: 8),
        _NamedSaveButton(
          name: _name,
          label: widget.item == null ? 'Add sub-item' : 'Save changes',
          onSave: _save,
        ),
        if (widget.item != null) ...[
          const SizedBox(height: 8),
          RemoveButton(label: 'Remove this sub-item', onRemove: _remove),
        ],
      ],
    );
  }
}
