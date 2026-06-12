import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/section.dart';
import '../screens/section_room_screen.dart';
import '../theme/app_theme.dart';
import 'cached_art_image.dart';

class NubianWindowCard extends StatefulWidget {
  const NubianWindowCard({
    super.key,
    required this.section,
    required this.index,
  });

  final PortalSection section;
  final int index;

  @override
  State<NubianWindowCard> createState() => _NubianWindowCardState();
}

class _NubianWindowCardState extends State<NubianWindowCard> {
  bool _opened = false;
  bool _busy = false;

  Future<void> _openRoom() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _opened = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 560));
    if (!mounted) return;

    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 760),
        reverseTransitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, animation, __) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: SectionRoomScreen(section: widget.section),
          );
        },
      ),
    );

    if (!mounted) return;
    setState(() {
      _opened = false;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final delay = Duration(milliseconds: 80 * widget.index);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 520 + delay.inMilliseconds),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 26 * (1 - value)),
          child: Opacity(opacity: value.clamp(0, 1), child: child),
        );
      },
      child: GestureDetector(
        onTap: _openRoom,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final shutterWidth = constraints.maxWidth * .43;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(92),
                              bottom: Radius.circular(8),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: .3),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(92),
                              bottom: Radius.circular(8),
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors.turquoise,
                                  width: 7,
                                ),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(92),
                                  bottom: Radius.circular(8),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(82),
                                  bottom: Radius.circular(3),
                                ),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Hero(
                                      tag: 'section-${widget.section.id}',
                                      child: CachedArtImage(
                                        url: widget.section.coverUrl,
                                      ),
                                    ),
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.black.withValues(alpha: .08),
                                            Colors.transparent,
                                            Colors.black.withValues(alpha: .24),
                                          ],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                        ),
                                      ),
                                    ),
                                    Positioned.fill(
                                      child: IgnorePointer(
                                        child: CustomPaint(
                                          painter: _ArchOrnamentPainter(),
                                        ),
                                      ),
                                    ),
                                    _Shutter(
                                      alignment: Alignment.centerLeft,
                                      width: shutterWidth,
                                      opened: _opened,
                                      isLeft: true,
                                    ),
                                    _Shutter(
                                      alignment: Alignment.centerRight,
                                      width: shutterWidth,
                                      opened: _opened,
                                      isLeft: false,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            _WindowLabel(section: widget.section, number: widget.index + 1),
          ],
        ),
      ),
    );
  }
}

class _Shutter extends StatelessWidget {
  const _Shutter({
    required this.alignment,
    required this.width,
    required this.opened,
    required this.isLeft,
  });

  final Alignment alignment;
  final double width;
  final bool opened;
  final bool isLeft;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: AnimatedSlide(
        offset: opened ? Offset(isLeft ? -1.18 : 1.18, 0) : Offset.zero,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
        child: AnimatedRotation(
          turns: opened ? (isLeft ? -.035 : .035) : 0,
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeInOutCubic,
          child: Container(
            width: width,
            decoration: BoxDecoration(
              color: AppColors.wood,
              border: Border(
                left: BorderSide(
                  color: Colors.black.withValues(alpha: isLeft ? .12 : .28),
                  width: 2,
                ),
                right: BorderSide(
                  color: Colors.black.withValues(alpha: isLeft ? .28 : .12),
                  width: 2,
                ),
              ),
              image: const DecorationImage(
                image: AssetImage('assets/images/visual_reference.jpg'),
                fit: BoxFit.cover,
                opacity: .1,
              ),
            ),
            child: CustomPaint(painter: _ShutterPainter(isLeft: isLeft)),
          ),
        ),
      ),
    );
  }
}

class _WindowLabel extends StatelessWidget {
  const _WindowLabel({required this.section, required this.number});

  final PortalSection section;
  final int number;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.wood, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .18),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 10,
              backgroundColor: AppColors.wood,
              child: Text(
                '$number',
                style: const TextStyle(
                  color: AppColors.cream,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                section.shortLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                  height: 1,
                ),
              ),
            ),
            const SizedBox(width: 7),
            Icon(section.icon, size: 16, color: AppColors.wood),
          ],
        ),
      ),
    );
  }
}

class _ShutterPainter extends CustomPainter {
  const _ShutterPainter({required this.isLeft});

  final bool isLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.gold.withValues(alpha: .65);

    final inset = size.width * .2;
    final top = size.height * .18;
    final bottom = size.height * .82;
    final fill =
        Paint()
          ..style = PaintingStyle.fill
          ..color = AppColors.woodLight.withValues(alpha: .48);
    for (var x = 0.0; x < size.width; x += size.width / 4) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 1.5, size.height), fill);
    }

    canvas.drawLine(
      Offset(inset, top),
      Offset(size.width - inset, bottom),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - inset, top),
      Offset(inset, bottom),
      paint,
    );
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      math.min(size.width, size.height) * .13,
      paint,
    );

    paint.color = AppColors.turquoise.withValues(alpha: .8);
    canvas.drawRect(
      Rect.fromLTWH(inset, top, size.width - inset * 2, bottom - top),
      paint,
    );

    paint.color = AppColors.clay.withValues(alpha: .9);
    for (var y = top + 12; y < bottom; y += 28) {
      canvas.drawCircle(Offset(size.width / 2, y), 3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ShutterPainter oldDelegate) =>
      oldDelegate.isLeft != isLeft;
}

class _ArchOrnamentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final center = Offset(size.width / 2, size.height * .23);
    final radius = size.width * .32;
    for (var i = 0; i < 13; i++) {
      final angle = math.pi + (math.pi * i / 12);
      final p = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      paint.color = i.isEven ? AppColors.clay : AppColors.gold;
      canvas.drawCircle(p, 3.2, paint);
    }
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = AppColors.gold.withValues(alpha: .75);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * .72),
      math.pi,
      math.pi,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
