import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/log_line.dart';
import '../theme/app_theme.dart';
import '../util/month.dart';
import '../widgets/app_sheet.dart';
import '../widgets/app_text_field.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/choice_switch.dart';
import '../widgets/dark_pill.dart';
import '../widgets/empty_card.dart';
import '../widgets/list_row.dart';
import '../widgets/screen_header.dart';
import 'log_row.dart';
import 'month_sheet.dart';

/// Opens the full list, showing [month] and [divide] first.
Future<void> openEntries(BuildContext context, Month month, {String? divide}) =>
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => EntriesScreen(month: month, divide: divide),
      ),
    );

/// Every cost, saving and income, with search and filters.
class EntriesScreen extends StatefulWidget {
  const EntriesScreen({super.key, required this.month, this.divide});

  final Month month;

  /// Name of a divide.
  final String? divide;

  @override
  State<EntriesScreen> createState() => _EntriesScreenState();
}

/// A divide by its name, because each month has divides of its own. Without a
/// name it means the entries that belong to no divide.
typedef _DivideFilter = ({String? name});

class _EntriesScreenState extends State<EntriesScreen> {
  final _search = TextEditingController();
  LogKind _kind = LogKind.all;

  /// Null shows every month.
  late Month? _month = widget.month;

  /// Null shows every divide.
  late _DivideFilter? _divide = switch (widget.divide) {
    final name? => (name: name),
    null => null,
  };

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(LogLine line) {
    if (!_kind.includes(line)) return false;
    if (_divide case final filter?) {
      if (line is! EntryLine || line.divide?.name != filter.name) return false;
    }
    return matchesSearch(line, _search.text);
  }

  void _setKind(LogKind kind) => setState(() {
    _kind = kind;
    // Income never belongs to a divide.
    if (kind == LogKind.income) _divide = null;
  });

  Future<void> _chooseMonth() async {
    final month = await showMonthSheet(
      context,
      _month ?? context.readStore.selected,
    );
    if (month != null && mounted) setState(() => _month = month);
  }

  Future<void> _chooseDivide() async {
    FocusScope.of(context).unfocus();
    final filter = await showAppSheet<_DivideFilter>(
      context,
      title: 'Choose a divide',
      builder: (_) => _DivideList(month: _month),
    );
    if (filter == null || !mounted) return;
    setState(() {
      _divide = filter;
      _kind = LogKind.all;
    });
  }

  void _showEverything() => setState(() {
    _search.clear();
    _kind = LogKind.all;
    _month = null;
    _divide = null;
  });

