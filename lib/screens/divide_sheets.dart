import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_database.dart';
import '../data/app_store.dart';
import '../data/divide_look.dart';
import '../data/divide_record.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../util/month.dart';
import '../widgets/amount_preview.dart';
import '../widgets/app_sheet.dart';
import '../widgets/app_text_field.dart';
import '../widgets/buttons.dart';
import '../widgets/choice_switch.dart';
import '../widgets/keypad.dart';
import '../widgets/list_row.dart';
import '../widgets/pressable.dart';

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
      builder: (_) => _DivideForm(month: month, divide: divide),
    ) ??
    false;

class _DivideForm extends StatefulWidget {
  const _DivideForm({required this.month, required this.divide});

  final Month month;
  final DivideRecord? divide;

  @override
  State<_DivideForm> createState() => _DivideFormState();
}

class _DivideFormState extends State<_DivideForm> {
  late final _name = TextEditingController(text: widget.divide?.name);
  late DivideIcon _icon = widget.divide?.icon ?? DivideIcon.wallet;
  late DivideColour _colour = widget.divide?.colour ?? _unusedColour();
  late DivideKind _kind = widget.divide?.kind ?? DivideKind.spending;
  late bool _isPercent = widget.divide?.percent != null;

  // Kept apart, so switching there and back loses nothing.
  late var _fixed = AmountEntry.fromCents(widget.divide?.saved.fixedCents ?? 0);
  late var _percent = AmountEntry.fromCents(widget.divide?.percent ?? 0);

  AmountEntry get _entry => _isPercent ? _percent : _fixed;

  DivideColour _unusedColour() {
    final used = {
      for (final divide in context.readStore.record(widget.month).divides)
        divide.colour,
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
    final store = context.readStore;
    final details = DivideDetails(
      name: _name.text,
      icon: _icon,
      colour: _colour,
      kind: _kind,
      isPercent: _isPercent,
      amount: _entry.cents,
    );
    if (widget.divide case final divide?) {
      await store.updateDivide(divide.id, details);
    } else {
      await store.addDivide(widget.month, details);
    }
    if (mounted) Navigator.pop(context, false);
  }

  Future<void> _remove() async {
    await context.readStore.deleteDivide(widget.divide!.id);
    if (mounted) Navigator.pop(context, true);
  }

  /// What the typed amount means for the month, and whether it is too much.
  (String, bool) _hint() {
    final record = context.store.record(widget.month);
    if (record.total == 0) {
      return _isPercent
          ? ('Worked out when ${widget.month.name} has income', false)
          : ('${widget.month.name} has no income yet', false);
    }
    final cents = _isPercent
        ? percentShare(record.total, _entry.cents)
        : _entry.cents;
    final left = record.unallocated + (widget.divide?.cents ?? 0) - cents;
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
          options: const ['Fixed amount', 'Percentage'],
          index: _isPercent ? 1 : 0,
          onSelect: (i) => setState(() => _isPercent = i == 1),
        ),
        const SizedBox(height: 6),
        AmountPreview(
          entry: _entry,
          isPercent: _isPercent,
          month: widget.month,
          divide: widget.divide?.id,
          onChanged: _type,
        ),
        _Hint(hint, warn: tooMuch),
        const SizedBox(height: 10),
        AmountKeypad(entry: _entry, keyHeight: 48, onChanged: _type),
        const SizedBox(height: 8),
        _NamedSaveButton(
          name: _name,
          label: widget.divide == null ? 'Create divide' : 'Save changes',
          onSave: _entry.cents == 0 ? null : _save,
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
  builder: (_) => _SubItemForm(divide: divide, item: item),
);

class _SubItemForm extends StatefulWidget {
  const _SubItemForm({required this.divide, required this.item});

  final DivideRecord divide;

  /// Null for a new sub-item.
  final SubItem? item;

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
        _entry = AmountEntry.fromCents(item.cents);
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
    final store = context.readStore;
    if (widget.item case final item?) {
      await store.updateSubItem(item.id, _name.text, _entry.cents);
    } else {
      await store.addSubItem(widget.divide.id, _name.text, _entry.cents);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _remove() async {
    await context.readStore.deleteSubItem(widget.item!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final divide = _divide;
    final left = divide.left + (_item?.cents ?? 0) - _entry.cents;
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
          onChanged: _type,
        ),
        if (divide.cents == 0)
          const _Hint(
            'The divide gets its amount when the month has income',
            warn: false,
          )
        else if (left < 0)
          _Hint(
            '${context.money(-left)} more than ${divide.name} has',
            warn: true,
          )
        else
          _Hint('${context.money(left)} left in ${divide.name}', warn: false),
        const SizedBox(height: 12),
        AmountKeypad(entry: _entry, keyHeight: 52, onChanged: _type),
        const SizedBox(height: 8),
        _NamedSaveButton(
          name: _name,
          label: widget.item == null ? 'Add sub-item' : 'Save changes',
          onSave: _entry.cents == 0 ? null : _save,
        ),
        if (widget.item != null) ...[
          const SizedBox(height: 8),
          RemoveButton(label: 'Remove this sub-item', onRemove: _remove),
        ],
      ],
    );
  }
}
