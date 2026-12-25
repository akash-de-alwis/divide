import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/log_line.dart';
import '../util/month.dart';
import '../widgets/animated_items.dart';
import '../widgets/list_row.dart';
import 'add_screen.dart';
import 'sheets.dart';

/// Tells the lines of a list apart.
Object logKey(LogLine line) => switch (line) {
  EntryLine(:final entry) => ('entry', entry.id),
  IncomeLine(:final income) => ('income', income.id),
  SalaryLine(:final month) => ('salary', month.id),
};

/// A few lines inside a card. New and removed ones open and close smoothly.
class LogRows extends StatelessWidget {
  const LogRows({super.key, required this.lines});

  final List<LogLine> lines;

  @override
  Widget build(BuildContext context) => AnimatedItems(
    items: lines,
    keyOf: logKey,
    itemBuilder: (_, line, i) =>
        LogRow(line: line, showDivider: i < lines.length - 1),
  );
}

/// One cost, saving or income. Tapping it opens it for editing.
class LogRow extends StatelessWidget {
  const LogRow({super.key, required this.line, this.showDivider = true});

  final LogLine line;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final line = this.line;
    final (icon, color) = switch (line) {
      EntryLine(:final divide?) => (divide.icon.data, divide.colour.color),
      EntryLine() => (Icons.receipt_long_outlined, null),
      IncomeLine() => (Icons.add_card_rounded, null),
      SalaryLine() => (Icons.payments_outlined, null),
    };
    final kind = switch (line) {
      EntryLine(isSavings: true, :final entry) =>
        entry.isReturn ? 'Taken out' : 'Put in',
      EntryLine(:final entry) when entry.isReturn => 'Money back',
      _ => '',
    };
    return ListRow(
      icon: icon,
      iconColor: color,
      title: line.title,
      subtitle: [
        if (kind.isNotEmpty) kind,
        formatDay(line.day, short: true),
        if (line.note.isNotEmpty) line.note,
      ].join(' • '),
      value: context.money(line.change, showPlus: true),
      showDivider: showDivider,
      onTap: () => switch (line) {
        EntryLine(:final entry) => openEntry(context, entry),
        IncomeLine(:final income) => showIncomeSheet(context, income),
        SalaryLine(:final month) => showSalarySheet(context, month),
      },
    );
  }
}
