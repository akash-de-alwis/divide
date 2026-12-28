import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_database.dart';
import '../data/app_store.dart';
import '../data/divide_record.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../util/month.dart';
import '../widgets/app_sheet.dart';
import '../widgets/buttons.dart';
import '../widgets/choice_switch.dart';
import '../widgets/dark_pill.dart';
import '../widgets/keypad.dart';
import '../widgets/spent_bar.dart';
import 'calculator_screen.dart';
import 'day_sheet.dart';
import 'divide_sheets.dart';
import 'template_sheets.dart';
import 'month_sheet.dart';
import 'sheets.dart';

/// Opens the keypad for a new cost, with [divide] already chosen when given.
Future<void> openAddCost(BuildContext context, {int? divide}) =>
    _open(context, AddScreen(divide: divide));

/// Opens a saved cost or saving, to change or remove it.
Future<void> openEntry(BuildContext context, Entry entry) =>
    _open(context, AddScreen(entry: entry));

Future<void> _open(BuildContext context, AddScreen screen) {
  // A message from before would cover the save button.
  ScaffoldMessenger.of(context).clearSnackBars();
  return Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => AnnotatedRegion(
        // The phone's own buttons are over the white keypad here.
        value: appOverlayStyle.copyWith(
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(resizeToAvoidBottomInset: false, body: screen),
      ),
    ),
  );
}

/// Ids of the chosen divide and sub-item. No divide is a choice as well.
typedef _Choice = ({int? divide, int? item});

/// Records a cost, a saving or extra income, or changes a saved [entry].
class AddScreen extends StatefulWidget {
  const AddScreen({super.key, this.onBack, this.divide, this.entry});

  /// Given when this is a tab, which has the navigation bar over it.
  final VoidCallback? onBack;

  /// Chosen from the start.
  final int? divide;

  /// Null to add something new.
  final Entry? entry;

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  late var _amount = AmountEntry.fromCents(widget.entry?.cents ?? 0);
  late String _note = widget.entry?.note ?? '';
  late bool _isReturn = widget.entry?.isReturn ?? false;
  bool _isIncome = false;

  /// Null means today, also when the app stays open past midnight.
  late DateTime? _day = switch (widget.entry) {
    final entry? => dayFromId(entry.day),
    null => null,
  };

  /// The month whose money it is.
  late Month _month;
  Month? _selected;

  /// Null until the owner has chosen.
  late _Choice? _choice = switch ((widget.entry, widget.divide)) {
    (final entry?, _) => (divide: entry.divide, item: entry.item),
    (null, final divide?) => (divide: divide, item: null),
    _ => null,
  };

