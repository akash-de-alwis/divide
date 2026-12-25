import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_database.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../util/month.dart';
import '../widgets/app_sheet.dart';
import '../widgets/app_text_field.dart';
import '../widgets/buttons.dart';
import '../widgets/keypad.dart';
import '../widgets/month_stepper.dart';
import '../widgets/pressable.dart';

const noteLength = 60;
const nameLength = 30;

/// Adds or changes a salary, starting with [month].
Future<void> showSalarySheet(BuildContext context, Month month) async {
  final message = await showAppSheet<String>(
    context,
    title: 'Salary',
    builder: (context) => SalaryForm(
      month: month,
      saveLabel: 'Save salary',
      onSave: (month, cents) async {
        await context.readStore.saveSalary(month, cents);
        if (context.mounted) {
          Navigator.pop(context, 'Salary saved for ${month.label}.');
        }
      },
      onRemove: (month) async {
        await context.readStore.removeSalary(month);
        if (context.mounted) {
          Navigator.pop(context, 'Salary removed from ${month.label}.');
        }
      },
    ),
  );
  if (message != null && context.mounted) showNote(context, message);
}

/// Month, amount and keypad for one salary.
class SalaryForm extends StatefulWidget {
  const SalaryForm({
    super.key,
    required this.month,
    required this.saveLabel,
    required this.onSave,
    this.onRemove,
    this.keyHeight = 52,
  });

  final Month month;
  final String saveLabel;
  final Future<void> Function(Month month, int cents) onSave;

  /// Offered for a month that already has a salary.
  final Future<void> Function(Month month)? onRemove;
  final double keyHeight;

  @override
  State<SalaryForm> createState() => _SalaryFormState();
}

class _SalaryFormState extends State<SalaryForm> {
  late Month _month = widget.month;
  late AmountEntry _entry = _savedEntry();

  /// Typed amounts are kept when the owner corrects the month.
  bool _typed = false;

  AmountEntry _savedEntry() =>
      AmountEntry.fromCents(context.readStore.record(_month).salary ?? 0);

  void _setMonth(Month month) => setState(() {
    _month = month;
    if (!_typed) _entry = _savedEntry();
  });

  @override
  Widget build(BuildContext context) {
    final saved = context.store.record(_month).salary;
    final String hint;
    if (saved == null) {
      hint = 'Choose the month this salary belongs to';
    } else if (saved == _entry.cents) {
      hint = 'Already saved for ${_month.name}';
    } else {
      hint = 'Replaces ${context.money(saved)}';
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MonthStepper(month: _month, onLight: true, onChanged: _setMonth),
        const SizedBox(height: 6),
        _AmountPreview(entry: _entry),
        Text(
          hint,
          textAlign: TextAlign.center,
          style: appText(13, color: AppColors.mutedOnLight),
        ),
        const SizedBox(height: 12),
        AmountKeypad(
          entry: _entry,
          keyHeight: widget.keyHeight,
          onChanged: (entry) => setState(() {
            _entry = entry;
            _typed = true;
          }),
        ),
        const SizedBox(height: 8),
        SaveButton(
          label: widget.saveLabel,
          onSave: _entry.cents == 0
              ? null
              : () => widget.onSave(_month, _entry.cents),
        ),
        if (widget.onRemove case final remove? when saved != null) ...[
          const SizedBox(height: 8),
          RemoveButton(
            key: ValueKey(_month),
            label: 'Remove this salary',
            onRemove: () => remove(_month),
          ),
        ],
      ],
    );
  }
}

class _AmountPreview extends StatelessWidget {
  const _AmountPreview({required this.entry});

  final AmountEntry entry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          entry.display(context.store.currency),
          style: appText(
            42,
            weight: FontWeight.w600,
            color: entry.text.isEmpty ? AppColors.mutedOnLight : AppColors.ink,
            letterSpacing: -1,
          ),
        ),
      ),
    );
  }
}

/// Changes or removes extra income that was saved before.
Future<void> showIncomeSheet(BuildContext context, Income income) =>
    showAppSheet<void>(
      context,
      title: 'Extra income',
      builder: (_) => _IncomeForm(income: income),
    );

class _IncomeForm extends StatefulWidget {
  const _IncomeForm({required this.income});

  final Income income;

  @override
  State<_IncomeForm> createState() => _IncomeFormState();
}

class _IncomeFormState extends State<_IncomeForm> {
  late AmountEntry _entry = AmountEntry.fromCents(widget.income.cents);
  late final _note = TextEditingController(text: widget.income.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.readStore.updateIncome(
      widget.income.id,
      _entry.cents,
      _note.text,
    );
    if (mounted) Navigator.pop(context);
  }

