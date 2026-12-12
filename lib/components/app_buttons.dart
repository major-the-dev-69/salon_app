import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.title,
    this.onTap,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
    this.borderRadius = 8.0,
  });

  final String title;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool isOutlined;
  final Widget? icon;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius.clamp(0.0, 8.0)),
    );

    VoidCallback? effectiveOnTap;
    if (isLoading == false) {
      effectiveOnTap = onTap;
    }

    Color spinnerColor = colorScheme.onPrimary;
    if (isOutlined) {
      spinnerColor = colorScheme.primary;
    }

    Widget child;
    if (isLoading) {
      child = SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2.2, color: spinnerColor),
      );
    } else {
      child = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[icon!, const SizedBox(width: 8)],
          Text(title),
        ],
      );
    }

    if (isOutlined) {
      return OutlinedButton(
        onPressed: effectiveOnTap,
        style: OutlinedButton.styleFrom(shape: shape),
        child: child,
      );
    }

    return ElevatedButton(
      onPressed: effectiveOnTap,
      style: ElevatedButton.styleFrom(shape: shape),
      child: child,
    );
  }
}
