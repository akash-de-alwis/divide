import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Rounded grey text field for white sheets.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.maxLength,
    this.capitalization = TextCapitalization.sentences,
    this.autofocus = false,
    this.onSubmitted,
    this.icon,
    this.trailing,
  });

  final TextEditingController controller;
  final String hint;
  final int maxLength;
  final TextCapitalization capitalization;
  final bool autofocus;
  final VoidCallback? onSubmitted;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      textCapitalization: capitalization,
      textInputAction: TextInputAction.done,
      inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
      onSubmitted: (_) => onSubmitted?.call(),
      cursorColor: AppColors.accent,
      style: appText(16, weight: FontWeight.w600, color: AppColors.ink),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: appText(16, color: AppColors.mutedOnLight),
        prefixIcon: icon == null
            ? null
            : Icon(icon, size: 22, color: AppColors.mutedOnLight),
        suffixIcon: trailing,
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
    );
  }
}
