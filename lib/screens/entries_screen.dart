import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/log_line.dart';
import '../theme/app_theme.dart';
import '../util/month.dart';
import '../widgets/animated_items.dart';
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

/// One row of the list: the top of a month's card, a line of it, or the end.
sealed class _Row {
  const _Row();
}

class _TopRow extends _Row {
  const _TopRow(this.month, this.lines);

  final Month month;
  final List<LogLine> lines;
}

class _LineRow extends _Row {
  const _LineRow(this.line, {required this.isLast});

  final LogLine line;
  final bool isLast;
}

class _EndRow extends _Row {
  const _EndRow();
}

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

  Widget _end(int elsewhere, {required bool isEmpty}) {
    if (elsewhere > 0) {
      return _More(
        count: elsewhere,
        onTap: () => setState(() => _month = null),
      );
    }
    if (!isEmpty) return const SizedBox.shrink();
    return EmptyCard(
      icon: Icons.search_off_rounded,
      title: 'Nothing found',
      text: 'No entry matches this search and these filters.',
      action: PrimaryButton.quiet(
        label: 'Show everything',
        onTap: _showEverything,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final records = context.store.records.toList()
      ..sort((a, b) => b.month.compareTo(a.month));
    final rows = <_Row>[];
    var elsewhere = 0;
    for (final record in records) {
      final lines = record.lines.where(_matches).toList();
      if (_month != null && record.month != _month) {
        elsewhere += lines.length;
        continue;
      }
      if (lines.isEmpty) continue;
      rows.add(_TopRow(record.month, lines));
      for (final (i, line) in lines.indexed) {
        rows.add(_LineRow(line, isLast: i == lines.length - 1));
      }
    }
    final isEmpty = rows.isEmpty;
    rows.add(const _EndRow());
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
            child: AnimatedItems<_Row>(
              items: rows,
              startsEmpty: true,
              keyOf: (row) => switch (row) {
                _TopRow(:final month) => ('top', month.id),
                _LineRow(:final line) => logKey(line),
                _EndRow() => 'end',
              },
              layout: (context, shown, builder) => ListView.builder(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  16,
                  0,
                  16,
                  bottomInset(context) + 24,
                ),
                itemCount: shown.length,
                itemBuilder: builder,
              ),
              // Only the text comes in; the white card is there from the start.
              frame: (row, _, child) => switch (row) {
                _TopRow() => _CardPart(isTop: true, child: child),
                _LineRow(:final isLast) => _CardPart(
                  isLast: isLast,
                  child: child,
                ),
                _EndRow() => child,
              },
              itemBuilder: (context, row, _) => switch (row) {
                _TopRow(:final month, :final lines) => _MonthTop(
                  month: month,
                  lines: lines,
                  kind: _kind,
                ),
                _LineRow(:final line, :final isLast) => LogRow(
                  line: line,
                  showDivider: !isLast,
                ),
                _EndRow() => _end(elsewhere, isEmpty: isEmpty),
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A piece of a month's white card. The rows complete it together, so long
/// lists are only built where they are visible.
class _CardPart extends StatelessWidget {
  const _CardPart({
    this.isTop = false,
    this.isLast = false,
    required this.child,
  });

  final bool isTop;
  final bool isLast;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const corner = Radius.circular(AppRadius.card);
    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 10 : 0),
      padding: EdgeInsets.fromLTRB(
        18,
        isTop ? 18 : 0,
        18,
        isTop
            ? 4
            : isLast
            ? 8
            : 0,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(
          top: isTop ? corner : Radius.zero,
          bottom: isLast ? corner : Radius.zero,
        ),
      ),
      child: child,
    );
  }
}

/// Name of a month above its lines.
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
    return CardHeader(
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
