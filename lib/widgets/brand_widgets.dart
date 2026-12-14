import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Header merek yang seragam dengan navbar web PandeglangTrip.
class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.explore, color: AppColors.accent, size: 22),
        const SizedBox(width: 8),
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: AppColors.accent,
            ),
            children: [
              TextSpan(text: 'PandeglangTrip'),
              TextSpan(
                text: '.',
                style: TextStyle(color: AppColors.warning),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Label huruf kapital kecil (.eyebrow) sesuai web PandeglangTrip.
class EyebrowLabel extends StatelessWidget {
  final String text;
  final Color color;

  const EyebrowLabel(
    this.text, {
    super.key,
    this.color = AppColors.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.5,
        color: color,
      ),
    );
  }
}

/// Lencana mengambang pada foto kartu (.image-tag).
class TravelImageTag extends StatelessWidget {
  final IconData icon;
  final String label;

  const TravelImageTag({
    super.key,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(242),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.ink),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
