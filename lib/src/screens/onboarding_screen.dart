import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/devmaster_footer.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _slide;
  late final Animation<double> _fade;

  static const double imageTranslationFactor = 0.5;
  static const double imageAlignmentX = 0.4;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();
    _slide = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(.45, 1, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _enter({required bool isEnglish}) {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => HomeScreen(isEnglish: isEnglish),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff17110c),
      body: Stack(
        children: [
          // ─── Background image ───────────────────────────────────────
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xff2a1a10),
                    Color(0xffefe1c9),
                    Color(0xff100b08),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final width = MediaQuery.sizeOf(context).width;
                  return Transform.translate(
                    offset: Offset(
                      (1 - _slide.value) * width * imageTranslationFactor,
                      0,
                    ),
                    child: Image.asset(
                      'assets/images/onboarding_king.jpeg',
                      fit: BoxFit.fitHeight,
                      alignment: Alignment(imageAlignmentX, 0),
                    ),
                  );
                },
              ),
            ),
          ),

          // ─── Dark vignette overlay ───────────────────────────────────
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.55),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.85),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.2, 0.55, 1.0],
                ),
              ),
            ),
          ),

          // ─── Content ────────────────────────────────────────────────
          SafeArea(
            child: Stack(
              children: [
                // ── Bottom mixer buttons ──
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 12,
                  child: FadeTransition(
                    opacity: _fade,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ─── Mixer (scaled down 82%) ───────────────────
                        Transform.scale(
                          scale: 0.82,
                          alignment: Alignment.bottomCenter,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: MixerLanguageCrossfader(
                              onSelectLanguage:
                                  (isEnglish) => _enter(isEnglish: isEnglish),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // ─── Company Logo (below mixer, fully visible) ─
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Image.asset(
                            'assets/images/logo.png',
                            height: 64,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Mohamed Mounir • محمد منير',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.35),
                            fontSize: 11,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const DevMasterFooter(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Mixer-style language button
// ─────────────────────────────────────────────────────────────────────────────
class _MixerButton extends StatefulWidget {
  const _MixerButton({
    required this.label,
    required this.sublabel,
    required this.isEnglish,
    required this.slideAnimation,
    required this.onTap,
  });

  final String label;
  final String sublabel;
  final bool isEnglish;
  final Animation<double> slideAnimation;
  final VoidCallback onTap;

  @override
  State<_MixerButton> createState() => _MixerButtonState();
}

class _MixerButtonState extends State<_MixerButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final slideOffset =
        widget.isEnglish
            ? Offset((1 - widget.slideAnimation.value) * screenW * 0.7, 0)
            : Offset(-(1 - widget.slideAnimation.value) * screenW * 0.7, 0);

    return AnimatedBuilder(
      animation: widget.slideAnimation,
      builder: (context, child) {
        return Transform.translate(offset: slideOffset, child: child);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 0.96 : 1.0,
            duration: const Duration(milliseconds: 100),
            child: Container(
              height: 72,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(
                  color: (widget.isEnglish
                          ? AppColors.turquoise
                          : AppColors.gold)
                      .withValues(alpha: 0.6),
                  width: 1.5,
                ),
                gradient: LinearGradient(
                  colors:
                      widget.isEnglish
                          ? [const Color(0xff0a2a33), const Color(0xff0d4a5a)]
                          : [const Color(0xff2a1500), const Color(0xff5a2e08)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(12),
                      ),
                      color: Colors.black.withValues(alpha: 0.4),
                    ),
                    child: _MixerFader(
                      color:
                          widget.isEnglish
                              ? AppColors.turquoise
                              : AppColors.gold,
                      isEnglish: widget.isEnglish,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment:
                            widget.isEnglish
                                ? CrossAxisAlignment.start
                                : CrossAxisAlignment.end,
                        children: [
                          Text(
                            widget.label,
                            textAlign:
                                widget.isEnglish
                                    ? TextAlign.left
                                    : TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color:
                                  widget.isEnglish
                                      ? AppColors.turquoise
                                      : AppColors.gold,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.sublabel,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 10,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: 42,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(12),
                      ),
                      color: Colors.black.withValues(alpha: 0.4),
                    ),
                    child: _MixerEqBars(
                      color:
                          widget.isEnglish
                              ? AppColors.turquoise
                              : AppColors.clay,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Animated fader knob for mixer button
class _MixerFader extends StatefulWidget {
  final Color color;
  final bool isEnglish;
  const _MixerFader({required this.color, required this.isEnglish});
  @override
  State<_MixerFader> createState() => _MixerFaderState();
}

class _MixerFaderState extends State<_MixerFader>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _anim = Tween<double>(
      begin: 0.2,
      end: 0.75,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        return CustomPaint(
          painter: _FaderPainter(value: _anim.value, color: widget.color),
        );
      },
    );
  }
}

class _FaderPainter extends CustomPainter {
  final double value;
  final Color color;
  _FaderPainter({required this.value, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final trackPaint =
        Paint()
          ..color = Colors.white.withValues(alpha: 0.12)
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final trackTop = size.height * 0.15;
    final trackBottom = size.height * 0.85;
    final knobY = trackTop + (trackBottom - trackTop) * (1 - value);

    canvas.drawLine(Offset(cx, trackTop), Offset(cx, trackBottom), trackPaint);

    final fillPaint =
        Paint()
          ..color = color.withValues(alpha: 0.3)
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx, knobY), Offset(cx, trackBottom), fillPaint);

    final knobPaint =
        Paint()
          ..color = color
          ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, knobY), width: 22, height: 10),
        const Radius.circular(4),
      ),
      knobPaint,
    );
    final knobStroke =
        Paint()
          ..color = Colors.white.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, knobY), width: 22, height: 10),
        const Radius.circular(4),
      ),
      knobStroke,
    );
  }

  @override
  bool shouldRepaint(_FaderPainter old) => old.value != value;
}

// Animated EQ bars for mixer button
class _MixerEqBars extends StatefulWidget {
  final Color color;
  const _MixerEqBars({required this.color});
  @override
  State<_MixerEqBars> createState() => _MixerEqBarsState();
}

class _MixerEqBarsState extends State<_MixerEqBars>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return CustomPaint(
          painter: _EqBarsPainter(t: _ctrl.value, color: widget.color),
        );
      },
    );
  }
}

