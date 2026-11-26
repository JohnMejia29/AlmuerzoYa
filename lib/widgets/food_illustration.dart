import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Ilustracion vectorial limpia relacionada con comida y entrega rapida.
class FoodIllustration extends StatelessWidget {
  final double size;
  final IconData icon;
  final Color circleColor;
  final Color iconColor;
  final Color badgeColor;
  final IconData badgeIcon;

  const FoodIllustration({
    super.key,
    this.size = 116,
    this.icon = Icons.delivery_dining_rounded,
    this.circleColor = const Color(0x338CD3C3),
    this.iconColor = AppTheme.mint,
    this.badgeColor = AppTheme.goldAccent,
    this.badgeIcon = Icons.restaurant_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: circleColor,
            ),
          ),
          Container(
            width: size * 0.78,
            height: size * 0.78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: circleColor.withValues(alpha: 0.55),
            ),
            child: Icon(
              icon,
              size: size * 0.48,
              color: iconColor,
            ),
          ),
          Positioned(
            top: size * 0.06,
            right: size * 0.06,
            child: Container(
              padding: EdgeInsets.all(size * 0.07),
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                badgeIcon,
                size: size * 0.16,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
