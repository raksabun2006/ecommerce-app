import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/currency_formatter.dart';

class PriceWidget extends StatelessWidget {
  final double price;
  final double? originalPrice;
  final double fontSize;
  final bool showKhr;

  const PriceWidget({
    super.key,
    required this.price,
    this.originalPrice,
    this.fontSize = 15.0,
    this.showKhr = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasDiscount = originalPrice != null && originalPrice! > price;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          CurrencyFormatter.formatUsd(price),
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        if (hasDiscount) ...[
          const SizedBox(width: 6),
          Text(
            CurrencyFormatter.formatUsd(originalPrice!),
            style: TextStyle(
              fontSize: fontSize * 0.8,
              fontWeight: FontWeight.w400,
              color: AppColors.textMuted,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ],
    );
  }
}