class _EqBarsPainter extends CustomPainter {
  final double t;
  final Color color;
  _EqBarsPainter({required this.t, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const barCount = 4;
    final barW = (size.width - 10) / barCount - 3;
    final maxH = size.height * 0.6;
    final baseY = size.height * 0.8;
    final paint =
        Paint()
          ..style = PaintingStyle.fill
          ..strokeCap = StrokeCap.round;

    for (int i = 0; i < barCount; i++) {
      final phase = i * 0.7;
      final h = maxH * (0.3 + 0.7 * (sin(t * 2 * pi + phase) * 0.5 + 0.5));
      final x = 5 + i * (barW + 3);
      paint.color = color.withValues(alpha: 0.7 + 0.3 * (i / barCount));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, baseY - h, barW, h),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_EqBarsPainter old) => old.t != t;
}

// ─────────────────────────────────────────────────────────────────────────────
// Beautiful Mixing Console Language Crossfader (Tactile DJ Slider)
// ─────────────────────────────────────────────────────────────────────────────
class MixerLanguageCrossfader extends StatefulWidget {
  const MixerLanguageCrossfader({super.key, required this.onSelectLanguage});

  final Function(bool isEnglish) onSelectLanguage;

  @override
  State<MixerLanguageCrossfader> createState() =>
      _MixerLanguageCrossfaderState();
}

class _MixerLanguageCrossfaderState extends State<MixerLanguageCrossfader>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _knobPositionAnim;

