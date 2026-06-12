import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/section.dart';
import '../theme/app_theme.dart';
import '../widgets/nubian_motifs.dart';
import '../widgets/room_content_panel.dart';
import '../widgets/devmaster_footer.dart';
import '../services/api_service.dart';

class SectionRoomScreen extends StatefulWidget {
  const SectionRoomScreen({super.key, required this.section, this.isEnglish = false});

  final PortalSection section;
  final bool isEnglish;

  @override
  State<SectionRoomScreen> createState() => _SectionRoomScreenState();
}

class _SectionRoomScreenState extends State<SectionRoomScreen> {
  double _offsetX = 0;
  double _offsetY = 0;

  List<SectionItem> _apiItems = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final items = await ApiService.getItemsForSection(widget.section.id);
    if (mounted) {
      setState(() {
        // استخدم البيانات من API لو موجودة، وإلا استخدم الـ fallback
        _apiItems = items.isNotEmpty ? items : widget.section.items;
        _loading = false;
      });
    }
  }

  List<SectionItem> get _items =>
      _loading ? widget.section.items : (_apiItems.isNotEmpty ? _apiItems : widget.section.items);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          _offsetX = (_offsetX + details.delta.dx * .0012).clamp(-.045, .045);
          _offsetY = (_offsetY + details.delta.dy * .0012).clamp(-.035, .035);
        });
      },
      onPanEnd: (_) => setState(() {
        _offsetX = 0;
        _offsetY = 0;
      }),
      child: Scaffold(
        body: Stack(
          children: [
            // ── Premium animated background ──────────────────────────────
            Positioned.fill(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                transformAlignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, .001)
                  ..rotateY(_offsetX)
                  ..rotateX(_offsetY),
                child: _SectionRoomBackground(tint: widget.section.roomTint),
              ),
            ),
            // ── Color tint overlay ───────────────────────────────────────
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: .46),
                      widget.section.roomTint.withValues(alpha: .18),
                      Colors.black.withValues(alpha: .66),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
            const Positioned(
              top: 0, left: 0, right: 0,
              child: MotifStrip(height: 22),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                child: Column(
                  children: [
                    Row(
                      textDirection: widget.isEnglish ? TextDirection.ltr : TextDirection.rtl,
                      children: [
                        IconButton.filledTonal(
                          tooltip: widget.isEnglish ? 'Back' : 'رجوع',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(widget.isEnglish ? Icons.arrow_back_ios_new_rounded : Icons.arrow_back_rounded),
                        ),
                        const Spacer(),
                        Text(
                          widget.isEnglish ? 'El King' : 'الكينج',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: AppColors.cream,
                            fontWeight: FontWeight.w900,
                            shadows: const [Shadow(color: Colors.black, blurRadius: 16)],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: widget.isEnglish ? Alignment.centerLeft : Alignment.centerRight,
                      child: Row(
                        mainAxisAlignment: widget.isEnglish ? MainAxisAlignment.start : MainAxisAlignment.end,
                        textDirection: widget.isEnglish ? TextDirection.ltr : TextDirection.rtl,
                        children: [
                          Text(
                            widget.section.displayTitle(widget.isEnglish),
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: AppColors.cream,
                              fontWeight: FontWeight.w900,
                              shadows: const [Shadow(color: Colors.black, blurRadius: 18)],
                            ),
                          ),
                          if (_loading) ...[
                            const SizedBox(width: 10),
                            const SizedBox(
                              width: 16, height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.gold,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Spacer(),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 480,
                        maxHeight: MediaQuery.sizeOf(context).height * 0.55,
                      ),
                      child: RoomContentPanel(
                        section: widget.section.copyWith(items: _items),
                        isEnglish: widget.isEnglish,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const DevMasterFooter(
                      textColor: Colors.white,
                      color: AppColors.gold,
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

// ─── Premium Animated Background (CustomPainter) ─────────────────────────────
class _SectionRoomBackground extends StatefulWidget {
  const _SectionRoomBackground({required this.tint});
  final Color tint;

  @override
  State<_SectionRoomBackground> createState() => _SectionRoomBackgroundState();
}

class _SectionRoomBackgroundState extends State<_SectionRoomBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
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
      builder: (context, _) {
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/section_room_background.jpeg',
              fit: BoxFit.cover,
            ),
            CustomPaint(
              painter: _RoomBgPainter(tint: widget.tint, t: _ctrl.value),
              child: const SizedBox.expand(),
            ),
          ],
        );
      },
    );
  }
}

class _RoomBgPainter extends CustomPainter {
  final Color tint;
  final double t;

  const _RoomBgPainter({required this.tint, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // ── 1. Base deep dark gradient (Removed to make the background image visible) ──

    // ── 2. Section tint radial glow (top-center) ───────────────────────
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.0, -0.55),
          radius: 0.92,
          colors: [
            tint.withValues(alpha: 0.28),
            tint.withValues(alpha: 0.0),
          ],
        ).createShader(rect),
    );

    // ── 3. Animated diagonal gold lines (slow drift) ───────────────────
    final linePaint = Paint()
      ..color = const Color(0xffb8892a).withValues(alpha: 0.065)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;

    const lineCount = 20;
    final drift = t * size.width * 0.65;
    for (int i = 0; i < lineCount; i++) {
      final x = (i * (size.width / lineCount) + drift) % (size.width * 1.12) - size.width * 0.06;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height * 0.4, size.height),
        linePaint,
      );
    }

    // ── 4. Gold stars / constellation dots ────────────────────────────
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 28; i++) {
      final px = (i * 137.508 % 1.0) * size.width;
      final py = ((i * 89.3 + 17) % 1.0) * size.height;
      final pulse = 0.35 + 0.65 * ((1 + math.sin(t * 2 * math.pi + i * 1.1)) / 2);
      dotPaint.color = const Color(0xffd4a93a).withValues(alpha: 0.14 * pulse);
      canvas.drawCircle(Offset(px, py), 1.6 * pulse, dotPaint);
    }

    // ── 5. Large soft glowing orbs ────────────────────────────────────
    final orbPaint = Paint()
      ..style = PaintingStyle.fill;

    // Orb 1 – top-left (tint color)
    final orb1Alpha = 0.04 + 0.03 * math.sin(t * 2 * math.pi);
    orbPaint.shader = RadialGradient(
      colors: [tint.withValues(alpha: orb1Alpha), Colors.transparent],
      radius: 0.6,
    ).createShader(Rect.fromCenter(
      center: Offset(size.width * 0.22, size.height * 0.28),
      width: size.width * 0.8,
      height: size.width * 0.8,
    ));
    canvas.drawRect(rect, orbPaint);

    // Orb 2 – bottom-right (warm gold)
    final orb2Alpha = 0.035 + 0.025 * math.sin(t * 2 * math.pi + 2.0);
    orbPaint.shader = RadialGradient(
      colors: [const Color(0xffb8892a).withValues(alpha: orb2Alpha), Colors.transparent],
      radius: 0.55,
    ).createShader(Rect.fromCenter(
      center: Offset(size.width * 0.78, size.height * 0.72),
      width: size.width * 0.75,
      height: size.width * 0.75,
    ));
    canvas.drawRect(rect, orbPaint);

    // ── 6. Bottom warm gradient band ──────────────────────────────────
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            tint.withValues(alpha: 0.14 + 0.06 * math.sin(t * 2 * math.pi)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.42],
        ).createShader(rect),
    );

    // ── 7. Vignette ───────────────────────────────────────────────────
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 1.08,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.62)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RoomBgPainter old) => old.t != t || old.tint != tint;
}
