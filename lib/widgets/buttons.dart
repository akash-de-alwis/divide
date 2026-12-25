import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'pressable.dart';

/// Orange pill with a round icon on the left, as used on Home.
class ActionPill extends StatelessWidget {
  const ActionPill({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.all(6),
        decoration: const ShapeDecoration(
          color: AppColors.accent,
          shape: StadiumBorder(),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white.withValues(alpha: 0.22),
              ),
              child: Icon(icon, size: 21, color: AppColors.white),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 4, right: 12),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: appText(
                      16,
                      weight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-width orange button for the main action of a sheet.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onTap})
    : _color = AppColors.accent,
      _textColor = AppColors.white;

  /// Light grey version for the less important choice.
  const PrimaryButton.quiet({
    super.key,
    required this.label,
    required this.onTap,
  }) : _color = AppColors.tile,
       _textColor = AppColors.ink;

  final String label;

  /// Null shows the button as unavailable.
  final VoidCallback? onTap;
  final Color _color;
  final Color _textColor;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: AnimatedContainer(
        duration: AppMotion.quick,
        height: 56,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: onTap == null ? AppColors.iconCircle : _color,
          shape: const StadiumBorder(),
        ),
        child: Text(
          label,
          style: appText(
            16,
            weight: FontWeight.w600,
            color: onTap == null ? AppColors.mutedOnLight : _textColor,
          ),
        ),
      ),
    );
  }
}

/// Main button that saves something. It ignores taps while saving, so nothing
/// is saved twice, and says so when saving did not work.
class SaveButton extends StatefulWidget {
  const SaveButton({super.key, required this.label, required this.onSave})
    : _quiet = false;

  /// Light grey version for the less important choice.
  const SaveButton.quiet({super.key, required this.label, required this.onSave})
    : _quiet = true;

  final String label;
  final bool _quiet;

  /// Null shows the button as unavailable.
  final Future<void> Function()? onSave;

  @override
  State<SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<SaveButton> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _save() async {
    if (_busy) return;
    _busy = true;
    var failed = false;
    try {
      await widget.onSave!();
    } on Object catch (error, stack) {
      failed = true;
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'divide'),
      );
    }
    _busy = false;
    if (mounted) setState(() => _failed = failed);
  }

  @override
  Widget build(BuildContext context) {
    final label = _failed ? 'Not saved. Tap to try again' : widget.label;
    final onTap = widget.onSave == null ? null : _save;
    return widget._quiet
        ? PrimaryButton.quiet(label: label, onTap: onTap)
        : PrimaryButton(label: label, onTap: onTap);
  }
}

/// Quiet button that asks for a second tap before it removes something.
class RemoveButton extends StatefulWidget {
  const RemoveButton({super.key, required this.label, required this.onRemove});

  final String label;
  final Future<void> Function() onRemove;

  @override
  State<RemoveButton> createState() => _RemoveButtonState();
}

class _RemoveButtonState extends State<RemoveButton> {
  bool _asked = false;

  @override
  Widget build(BuildContext context) => _asked
      ? SaveButton(label: 'Tap again to remove', onSave: widget.onRemove)
      : PrimaryButton.quiet(
          label: widget.label,
          onTap: () => setState(() => _asked = true),
        );
}

/// Thin outlined pill for secondary actions on white cards.
class OutlinePill extends StatelessWidget {
  const OutlinePill({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: ShapeDecoration(
          shape: StadiumBorder(
            side: BorderSide(color: AppColors.ink.withValues(alpha: 0.25)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.ink),
            const SizedBox(width: 6),
            Text(
              label,
              style: appText(13, weight: FontWeight.w600, color: AppColors.ink),
            ),
          ],
        ),
      ),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 48,
    this.onLight = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double size;

  /// Whether the button sits on a white card or sheet.
  final bool onLight;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      label: label,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: onLight ? AppColors.tile : AppColors.cardRaised,
        ),
        child: Icon(
          icon,
          size: 22,
          color: onLight ? AppColors.ink : AppColors.white,
        ),
      ),
    );
  }
}
