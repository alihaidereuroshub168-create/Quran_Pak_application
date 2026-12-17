import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/mosque_logo.dart';
import '../../widgets/mosque_pattern.dart';
import '../../widgets/mosque_skyline.dart';
import '../../widgets/section_card.dart';

/// Home screen (Prototype v18):
/// hero with mosque medallion, Aaj ki Ayat card and main section cards.
/// Search, Masail and Settings are reached from other places.
/// Real ayat and masail content arrive in later phases.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const [
                    AppColors.darkBackgroundStart,
                    AppColors.darkBackgroundEnd,
                  ]
                : const [
                    Color(0xFFF8FCF5),
                    Color(0xFFF4FAF1),
                  ],
          ),
        ),
        child: Stack(
          children: [
            // Subtle mosque pattern behind the content (light mode)
            Positioned.fill(
              child: IgnorePointer(
                child: MosquePattern(
                  color: isDark ? AppColors.accentLight : AppColors.primary,
                  opacity: isDark ? 0.035 : 0.05,
                  tileSize: 72,
                ),
              ),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HeroSection(onSettingsTap: () => context.push('/settings')),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: const _SectionHeader(title: 'Aaj ki Ayat'),
                  ),
                  const SizedBox(height: 10),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: _AajKiAyatCard(),
                  ),
                  const SizedBox(height: 20),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: _SectionHeader(title: 'Main Sections'),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 0.95,
                      children: [
                        SectionCard(
                          title: 'Quran Pak',
                          subtitle: 'Kanzul Iman tarjuma',
                          icon: Icons.menu_book_rounded,
                          borderColor: AppColors.accent,
                          gradient: const [
                            Color(0xFF1A8A5F),
                            AppColors.primary,
                            AppColors.primaryDark,
                          ],
                          onTap: () => context.go('/quran'),
                        ),
                        SectionCard(
                          title: 'Hadith Books',
                          subtitle: 'Bukhari, Muslim, Mishkat',
                          icon: Icons.auto_stories_rounded,
                          borderColor: Color(0xFFD9A84E),
                          gradient: const [
                            Color(0xFF7A4A16),
                            Color(0xFF54300C),
                            Color(0xFF38200A),
                          ],
                          onTap: () => context.go('/hadith'),
                        ),
                        SectionCard(
                          title: 'Aqaid / Masail',
                          subtitle: 'Dalail + aitraz ke jawab',
                          icon: Icons.article_rounded,
                          borderColor: AppColors.accent,
                          gradient: const [
                            Color(0xFF12805A),
                            Color(0xFF0D6647),
                            Color(0xFF08402C),
                          ],
                          onTap: () => context.go('/masail'),
                        ),
                        SectionCard(
                          title: 'Bookmarks',
                          subtitle: 'Save ki hui cheezen',
                          icon: Icons.bookmark_rounded,
                          borderColor: const Color(0xFFA8841C),
                          lightForeground: true,
                          patternOpacity: 0.14,
                          gradient: const [
                            Color(0xFFF6DD8A),
                            Color(0xFFE3BC55),
                            AppColors.accent,
                          ],
                          onTap: () => context.push('/bookmarks'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.onSettingsTap});

  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A8A5F),
              AppColors.primary,
              AppColors.primaryDark,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Mosque line-art pattern
            const Positioned.fill(
              child: IgnorePointer(
                child: MosquePattern(opacity: 0.13, tileSize: 72),
              ),
            ),
            // Gold skyline near the bottom
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: IgnorePointer(
                child: MosqueSkyline(height: 62, opacity: 0.16),
              ),
            ),
            // Gold accent line at the bottom edge
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.accent.withValues(alpha: 0),
                      AppColors.accent,
                      AppColors.accentLight,
                      AppColors.accent,
                      AppColors.accent.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.25, 0.5, 0.75, 1],
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 12, 28),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: onSettingsTap,
                          tooltip: 'Settings',
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: AppColors.accentLight,
                          ),
                        ),
                      ],
                    ),
                    // Arch medallion with full gold mosque
                    Container(
                      width: 122,
                      height: 114,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.16),
                            Colors.white.withValues(alpha: 0.04),
                          ],
                        ),
                        border: Border.all(color: AppColors.accent, width: 2),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(61),
                          topRight: Radius.circular(61),
                          bottomLeft: Radius.circular(18),
                          bottomRight: Radius.circular(18),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.32),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: MosqueLogo(
                          size: 78,
                          color: AppColors.accentLight,
                          secondaryColor: AppColors.accent,
                          doorColor: AppColors.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: AppStrings.fontArabic,
                        fontSize: 23,
                        height: 1.7,
                        color: AppColors.accentLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Gold gradient app name
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFF6DA), Color(0xFFF0D47E), AppColors.accent],
                        stops: [0, 0.7, 1],
                      ).createShader(bounds),
                      child: const Text(
                        AppStrings.appName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppStrings.fontRoman,
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      AppStrings.appNameUrdu,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: AppStrings.fontUrdu,
                        fontSize: 20,
                        height: 2.1,
                        color: Color(0xFFFFEEC2),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Quran • Hadith • Dalail ke sath har masla',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppStrings.fontRoman,
                        fontSize: 12.5,
                        letterSpacing: 0.3,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.tagline,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppStrings.fontRoman,
                        fontSize: 11.5,
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AajKiAyatCard extends StatelessWidget {
  const _AajKiAyatCard();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primaryMid,
              AppColors.primary,
              AppColors.primaryDark,
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.accent, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 22,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: IgnorePointer(
                child: MosquePattern(opacity: 0.13, tileSize: 72),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'DAILY AYAT',
                    style: TextStyle(
                      fontFamily: AppStrings.fontRoman,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.2,
                      color: AppColors.accentLight,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Icon(
                    Icons.menu_book_rounded,
                    color: AppColors.accentLight,
                    size: 26,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Aaj ki Ayat aur uska Kanzul Iman tarjuma Quran module ke sath Phase 3 me yahan aayega.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppStrings.fontRoman,
                      fontSize: 14,
                      height: 1.65,
                      color: Color(0xFFDFF2E6),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'SAMPLE CONTENT PHASE 3 ME',
                      style: TextStyle(
                        fontFamily: AppStrings.fontRoman,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: AppColors.accentLight,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Row(
      children: [
        const Icon(
          Icons.mosque_rounded,
          size: 16,
          color: AppColors.accent,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontFamily: AppStrings.fontRoman,
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: isDark ? AppColors.accentLight : AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: 1.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.accent.withValues(alpha: 0.85),
                  AppColors.accent.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
