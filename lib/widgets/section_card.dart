import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_colors.dart';
import 'mosque_pattern.dart';

/// Premium gradient card used for the main sections on Home
/// (Prototype v18: Quran green, Hadith brown, Masail teal, Bookmarks gold).
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
    this.borderColor,
    this.lightForeground = false,
    this.patternOpacity = 0.16,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;
  final Color? borderColor;

  /// Gold Bookmarks card uses dark green text and icons.
  final bool lightForeground;
  final double patternOpacity;

  @override
  Widget build(BuildContext context) {
    final foreground =
        lightForeground ? AppColors.primaryDark : AppColors.onPrimary;
    final subForeground = lightForeground
        ? AppColors.primaryDark.withValues(alpha: 0.78)
        : const Color(0xFFFFEEC2).withValues(alpha: 0.86);
    final iconBorder = lightForeground
        ? AppColors.primary.withValues(alpha: 0.5)
        : AppColors.accentLight.withValues(alpha: 0.85);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: borderColor ?? AppColors.accent,
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: gradient.last.withValues(alpha: 0.32),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned.fill(
                child: MosquePattern(
                  color: lightForeground
                      ? AppColors.primary
                      : AppColors.accentLight,
                  opacity: patternOpacity,
                ),
              ),
              // Soft decorative circle
              Positioned(
                right: -24,
                bottom: -24,
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.07),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 60,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: lightForeground
                              ? [
                                  AppColors.primary.withValues(alpha: 0.18),
                                  AppColors.primary.withValues(alpha: 0.06),
                                ]
                              : [
                                  Colors.white.withValues(alpha: 0.24),
                                  Colors.white.withValues(alpha: 0.07),
                                ],
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                          bottomLeft: Radius.circular(14),
                          bottomRight: Radius.circular(14),
                        ),
                        border: Border.all(color: iconBorder, width: 1.4),
                      ),
                      child: Icon(icon, color: foreground, size: 28),
                    ),
                    const SizedBox(height: 10),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        title,
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: AppStrings.fontRoman,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: foreground,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: AppStrings.fontRoman,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          color: subForeground,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
