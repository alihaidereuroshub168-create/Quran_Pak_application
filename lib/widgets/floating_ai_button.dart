import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_colors.dart';
import 'mosque_logo.dart';

/// Side floating AI icon (Prototype v18):
/// green-and-gold circle with a gold mosque, pulse ring and an "AI" tag
/// at the bottom. It opens the AI Assistant screen.
class FloatingAiButton extends StatefulWidget {
  const FloatingAiButton({super.key});

  @override
  State<FloatingAiButton> createState() => _FloatingAiButtonState();
}

class _FloatingAiButtonState extends State<FloatingAiButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'AI Assistant',
      child: SizedBox(
        width: 80,
        height: 92,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Pulse ring
            Positioned(
              top: 8,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final t = _controller.value;
                  return Opacity(
                    opacity: (1 - t) * 0.6,
                    child: Transform.scale(
                      scale: 0.82 + t * 0.3,
                      child: Container(
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.accent,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Main button circle
            Positioned(
              top: 8,
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: Ink(
                  width: 62,
                  height: 62,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: Alignment(-0.35, -0.45),
                      radius: 1.05,
                      colors: [
                        Color(0xFF14754F),
                        AppColors.primary,
                        AppColors.primaryDark,
                      ],
                    ),
                    border: Border.fromBorderSide(
                      BorderSide(color: AppColors.accent, width: 2.5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x8814754F),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: InkWell(
                    onTap: () => context.push('/ai'),
                    child: const Center(
                      child: MosqueLogo(
                        size: 44,
                        color: AppColors.accentLight,
                        secondaryColor: AppColors.accent,
                        doorColor: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // AI tag at the bottom
            Positioned(
              bottom: 2,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.accentLight, AppColors.accent],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.primaryDark,
                      width: 1.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x66000000),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Text(
                    'AI',
                    style: TextStyle(
                      fontFamily: AppStrings.fontRoman,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                      height: 1.2,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
