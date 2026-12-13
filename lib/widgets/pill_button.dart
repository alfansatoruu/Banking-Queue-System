import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Tombol pil gelap seperti "Remind me" pada desain.
class PillButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color color;

  const PillButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.color = AppColors.charcoal,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onTap == null ? color.withAlpha(110) : color,
      elevation: 6,
      shadowColor: Colors.black.withAlpha(90),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 14),
                Icon(icon, color: Colors.white, size: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
