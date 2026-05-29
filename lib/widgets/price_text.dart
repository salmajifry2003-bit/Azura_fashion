import 'package:flutter/material.dart';
import '../core/utils/currency_formatter.dart';
import '../core/constants/app_colors.dart';

class PriceText extends StatelessWidget {
  final double price;
  final double fontSize;
  final Color? color;
  final FontWeight fontWeight;

  const PriceText({
    super.key,
    required this.price,
    this.fontSize = 16,
    this.color,
    this.fontWeight = FontWeight.bold,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      CurrencyFormatter.format(price),
      style: TextStyle(
        fontSize: fontSize,
        color: color ?? AppColors.primary,
        fontWeight: fontWeight,
      ),
    );
  }
}