  bool get _isNew => widget.entry == null;
  bool get _isTab => widget.onBack != null;
  DateTime get _shownDay => _day ?? context.readStore.todayDay;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final selected = context.store.selected;
    if (_selected == null) {
      _month = switch (widget.entry) {
        final entry? => Month.fromId(entry.month),
        null => selected,
      };
    } else if (_isNew && selected != _selected) {
      // The tab is kept while another month is chosen elsewhere.
      _moveTo(selected);
    }
    // The divide was removed meanwhile, or replaced by restoring a backup.
    if (_isNew && _choice?.divide != null && _divideOf(_choice) == null) {
      _choice = null;
      _isReturn = false;
    }
    _selected = selected;
  }

  DivideRecord? _divideOf(_Choice? choice) {
    for (final divide in context.readStore.record(_month).divides) {
      if (divide.id == choice?.divide) return divide;
    }
    return null;
  }

  static SubItem? _itemOf(DivideRecord? divide, _Choice? choice) {
    for (final item in divide?.items ?? const <SubItem>[]) {
      if (item.id == choice?.item) return item;
    }
    return null;
  }

  /// Changes the month and keeps the choice, by name, because every month has
  /// divides of its own.
  void _moveTo(Month month) {
    if (month == _month) return;
    final divide = _divideOf(_choice);
    final item = _itemOf(divide, _choice);
    _month = month;
    if (_choice?.divide == null) return;
    _choice = null;
    for (final other in context.readStore.record(month).divides) {
      if (other.name != divide?.name) continue;
      int? same;
      for (final otherItem in other.items) {
        if (otherItem.name == item?.name) same = otherItem.id;
      }
      _choice = (divide: other.id, item: same);
      break;
    }
    if (!(_divideOf(_choice)?.isSavings ?? false)) _isReturn = false;
  }

  void _setDay(DateTime day) => setState(() {
    // The month follows the day, unless another month's money was chosen.
    final follows = Month.of(_shownDay) == _month;
    _day = day == context.readStore.todayDay ? null : day;
    if (follows) _moveTo(Month.of(day));
  });

  void _choose(_Choice? choice) {
    HapticFeedback.selectionClick();
    setState(() {
      _choice = choice;
      if (!(_divideOf(choice)?.isSavings ?? false)) _isReturn = false;
    });
  }

  Future<void> _editNote() async {
    final note = await showNoteSheet(
      context,
      _note,
      hint: _isIncome ? 'For example Bonus' : 'For example Lunch with Amma',
    );
    if (note != null && mounted) setState(() => _note = note);
  }

  Future<void> _calculate() async {
    final amount = await calculateAmount(
      context,
      month: _month,
      entry: _amount,
      divide: _choice?.divide,
    );
    if (amount != null && mounted) setState(() => _amount = amount);
  }

  Future<void> _chooseMonth() async {
    final month = await showMonthSheet(context, _month);
    if (month != null && mounted) setState(() => _moveTo(month));
  }

  void _chooseDay() => showDaySheet(
    context,
    day: _shownDay,
    month: _month,
    onDay: _setDay,
    onMonth: (month) => setState(() => _moveTo(month)),
  );

  /// Shows [message] and leaves. The tab starts empty for the next cost.
  void _finish(String message, Future<void> Function() onUndo) {
    if (!mounted) return;
    showNote(context, message, onUndo: onUndo);
    if (widget.onBack case final onBack?) {
      setState(() {
        _amount = const AmountEntry();
        _note = '';
        _isReturn = false;
        _isIncome = false;
        _day = null;
        _choice = null;
      });
      onBack();
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _saveIncome() async {
    final store = context.readStore;
    final month = _month;
    final amount = formatMoney(_amount.cents, store.currency);
    final id = await store.addIncome(month, _amount.cents, _note);
    store.select(month);
    _finish('$amount added to ${month.label}.', () => store.deleteIncome(id));
  }

  Future<void> _saveEntry(DivideRecord? divide, SubItem? item) async {
    final store = context.readStore;
    final details = EntryDetails(
      month: _month,
      day: _shownDay,
      cents: _amount.cents,
      divide: divide?.id,
      item: item?.id,
      isReturn: _isReturn,
      note: _note,
    );
    if (widget.entry case final old?) {
      await store.updateEntry(old.id, details);
      _finish('Changes saved.', () => store.restoreEntry(old));
      return;
    }
    final id = await store.addEntry(details);
    store.select(details.month);
    final amount = formatMoney(details.cents, store.currency);
    _finish(switch (divide) {
      null => '$amount saved without a divide.',
      final divide when !divide.isSavings => '$amount added to ${divide.name}.',
      final divide when details.isReturn =>
        '$amount taken out of ${divide.name}.',
      final divide => '$amount put into ${divide.name}.',
    }, () => store.deleteEntry(id));
  }

  bool _removing = false;

  Future<void> _remove() async {
    if (_removing) return;
    _removing = true;
    final store = context.readStore;
    final entry = widget.entry!;
    try {
      await store.deleteEntry(entry.id);
      final amount = formatMoney(entry.cents, store.currency);
      _finish('$amount removed.', () => store.restoreEntry(entry));
    } on Object catch (error, stack) {
      _removing = false;
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'divide'),
      );
      if (mounted) showNote(context, 'Not removed. Please try again.');
    }
  }

  /// What the plan looks like after saving, and whether it is too much.
  (String, bool) _hint(DivideRecord? divide, SubItem? item) {
    if (_isIncome || divide == null) return ('', false);
    // The saved amount is replaced, not added again.
    final old = widget.entry;
    int without(int spent, bool counted) =>
        counted ? spent - spentIn([old!]) : spent;
    final now = _isReturn ? -_amount.cents : _amount.cents;
    final spent = without(divide.spent, old?.divide == divide.id) + now;
    if (divide.isSavings) {
      final saved = context.money(spent);
      return ('$saved saved in ${_month.name}', false);
    }
    final int left;
    final String name;
    if (item != null) {
      name = item.name;
      final onItem = without(divide.spentOn(item), old?.item == item.id) + now;
      final planned = item.cents;
      if (planned == null) {
        return ('${context.money(onItem)} on $name • $noAmountSet', false);
      }
      left = planned - onItem;
    } else if (divide.cents > 0) {
      name = divide.name;
      final counted = old?.divide == divide.id && divide.isOfPlan(old!);
      left = divide.cents - without(divide.spentOfPlan, counted) - now;
    } else if (divide.isAuto) {
      return ('${context.money(spent)} on ${divide.name} • $notSetYet', false);
    } else {
      return ('', false);
    }
    return left < 0
        ? ('${context.money(-left)} over the plan for $name', true)
        : ('${context.money(left)} left for $name', false);
  }

  String _saveLabel(bool isSavings) {
    if (_isIncome) return 'Add extra income';
    if (!_isNew) return 'Save changes';
    if (!isSavings) return 'Add cost';
    return _isReturn ? 'Take money out' : 'Put money in';
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 60,
        child: Row(
          spacing: 12,
          children: [
            CircleIconButton(
              icon: Icons.arrow_back_rounded,
              label: _isTab ? 'Back to Home' : 'Back',
              onTap: widget.onBack ?? () => Navigator.pop(context),
            ),
            Expanded(
              child: _isNew
                  ? ChoiceSwitch(
                      height: 48,
                      options: const ['Cost', 'Extra income'],
                      index: _isIncome ? 1 : 0,
                      onSelect: (i) => setState(() => _isIncome = i == 1),
                    )
                  : Text(
                      'Edit entry',
                      textAlign: TextAlign.center,
                      style: appText(
                        20,
                        weight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
            ),
            if (_isNew)
              CircleIconButton(
                icon: Icons.calculate_outlined,
                label: 'Calculator',
                onTap: _calculate,
              )
            else
              CircleIconButton(
                icon: Icons.delete_outline_rounded,
                label: 'Remove this entry',
                onTap: _remove,
              ),
          ],
        ),
      ),
    );
  }

  Widget _pills(bool isSavings) {
    // Also shown for a return whose divide is no longer for savings.
    final hasSwitch = !_isIncome && (isSavings || _isReturn);
    final day = shortDay(_shownDay, context.readStore.todayDay);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          if (hasSwitch)
            Expanded(
              flex: 5,
              child: ChoiceSwitch(
                height: 42,
                options: isSavings
                    ? const ['Put in', 'Take out']
                    : const ['Cost', 'Money back'],
                index: _isReturn ? 1 : 0,
                onSelect: (i) => setState(() => _isReturn = i == 1),
              ),
            ),
          Flexible(
            flex: 4,
            child: DarkPill(
              // The switch leaves no room for it.
              icon: hasSwitch ? null : Icons.calendar_today_rounded,
              label: _isIncome
                  ? _month.label
                  : Month.of(_shownDay) == _month
                  ? day
                  : '$day, for ${_month.short}',
              onTap: _isIncome ? _chooseMonth : _chooseDay,
            ),
          ),
          Flexible(
            flex: 4,
            child: DarkPill(
              icon: Icons.edit_note_rounded,
              label: _note.isEmpty ? 'Note' : _note,
              onTap: _editNote,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final divide = _divideOf(_choice);
    final item = _itemOf(divide, _choice);
    // A divide that was removed in the meantime counts as not chosen.
    final chosen = _choice != null && _choice!.divide == divide?.id;
    final isSavings = divide?.isSavings ?? false;
    final (hint, tooMuch) = _hint(divide, item);
    final padding = MediaQuery.paddingOf(context);
    final clearance = _isTab
        ? navBarClearance(context)
        : 12 + bottomInset(context);
    return Padding(
      padding: EdgeInsets.only(top: padding.top + 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Keys shrink on short phones so the amount always stays visible.
          final fixed = 12 + 4 * 6 + 8 + 56 + clearance;
          final keyHeight = ((constraints.maxHeight * 0.62 - fixed) / 4).clamp(
            38.0,
            60.0,
          );
          return Column(
            children: [
              _header(),
              Expanded(
                child: _AmountDisplay(
                  amount: _amount,
                  hint: hint,
                  warn: tooMuch,
                  // The header has no room for it while editing.
                  onCalculate: _isNew ? null : _calculate,
                ),
              ),
              AnimatedSize(
                duration: AppMotion.standard,
                curve: AppMotion.curve,
                child: _isIncome
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AnimatedSwitcher(
                          duration: AppMotion.quick,
                          child: _DivideChoice(
                            key: ValueKey((_month, chosen, divide?.id)),
                            month: _month,
                            divides: context.store.mostUsed(_month),
                            chosen: chosen ? _choice : null,
                            divide: divide,
                            onChoose: _choose,
                          ),
                        ),
                      ),
              ),
              _pills(isSavings),
              const SizedBox(height: 12),
              Container(
                padding: EdgeInsets.fromLTRB(12, 12, 12, clearance),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
                ),
                child: Column(
                  children: [
                    AmountKeypad(
                      entry: _amount,
                      keyHeight: keyHeight,
                      onChanged: (amount) => setState(() => _amount = amount),
                    ),
                    const SizedBox(height: 8),
                    SaveButton(
                      label: _isIncome || chosen || _amount.cents == 0
                          ? _saveLabel(isSavings)
                          : 'Choose a divide',
                      onSave: _amount.cents == 0
                          ? null
                          : _isIncome
                          ? _saveIncome
                          : chosen
                          ? () => _saveEntry(divide, item)
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// One line of divides to choose from. Afterwards it shows the chosen one
/// with its sub-items, and tapping it goes back to all divides.
class _DivideChoice extends StatelessWidget {
  const _DivideChoice({
    super.key,
    required this.month,
    required this.divides,
    required this.chosen,
    required this.divide,
    required this.onChoose,
  });

  final Month month;
  final List<DivideRecord> divides;

  /// Null until something is chosen.
  final _Choice? chosen;
  final DivideRecord? divide;
  final ValueChanged<_Choice?> onChoose;

  Widget _pill(DivideRecord? divide, {bool selected = false}) => DarkPill(
    icon: divide?.icon.data ?? Icons.receipt_long_outlined,
    iconColor: divide?.colour.color ?? AppColors.mutedOnLight,
    label: divide?.name ?? 'No divide',
    selected: selected,
    trailing: selected ? Icons.close_rounded : null,
    onTap: () => onChoose(selected ? null : (divide: divide?.id, item: null)),
  );

  @override
  Widget build(BuildContext context) {
    final chosen = this.chosen;
    final copyFrom = context.store.monthToCopy(month);
    final suggested = context.store.templates.firstOrNull;
    final template = (suggested?.isDefault ?? false) ? suggested : null;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth - 32),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: chosen != null
                ? [
                    _pill(divide, selected: true),
                    for (final item in divide?.items ?? const <SubItem>[])
                      DarkPill(
                        label: item.name,
                        selected: item.id == chosen.item,
                        // Tapping it again takes the choice back.
                        onTap: () => onChoose((
                          divide: chosen.divide,
                          item: item.id == chosen.item ? null : item.id,
                        )),
                      ),
                  ]
                : [
                    for (final divide in divides) _pill(divide),
                    if (divides.isEmpty && template != null)
                      DarkPill(
                        icon: Icons.bookmarks_outlined,
                        label: 'Use ${template.name}',
                        onTap: () =>
                            startWithTemplate(context, month, template),
                      ),
                    if (divides.isEmpty && copyFrom != null)
                      DarkPill(
                        icon: Icons.copy_all_rounded,
                        label: 'Copy divides from ${copyFrom.name}',
                        onTap: () =>
                            context.readStore.copyDivides(copyFrom, month),
                      )
                    else if (divides.isEmpty && template == null)
                      DarkPill(
                        icon: Icons.add_rounded,
                        label: 'Create a divide',
                        onTap: () => showDivideSheet(context, month),
                      ),
                    _pill(null),
                  ],
          ),
        ),
      ),
    );
  }
}

/// The typed amount in large figures, with a short line about the plan.
class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay({
    required this.amount,
    required this.hint,
    required this.warn,
    required this.onCalculate,
  });

  final AmountEntry amount;
  final String hint;
  final bool warn;

  /// Shows a calculator button beside the amount.
  final VoidCallback? onCalculate;

  @override
  Widget build(BuildContext context) {
    // As wide as the button, so the amount stays in the middle.
    final side = onCalculate == null ? 8.0 : 48.0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          SizedBox(width: side),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          amount.display(context.store.currency),
                          style: appText(
                            52,
                            weight: FontWeight.w600,
                            letterSpacing: -1,
                            color: amount.text.isEmpty
                                ? AppColors.mutedOnDark
                                : AppColors.white,
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          width: 2,
                          height: 46,
                          color: AppColors.accent,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: 20,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      hint,
                      style: appText(
                        14,
                        color: warn
                            ? AppColors.warningOnDark
                            : AppColors.mutedOnDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: side,
            child: switch (onCalculate) {
              final onTap? => CircleIconButton(
                icon: Icons.calculate_outlined,
                label: 'Calculator',
                onTap: onTap,
              ),
              null => null,
            },
          ),
        ],
      ),
    );
  }
}
