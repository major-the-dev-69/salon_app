import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../core/utils/app_assets.dart';

/// Centralized network/asset image widget with shimmer placeholder and fallback.
class AppImageView extends StatelessWidget {
  const AppImageView({
    super.key,
    required this.source,
    this.width,
    this.height,
    this.radius = 8.0,
    this.fit = BoxFit.cover,
  });

  final dynamic source;
  final double? width;
  final double? height;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final url = source?.toString() ?? '';

    Widget fallback() {
      return Container(
        width: width,
        height: height,
        color: scheme.primary.withValues(alpha: 0.14),
        alignment: Alignment.center,
        child: Image.asset(
          AppAssets.appLogo,
          width: width,
          height: height,
          fit: fit,
        ),
      );
    }

    Widget child;
    if (url.isEmpty) {
      child = fallback();
    } else if (url.startsWith('http')) {
      child = CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, _) => Shimmer.fromColors(
          baseColor: scheme.primary.withValues(alpha: 0.14),
          highlightColor: scheme.secondary.withValues(alpha: 0.18),
          child: Container(
            width: width,
            height: height,
            color: scheme.surface,
          ),
        ),
        errorWidget: (_, _, _) => fallback(),
      );
    } else {
      child = Image.asset(
        url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => fallback(),
      );
    }

    if (radius > 0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: child,
      );
    }
    return child;
  }
}
