import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/nubian_motifs.dart';
import '../widgets/devmaster_footer.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2350), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 720),
          pageBuilder:
              (_, animation, __) => FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOut,
                ),
                child: const HomeScreen(),
              ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.plaster,
          image: DecorationImage(
            image: AssetImage('assets/images/visual_reference.jpg'),
            fit: BoxFit.cover,
            opacity: .08,
          ),
        ),
        child: NubianBorder(
          child: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1100),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Transform.translate(
                        offset: Offset(0, 28 * (1 - value)),
                        child: Opacity(opacity: value, child: child),
                      );
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const NubianMark(size: 70),
                        const SizedBox(height: 22),
                        Text(
                          'الكينج',
                          style: Theme.of(
                            context,
                          ).textTheme.displayMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: AppColors.wood,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'بوابة الفن والتراث',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 58),
                        const _SplashDoor(),
                        const SizedBox(height: 38),
                        Text(
                          'جاري التحميل...',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.wood,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Positioned(
                  bottom: 8,
                  left: 0,
                  right: 0,
                  child: DevMasterFooter(
                    textColor: AppColors.ink,
                    color: AppColors.turquoise,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashDoor extends StatelessWidget {
  const _SplashDoor();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1800),
      curve: Curves.easeInOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: 140,
          height: 160,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.wood,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(82),
                    ),
                    border: Border.all(color: AppColors.turquoise, width: 6),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .35),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                ),
              ),
              // Right side music icon/button
              Align(
                alignment: Alignment.centerRight,
                child: FractionalTranslation(
                  translation: Offset(value * .22, 0),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.turquoise,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.turquoise.withValues(alpha: .4),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.music_note,
                        color: AppColors.wood,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
              // Left side music icon/button
              Align(
                alignment: Alignment.centerLeft,
                child: FractionalTranslation(
                  translation: Offset(-value * .22, 0),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.turquoise,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.turquoise.withValues(alpha: .4),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.music_note,
                        color: AppColors.wood,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
