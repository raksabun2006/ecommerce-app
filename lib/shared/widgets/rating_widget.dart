import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class RatingWidget extends StatelessWidget {
  final double rating;
  final int reviewCount;
  final double iconSize;

  const RatingWidget({
    super.key,
    required this.rating,
    this.reviewCount = 0,
    this.iconSize = 14.0,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.star_rounded,
          color: AppColors.gold,
          size: iconSize,
        ),
        const SizedBox(width: 3),
        Text(
          rating > 0 ? rating.toStringAsFixed(1) : '4.5',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        if (reviewCount > 0) ...[
          const SizedBox(width: 3),
          Text(
            '($reviewCount)',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
