import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../data/divide_record.dart';
import '../theme/app_theme.dart';
import '../util/calculator.dart';
import '../util/month.dart';
import '../widgets/app_sheet.dart';
import '../widgets/buttons.dart';
import '../widgets/cards.dart';
import '../widgets/list_row.dart';
import '../widgets/pressable.dart';
import '../widgets/spent_bar.dart';
import '../widgets/warning_box.dart';

/// Shares [cents] equally between the sub-items the owner ticks, from every
/// divide of [month] or only from [divide]. Returns how many sub-items got a
/// share, or null when it was closed.
Future<int?> showSplitSheet(
  BuildContext context, {
  required Month month,
  required int cents,
  int? divide,
}) => showAppSheet<int>(
  context,
  title: 'Split equally',
  builder: (_) => _SplitForm(month: month, cents: cents, divide: divide),
);

class _SplitForm extends StatefulWidget {
  const _SplitForm({
    required this.month,
    required this.cents,
    required this.divide,
  });

  final Month month;
  final int cents;
  final int? divide;

  @override
  State<_SplitForm> createState() => _SplitFormState();
}

class _SplitFormState extends State<_SplitForm> {
  late final List<DivideRecord> _divides = [
    for (final divide in context.readStore.record(widget.month).divides)
      if (divide.items.isNotEmpty &&
          (widget.divide == null || divide.id == widget.divide))
        divide,
  ];

  /// Ids of the ticked sub-items. With one divide, all of them to begin with.
  late final _ticked = <int>{
    if (_divides.length == 1)
      for (final item in _divides.single.items) item.id,
  };

  /// The new amounts by sub-item. The last one in the list gets the leftover
  /// cents, whatever the order of ticking.
  Map<int, int> get _shares {
    if (_ticked.isEmpty) return const {};
    final ids = [
      for (final divide in _divides)
        for (final item in divide.items)
          if (_ticked.contains(item.id)) item.id,
    ];
    return Map.fromIterables(ids, splitEqually(widget.cents, ids.length));
  }

  void _toggle(int id) {
    HapticFeedback.selectionClick();
    setState(() => _ticked.remove(id) || _ticked.add(id));
  }

  void _toggleAll(DivideRecord divide, bool tick) {
    HapticFeedback.selectionClick();
    final ids = [for (final item in divide.items) item.id];
    setState(() => tick ? _ticked.addAll(ids) : _ticked.removeAll(ids));
  }

  Future<void> _save(Map<int, int> shares) async {
    await context.readStore.setSubItemAmounts(shares);
    if (mounted) Navigator.pop(context, shares.length);
  }

  List<Widget> _group(DivideRecord divide, Map<int, int> shares) {
    final all = divide.items.every((item) => _ticked.contains(item.id));
    final total = divide.items.fold(
      0,
      (sum, item) => sum + (shares[item.id] ?? item.cents ?? 0),
    );
    final touched = divide.items.any((item) => shares.containsKey(item.id));
    return [
      const SizedBox(height: 14),
      CardHeader(
        title: divide.name,
        trailing: OutlinePill(
          icon: all ? Icons.close_rounded : Icons.done_all_rounded,
          label: all ? 'Clear' : 'Select all',
          onTap: () => _toggleAll(divide, !all),
        ),
      ),
      for (final item in divide.items)
        Pressable(
          onTap: () => _toggle(item.id),
          selected: _ticked.contains(item.id),
          pressedScale: 0.98,
          child: ListRow(
            icon: _ticked.contains(item.id)
                ? Icons.check_rounded
                : divide.icon.data,
            iconColor: _ticked.contains(item.id) ? divide.colour.color : null,
            title: item.name,
            subtitle: switch (item.cents) {
              _ when !_ticked.contains(item.id) => 'Not changed',
              final cents? => 'Now ${context.money(cents)}',
              null => noAmountSet,
            },
            value: switch (shares[item.id] ?? item.cents) {
              final cents? => context.money(cents),
              null => noAmountSet,
            },
          ),
        ),
      // An Auto divide grows with its sub-items.
      if (touched &&
          !divide.isAuto &&
          divide.cents > 0 &&
          total > divide.cents) ...[
        const SizedBox(height: 10),
        WarningBox(
          'The sub-items would be ${context.money(total - divide.cents)} more '
          'than ${divide.name} has.',
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final shares = _shares;
    // Every sub-item needs at least one cent.
    final enough = widget.cents >= shares.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Choose the sub-items that share ${context.money(widget.cents)}. '
          'Their old amounts are replaced.',
          style: appText(14, color: AppColors.mutedOnLight, height: 1.4),
        ),
        for (final divide in _divides) ..._group(divide, shares),
        const SizedBox(height: 18),
        SaveButton(
          label: !enough
              ? 'Too little to split'
              : switch (shares.length) {
                  0 => 'Choose sub-items first',
                  1 => 'Give it to 1 sub-item',
                  final count => 'Split between $count sub-items',
                },
          onSave: shares.isEmpty || !enough ? null : () => _save(shares),
        ),
      ],
    );
  }
}
