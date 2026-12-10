import 'package:flutter/material.dart';

import '../core/style/color/app_color.dart';

class AppRatingBar extends StatelessWidget {
  const AppRatingBar({
    super.key,
    required this.rating,
    this.onRatingChanged,
    this.starSize = 28,
    this.maxStars = 5,
  });

  final double rating;
  final ValueChanged<int>? onRatingChanged;
  final double starSize;
  final int maxStars;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxStars, (index) {
        final starIndex = index + 1;
        final filled = rating >= starIndex;
        final half = !filled && rating >= starIndex - 0.5;
        return GestureDetector(
          onTap: onRatingChanged != null
              ? () => onRatingChanged!(starIndex)
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              filled
                  ? Icons.star_rounded
                  : half
                      ? Icons.star_half_rounded
                      : Icons.star_outline_rounded,
              size: starSize,
              color: filled || half
                  ? AppColor.secondary
                  : Theme.of(context).colorScheme.outline,
            ),
          ),
        );
      }),
    );
  }
}