  @override
  Widget build(BuildContext context) {
    final records = context.store.records.toList()
      ..sort((a, b) => b.month.compareTo(a.month));
    final rows = <Widget>[];
    var elsewhere = 0;
    for (final record in records) {
      final lines = record.lines.where(_matches).toList();
      if (_month != null && record.month != _month) {
        elsewhere += lines.length;
        continue;
      }
      if (lines.isEmpty) continue;
      rows.add(_MonthTop(month: record.month, lines: lines, kind: _kind));
      for (final (i, line) in lines.indexed) {
        rows.add(_Line(line: line, isLast: i == lines.length - 1));
      }
    }
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.paddingOf(context).top + 4,
              16,
              0,
            ),
            child: Column(
              children: [
                ScreenHeader(
                  title: 'Entries',
                  leading: CircleIconButton(
                    icon: Icons.arrow_back_rounded,
                    label: 'Back',
                    onTap: () => Navigator.pop(context),
                  ),
                ),
                AppTextField(
                  controller: _search,
                  hint: 'Search name, note or amount',
                  maxLength: 40,
                  capitalization: TextCapitalization.none,
                  icon: Icons.search_rounded,
                  trailing: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: _search.clear,
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.mutedOnLight,
                          ),
                        ),
                ),
                const SizedBox(height: 8),
                ChoiceSwitch(
                  height: 46,
                  options: [for (final kind in LogKind.values) kind.label],
                  index: _kind.index,
                  onSelect: (i) => _setKind(LogKind.values[i]),
                ),
                const SizedBox(height: 8),
                Row(
                  spacing: 8,
                  children: [
                    Flexible(
                      child: DarkPill(
                        icon: Icons.calendar_today_rounded,
                        label: switch (_month) {
                          final month? => '${month.short} ${month.year}',
                          null => 'All months',
                        },
                        selected: _month != null,
                        trailing: _month == null ? null : Icons.close_rounded,
                        onTap: _month == null
                            ? _chooseMonth
                            : () => setState(() => _month = null),
                      ),
                    ),
                    Flexible(
                      child: DarkPill(
                        icon: Icons.donut_large_rounded,
                        label: switch (_divide) {
                          null => 'All divides',
                          (:final name) => name ?? 'No divide',
                        },
                        selected: _divide != null,
                        trailing: _divide == null ? null : Icons.close_rounded,
                        onTap: _divide == null
                            ? _chooseDivide
                            : () => setState(() => _divide = null),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                MediaQuery.paddingOf(context).bottom + 24,
              ),
              itemCount: rows.length + 1,
              itemBuilder: (context, i) {
                if (i < rows.length) return rows[i];
                if (elsewhere > 0) {
                  return _More(
                    count: elsewhere,
                    onTap: () => setState(() => _month = null),
                  );
                }
                return rows.isEmpty
                    ? EmptyCard(
                        icon: Icons.search_off_rounded,
                        title: 'Nothing found',
                        text: 'No entry matches this search and these filters.',
                        action: PrimaryButton.quiet(
                          label: 'Show everything',
                          onTap: _showEverything,
                        ),
                      )
                    : const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Top of a month's white card. The rows below it complete the card, so long
/// lists are only built where they are visible.
class _MonthTop extends StatelessWidget {
  const _MonthTop({
    required this.month,
    required this.lines,
    required this.kind,
  });

  final Month month;
  final List<LogLine> lines;
  final LogKind kind;

  @override
  Widget build(BuildContext context) {
    final sum = lines.fold(0, (sum, line) => sum + line.change);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 4),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
      ),
      child: CardHeader(
        title: month.label,
        // A sum of costs and income together would say nothing useful.
        trailing: kind == LogKind.all
            ? null
            : Text(
                context.money(sum, showPlus: true),
                style: appText(
                  13,
                  weight: FontWeight.w600,
                  color: AppColors.mutedOnLight,
                ),
              ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.line, required this.isLast});

  final LogLine line;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 10 : 0),
      padding: EdgeInsets.fromLTRB(18, 0, 18, isLast ? 8 : 0),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: isLast
            ? const BorderRadius.vertical(
                bottom: Radius.circular(AppRadius.card),
              )
            : null,
      ),
      child: LogRow(line: line, showDivider: !isLast),
    );
  }
}

/// Says that other months have matches too.
class _More extends StatelessWidget {
  const _More({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: DarkPill(
          icon: Icons.history_rounded,
          label: count == 1
              ? 'Show 1 more in another month'
              : 'Show $count more in other months',
          onTap: onTap,
        ),
      ),
    );
  }
}

/// Every divide name of [month], or of all months.
class _DivideList extends StatelessWidget {
  const _DivideList({required this.month});

  final Month? month;

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final records = month == null
        ? (store.records.toList()..sort((a, b) => b.month.compareTo(a.month)))
        : [store.record(month!)];
    // The newest month decides how a divide looks.
    final divides = {
      for (final record in records.reversed)
        for (final divide in record.divides) divide.name: divide,
    };
    return Column(
      children: [
        for (final divide in divides.values)
          ListRow(
            icon: divide.icon.data,
            iconColor: divide.colour.color,
            title: divide.name,
            onTap: () => Navigator.pop(context, (name: divide.name)),
          ),
        ListRow(
          icon: Icons.receipt_long_outlined,
          title: 'No divide',
          showDivider: false,
          onTap: () => Navigator.pop<_DivideFilter>(context, (name: null)),
        ),
      ],
    );
  }
}
