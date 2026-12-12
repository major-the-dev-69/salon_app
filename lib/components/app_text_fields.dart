import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_rx/get_rx.dart';

/// Centralized themed [TextFormField] with minimal required arguments.
class AppTextFields extends StatelessWidget {
  const AppTextFields({
    super.key,
    this.controller,
    this.textController,
    this.hint,
    this.label,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.prefixText,
    this.prefixIcon,
    this.suffixIcon,
    this.inputFormatters,
    this.textInputAction,
    this.borderRadius = 8.0,
    this.fillColor,
    this.focusedBorderColor,
    this.contentPadding,
    this.onChanged,
    this.onTap,
    this.onSubmitted,
  });

  final AppTextFieldController? controller;
  final TextEditingController? textController;
  final String? hint;
  final String? label;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool readOnly;
  final int maxLines;
  final int? maxLength;
  final String? prefixText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final double borderRadius;
  final Color? fillColor;
  final Color? focusedBorderColor;
  final EdgeInsetsGeometry? contentPadding;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final effectiveRadius = borderRadius.clamp(0.0, 8.0);
    final effectiveFocusColor = focusedBorderColor ?? colorScheme.primary;

    OutlineInputBorder buildBorder(Color color, {double width = 1.0}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(effectiveRadius),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    int effectiveMaxLines = maxLines;
    if (obscureText) {
      effectiveMaxLines = 1;
    }

    return TextFormField(
      controller: textController ?? controller?.ctrl,
      focusNode: controller?.focusNode,
      validator: validator,
      keyboardType: keyboardType,
      obscureText: obscureText,
      readOnly: readOnly,
      maxLines: effectiveMaxLines,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onTap: onTap,
      onFieldSubmitted: onSubmitted,
      style: theme.textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
      ),
      decoration: InputDecoration(
        hintText: hint,
        errorText: controller?.error.value,
        labelText: label,
        prefixText: prefixText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        counterText: maxLength != null ? '' : null,
        filled: true,
        fillColor: fillColor ?? colorScheme.surface,
        contentPadding: contentPadding ??
            const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        border: buildBorder(colorScheme.outlineVariant),
        enabledBorder: buildBorder(colorScheme.outlineVariant),
        focusedBorder: buildBorder(effectiveFocusColor, width: 1.6),
        errorBorder: buildBorder(colorScheme.error),
        focusedErrorBorder: buildBorder(colorScheme.error, width: 1.6),
      ),
    );
  }
}

/// Centralized themed [DropdownButtonFormField] with minimal required arguments.
class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.hint,
    this.label,
    this.validator,
    this.prefixIcon,
  });

  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final T? value;
  final String? hint;
  final String? label;
  final FormFieldValidator<T>? validator;
  final Widget? prefixIcon;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      items: items,
      onChanged: onChanged,
      validator: validator,
      isExpanded: true,
      decoration: InputDecoration(
        hintText: hint,
        labelText: label,
        prefixIcon: prefixIcon,
      ),
    );
  }
}

class AppTextFieldController {
  final ctrl = TextEditingController();
  final focusNode = FocusNode();
  final error = Rxn<String>();

  // Text
  String get text => ctrl.text;
  set text(String value) => ctrl.text = value;

  bool get isEmpty => ctrl.text.trim().isEmpty;
  bool get isNotEmpty => ctrl.text.trim().isNotEmpty;

  // Selection
  void setSelection(int offset) {
    ctrl.selection = TextSelection.collapsed(
      offset: offset.clamp(0, ctrl.text.length),
    );
  }

  // Focus
  void requestFocus() => focusNode.requestFocus();
  void unfocus() => focusNode.unfocus();

  // Error
  void setError(String? message) => error.value = message;
  void clearError() => error.value = null;
  bool get hasError => error.value != null;

  // Text operations
  void clear() {
    ctrl.clear();
    clearError();
  }

  void setText(String value) {
    ctrl.text = value;
    clearError();
  }

  // Lifecycle
  void dispose() {
    ctrl.dispose();
    focusNode.dispose();
    error.close();
  }
}
