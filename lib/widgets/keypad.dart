import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../util/money.dart';
import 'pressable.dart';

class KeypadKey extends StatelessWidget {
  const KeypadKey({
    super.key,
    required this.onTap,
    this.onLongPress,
    this.text,
    this.icon,
    this.label,
    this.height = 56,
    this.color = AppColors.tile,
    this.textColor = AppColors.ink,
  }) : assert(text != null || icon != null);

  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String? text;
  final IconData? icon;
  final String? label;
  final double height;
  final Color color;
  final Color textColor;

  static final _corners = BorderRadius.circular(26);

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      label: label,
      pressedScale: 0.92,
      pressedTint: _corners,
      child: Container(
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: color, borderRadius: _corners),
        child: icon != null
            ? Icon(icon, size: 22, color: textColor)
            : ExcludeSemantics(
                // The label is spoken instead, not as well.
                excluding: label != null,
                child: Text(
                  text!,
                  textScaler: TextScaler.noScaling,
                  style: appText(23, weight: FontWeight.w500, color: textColor),
                ),
              ),
      ),
    );
  }
}

/// The 12-key number pad used wherever an amount is entered.
class AmountKeypad extends StatefulWidget {
  const AmountKeypad({
    super.key,
    required this.entry,
    required this.onChanged,
    this.keyHeight = 56,
  });

  final AmountEntry entry;
  final ValueChanged<AmountEntry> onChanged;
  final double keyHeight;

  @override
  State<AmountKeypad> createState() => _AmountKeypadState();
}

class _AmountKeypadState extends State<AmountKeypad> {
  /// The keys look the same after every press, so they are not built again.
  late Widget _keys = _build();

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['.', '0', '<'],
  ];

  void _press(String key) {
    HapticFeedback.lightImpact();
    final entry = widget.entry;
    widget.onChanged(key == '<' ? entry.backspace() : entry.press(key));
  }

  /// Holding the delete key empties the amount.
  void _clear() {
    HapticFeedback.mediumImpact();
    widget.onChanged(const AmountEntry());
  }

  @override
  void didUpdateWidget(AmountKeypad old) {
    super.didUpdateWidget(old);
    if (old.keyHeight != widget.keyHeight) _keys = _build();
  }

  @override
  Widget build(BuildContext context) => _keys;

  Widget _build() {
    final keyHeight = widget.keyHeight;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in _rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              spacing: 6,
              children: [
                for (final key in row)
                  Expanded(
                    child: key == '<'
                        ? KeypadKey(
                            icon: Icons.arrow_back_ios_new_rounded,
                            label: 'Delete last digit',
                            height: keyHeight,
                            onTap: () => _press(key),
                            onLongPress: _clear,
                          )
                        : KeypadKey(
                            text: key,
                            label: key == '.' ? 'Decimal point' : null,
                            height: keyHeight,
                            onTap: () => _press(key),
                          ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
