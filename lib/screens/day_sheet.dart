import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../util/month.dart';
import '../widgets/app_sheet.dart';
import '../widgets/buttons.dart';
import '../widgets/month_stepper.dart';

/// Asks for the day of a cost. Choosing one closes the sheet. The month whose
/// money it was can be changed too, because a salary may arrive before or
/// after the month it is for.
Future<void> showDaySheet(
  BuildContext context, {
  required DateTime day,
  required Month month,
  required ValueChanged<DateTime> onDay,
  required ValueChanged<Month> onMonth,
}) => showAppSheet<void>(
  context,
  title: 'When was it?',
  builder: (_) =>
      _DayForm(day: day, month: month, onDay: onDay, onMonth: onMonth),
);

class _DayForm extends StatefulWidget {
  const _DayForm({
    required this.day,
    required this.month,
    required this.onDay,
    required this.onMonth,
  });

  final DateTime day;
  final Month month;
  final ValueChanged<DateTime> onDay;
  final ValueChanged<Month> onMonth;

  @override
  State<_DayForm> createState() => _DayFormState();
}

class _DayFormState extends State<_DayForm> {
  late Month _month = widget.month;

  void _choose(DateTime day) {
    widget.onDay(day);
    Navigator.pop(context);
  }

  void _setMonth(Month month) {
    setState(() => _month = month);
    widget.onMonth(month);
  }

  @override
  Widget build(BuildContext context) {
    final today = context.readStore.todayDay;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: PrimaryButton.quiet(
                label: 'Today',
                onTap: () => _choose(today),
              ),
            ),
            Expanded(
              child: PrimaryButton.quiet(
                label: 'Yesterday',
                onTap: () =>
                    _choose(DateTime(today.year, today.month, today.day - 1)),
              ),
            ),
          ],
        ),
        Theme(
          data: ThemeData(
            fontFamily: 'PlusJakartaSans',
            colorScheme: const ColorScheme.light(
              primary: AppColors.accent,
              onSurface: AppColors.ink,
              onSurfaceVariant: AppColors.mutedOnLight,
            ),
          ),
          child: CalendarDatePicker(
            initialDate: widget.day,
            currentDate: today,
            firstDate: DateTime(Month.first.year),
            // Money that was really spent cannot be in the future.
            lastDate: widget.day.isAfter(today) ? widget.day : today,
            onDateChanged: _choose,
          ),
        ),
        const Divider(color: AppColors.line, height: 1),
        const SizedBox(height: 14),
        Text(
          'Count it in the money of',
          textAlign: TextAlign.center,
          style: appText(13, color: AppColors.mutedOnLight),
        ),
        const SizedBox(height: 6),
        MonthStepper(month: _month, onLight: true, onChanged: _setMonth),
      ],
    );
  }
}
