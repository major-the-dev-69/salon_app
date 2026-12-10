import 'package:flutter/material.dart';

import '../core/utils/app_dimens.dart';

/// Map preview / live-location card ready to be backed by Google Maps.
class AppMapView extends StatelessWidget {
  const AppMapView({
    super.key,
    this.lat,
    this.lng,
    this.label,
    this.height = 200,
    this.onTap,
  });

  final double? lat;
  final double? lng;
  final String? label;
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radius12),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: scheme.primaryContainer.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(AppDimens.radius12),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map_outlined, size: 40, color: scheme.primary),
            const SizedBox(height: 8),
            Text(
              label ?? 'Map View',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (lat != null && lng != null) ...[
              const SizedBox(height: 4),
              Text(
                '${lat!.toStringAsFixed(4)}, ${lng!.toStringAsFixed(4)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