  Future<void> _remove() async {
    await context.readStore.deleteIncome(widget.income.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AmountPreview(entry: _entry),
        const SizedBox(height: 10),
        AppTextField(
          controller: _note,
          hint: 'Note, if you like',
          maxLength: noteLength,
        ),
        const SizedBox(height: 12),
        AmountKeypad(
          entry: _entry,
          keyHeight: 52,
          onChanged: (entry) {
            FocusScope.of(context).unfocus();
            setState(() => _entry = entry);
          },
        ),
        const SizedBox(height: 8),
        SaveButton(
          label: 'Save changes',
          onSave: _entry.cents == 0 ? null : _save,
        ),
        const SizedBox(height: 8),
        RemoveButton(label: 'Remove this income', onRemove: _remove),
      ],
    );
  }
}

/// Asks for a note. Returns null when closed without choosing.
Future<String?> showNoteSheet(BuildContext context, String note) =>
    showAppSheet<String>(
      context,
      title: 'Note',
      builder: (context) => _TextForm(
        initial: note,
        hint: 'For example Bonus',
        maxLength: noteLength,
        buttonLabel: 'Use this note',
        allowEmpty: true,
        onSave: (text) async => Navigator.pop(context, text),
      ),
    );

Future<void> showNameSheet(BuildContext context) => showAppSheet<void>(
  context,
  title: 'Your name',
  builder: (context) => _TextForm(
    initial: context.readStore.name ?? '',
    hint: 'Your name',
    maxLength: nameLength,
    capitalization: TextCapitalization.words,
    buttonLabel: 'Save name',
    onSave: (text) async {
      await context.readStore.saveName(text);
      if (context.mounted) Navigator.pop(context);
    },
  ),
);

class _TextForm extends StatefulWidget {
  const _TextForm({
    required this.initial,
    required this.hint,
    required this.maxLength,
    required this.buttonLabel,
    required this.onSave,
    this.allowEmpty = false,
    this.capitalization = TextCapitalization.sentences,
  });

  final String initial;
  final String hint;
  final int maxLength;
  final String buttonLabel;
  final Future<void> Function(String text) onSave;
  final bool allowEmpty;
  final TextCapitalization capitalization;

  @override
  State<_TextForm> createState() => _TextFormState();
}

class _TextFormState extends State<_TextForm> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: _text,
          hint: widget.hint,
          maxLength: widget.maxLength,
          capitalization: widget.capitalization,
          autofocus: true,
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder(
          valueListenable: _text,
          builder: (context, value, _) => SaveButton(
            label: widget.buttonLabel,
            onSave: value.text.trim().isEmpty && !widget.allowEmpty
                ? null
                : () => widget.onSave(_text.text.trim()),
          ),
        ),
      ],
    );
  }
}

Future<void> showCurrencySheet(BuildContext context) => showAppSheet<void>(
  context,
  title: 'Currency symbol',
  builder: (_) => const _CurrencyForm(),
);

class _CurrencyForm extends StatefulWidget {
  const _CurrencyForm();

  @override
  State<_CurrencyForm> createState() => _CurrencyFormState();
}

class _CurrencyFormState extends State<_CurrencyForm> {
  static const _common = ['Rs', 'රු', '₹', r'$', '€', '£'];

  late final _symbol = TextEditingController(text: context.readStore.currency);

  @override
  void dispose() {
    _symbol.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.readStore.saveCurrency(_symbol.text);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _symbol,
      builder: (context, value, _) {
        final symbol = value.text.trim();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 6,
              children: [
                for (final option in _common)
                  Expanded(
                    child: Pressable(
                      selected: option == symbol,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _symbol.text = option;
                      },
                      child: AnimatedContainer(
                        duration: AppMotion.quick,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: option == symbol
                              ? AppColors.accent
                              : AppColors.tile,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            option,
                            style: appText(
                              17,
                              weight: FontWeight.w600,
                              color: option == symbol
                                  ? AppColors.white
                                  : AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _symbol,
              hint: 'Or type another symbol',
              maxLength: 5,
            ),
            const SizedBox(height: 14),
            Text(
              symbol.isEmpty
                  ? 'Amounts need a symbol'
                  : 'Looks like ${formatMoney(12345600, symbol)}',
              textAlign: TextAlign.center,
              style: appText(14, color: AppColors.mutedOnLight),
            ),
            const SizedBox(height: 14),
            SaveButton(
              label: 'Save symbol',
              onSave: symbol.isEmpty ? null : _save,
            ),
          ],
        );
      },
    );
  }
}
