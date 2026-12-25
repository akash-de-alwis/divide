import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../theme/app_theme.dart';
import '../util/money.dart';
import '../widgets/app_sheet.dart';
import '../widgets/buttons.dart';
import '../widgets/keypad.dart';
import '../widgets/list_row.dart';

Future<void> showSalarySheet(BuildContext context) async {
  final done = await showAppSheet<bool>(
    context,
    title: 'Salary for $sampleMonth',
    builder: (_) => const _SalaryForm(),
  );
  if (done == true && context.mounted) showPreviewNote(context);
}

class _SalaryForm extends StatefulWidget {
  const _SalaryForm();

  @override
  State<_SalaryForm> createState() => _SalaryFormState();
}

class _SalaryFormState extends State<_SalaryForm> {
  AmountEntry _entry = AmountEntry.fromCents(sampleSalary);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 64,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _entry.display,
              style: appText(
                42,
                weight: FontWeight.w600,
                color: AppColors.ink,
                letterSpacing: -1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        AmountKeypad(
          entry: _entry,
          onChanged: (entry) => setState(() => _entry = entry),
        ),
        const SizedBox(height: 8),
        PrimaryButton(
          label: 'Save salary',
          onTap: _entry.cents == 0 ? null : () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}

Future<void> showMonthSheet(BuildContext context) async {
  final month = await showAppSheet<PeriodTotals>(
    context,
    title: 'Choose a month',
    builder: (context) => Column(
      children: [
        for (final month in sampleMonths.reversed)
          ListRow(
            icon: Icons.calendar_today_rounded,
            title: month.long,
            subtitle: 'Spent ${formatMoney(month.spent)}',
            value: formatMoney(month.salary),
            showDivider: month != sampleMonths.first,
            onTap: () => Navigator.pop(context, month),
          ),
      ],
    ),
  );
  if (month != null && context.mounted) showPreviewNote(context);
}

typedef DivideChoice = ({Divide divide, SubItem item});

Future<DivideChoice?> showDividePicker(BuildContext context) {
  return showAppSheet<DivideChoice>(
    context,
    title: 'Spend from',
    builder: (context) => Column(
      children: [
        for (final divide in sampleDivides)
          for (final item in divide.items)
            ListRow(
              icon: divide.icon,
              title: item.name,
              subtitle: divide.name,
              value: formatMoney(item.planned - item.spent),
              showDivider: item != sampleDivides.last.items.last,
              onTap: () => Navigator.pop(context, (divide: divide, item: item)),
            ),
      ],
    ),
  );
}

Future<void> showNewDivideSheet(BuildContext context) async {
  final done = await showAppSheet<bool>(
    context,
    title: 'New divide',
    builder: (_) => const _NewDivideForm(),
  );
  if (done == true && context.mounted) showPreviewNote(context);
}

class _NewDivideForm extends StatefulWidget {
  const _NewDivideForm();

  @override
  State<_NewDivideForm> createState() => _NewDivideFormState();
}

class _NewDivideFormState extends State<_NewDivideForm> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          cursorColor: AppColors.accent,
          style: appText(16, weight: FontWeight.w600, color: AppColors.ink),
          decoration: InputDecoration(
            hintText: 'Name, for example Transport',
            hintStyle: appText(16, color: AppColors.mutedOnLight),
            filled: true,
            fillColor: AppColors.tile,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 18,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.tile),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder(
          valueListenable: _name,
          builder: (context, value, _) => PrimaryButton(
            label: 'Create divide',
            onTap: value.text.trim().isEmpty
                ? null
                : () => Navigator.pop(context, true),
          ),
        ),
      ],
    );
  }
}