  double _knobValue = 0.5;
  bool _isDragging = false;
  bool _selected = false;
  double _dragDelta = 0.0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _knobPositionAnim = Tween<double>(begin: 0.5, end: 0.5).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _animateTo(double targetValue, bool isEnglish) {
    if (_selected) return;
    setState(() {
      _selected = true;
      _knobValue = targetValue;
    });

    _knobPositionAnim = Tween<double>(
      begin: _knobPositionAnim.value,
      end: targetValue,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward(from: 0.0);

    // Future.delayed is guaranteed to fire — no ticker/context issues
    Future.delayed(const Duration(milliseconds: 420), () {
      if (mounted) widget.onSelectLanguage(isEnglish);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xff16110d).withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.wood.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Ticks
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                11,
                (i) => Container(
                  width: i == 5 ? 2.5 : 1.5,
                  height: i % 5 == 0 ? 12 : 6,
                  color:
                      i == 5
                          ? AppColors.gold.withValues(alpha: 0.6)
                          : Colors.white.withValues(alpha: 0.2),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),

          // Track & Knob
          LayoutBuilder(
            builder: (context, constraints) {
              final trackWidth = constraints.maxWidth;
              const knobWidth = 46.0;
              final maxSlideDistance = trackWidth - knobWidth;

              final currentVal = _knobPositionAnim.value;
              final knobLeftOffset = currentVal * maxSlideDistance;

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: (_) {
                  if (_selected) return;
                  setState(() {
                    _isDragging = true;
                    _dragDelta = 0.0;
                  });
                },
                onHorizontalDragUpdate: (details) {
                  if (_selected) return;
                  _dragDelta += details.delta.dx;
                  if (_dragDelta < -8.0) {
                    // ← drag left = English
                    _animateTo(0.0, true);
                  } else if (_dragDelta > 8.0) {
                    // ← drag right = Arabic
                    _animateTo(1.0, false);
                  }
                },
                onHorizontalDragEnd: (details) {
                  if (_selected) return;
                  setState(() {
                    _isDragging = false;
                  });

                  _knobPositionAnim = Tween<double>(
                    begin: _knobPositionAnim.value,
                    end: 0.5,
                  ).animate(
                    CurvedAnimation(
                      parent: _animController,
                      curve: Curves.easeOutBack,
                    ),
                  );
                  _animController.forward(from: 0.0);
                  setState(() {
                    _knobValue = 0.5;
                  });
                },
                child: SizedBox(
                  height: 64,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Container(
                        height: 8,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                            width: 1,
                          ),
                        ),
                      ),
                      // ← لما الـ knob على الشمال = إنجليزي (turquoise)
                      if (currentVal < 0.5)
                        Positioned(
                          left: knobWidth / 2,
                          right: trackWidth - (knobLeftOffset + knobWidth / 2),
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.turquoise.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(2),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.turquoise,
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                      // ← لما الـ knob على اليمين = عربي (gold)
                      if (currentVal > 0.5)
                        Positioned(
                          left: knobLeftOffset + knobWidth / 2,
                          right: knobWidth / 2,
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.gold.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(2),
                              boxShadow: [
                                BoxShadow(color: AppColors.gold, blurRadius: 8),
                              ],
                            ),
                          ),
                        ),
                      Positioned(
                        left: trackWidth / 2 - 1,
                        child: Container(
                          width: 2,
                          height: 20,
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                      ),
                      Positioned(
                        left: knobLeftOffset,
                        child: AnimatedBuilder(
                          animation: _knobPositionAnim,
                          builder: (context, _) {
                            final val =
                                _isDragging
                                    ? _knobValue
                                    : _knobPositionAnim.value;
                            // ← شمال = turquoise (إنجليزي) ، يمين = gold (عربي)
                            final Color indicatorColor =
                                val < 0.45
                                    ? AppColors.turquoise
                                    : (val > 0.55
                                        ? AppColors.gold
                                        : Colors.white);

                            return Container(
                              width: knobWidth,
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xff4a4540),
                                    Color(0xff221f1d),
                                    Color(0xff4a4540),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: const Color(0xff11100f),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.7),
                                    blurRadius: 10,
                                    offset: const Offset(0, 6),
                                  ),
                                  BoxShadow(
                                    color: indicatorColor.withValues(
                                      alpha: 0.25,
                                    ),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: List.generate(
                                      4,
                                      (_) => Container(
                                        width: 22,
                                        height: 1.5,
                                        color: Colors.black.withValues(
                                          alpha: 0.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 3.5,
                                    height: double.infinity,
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: indicatorColor,
                                      borderRadius: BorderRadius.circular(1),
                                      boxShadow: [
                                        BoxShadow(
                                          color: indicatorColor,
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),

          // Labels - English على الشمال، العربية على اليمين
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // ── الشمال = English ──
              GestureDetector(
                onTap: () => _animateTo(0.0, true),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color:
                        _knobValue < 0.40
                            ? AppColors.turquoise.withValues(alpha: 0.12)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          _knobValue < 0.40
                              ? AppColors.turquoise.withValues(alpha: 0.4)
                              : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color:
                              _knobValue < 0.40
                                  ? AppColors.turquoise
                                  : Colors.grey.shade800,
                          shape: BoxShape.circle,
                          boxShadow:
                              _knobValue < 0.40
                                  ? [
                                    BoxShadow(
                                      color: AppColors.turquoise,
                                      blurRadius: 6,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                  : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'ENGLISH',
                        style: TextStyle(
                          color:
                              _knobValue < 0.40
                                  ? AppColors.turquoise
                                  : Colors.white60,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── اليمين = العربية ──
              GestureDetector(
                onTap: () => _animateTo(1.0, false),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color:
                        _knobValue > 0.60
                            ? AppColors.gold.withValues(alpha: 0.12)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          _knobValue > 0.60
                              ? AppColors.gold.withValues(alpha: 0.4)
                              : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'العربية',
                        style: TextStyle(
                          color:
                              _knobValue > 0.60
                                  ? AppColors.gold
                                  : Colors.white60,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color:
                              _knobValue > 0.60
                                  ? AppColors.gold
                                  : Colors.grey.shade800,
                          shape: BoxShape.circle,
                          boxShadow:
                              _knobValue > 0.60
                                  ? [
                                    BoxShadow(
                                      color: AppColors.gold,
                                      blurRadius: 6,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                  : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
