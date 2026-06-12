import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../data/sections.dart';
import 'section_room_screen.dart';
import 'album_songs_screen.dart';
import '../services/ambience_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/nubian_motifs.dart';
import '../widgets/devmaster_footer.dart';
import 'king_chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.isEnglish = false});

  /// When true the English background image and English side-menu are used.
  final bool isEnglish;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}



class _HomeScreenState extends State<HomeScreen> {

  final AmbienceController _ambience = AmbienceController();
  bool _showSideMenu = false;
  int _bgIndex = 0; // 0 = main Arabic bg, 1 = alternate Arabic bg

  /// Convenience getter — avoids typing widget.isEnglish everywhere.
  bool get _isEnglish => widget.isEnglish;

  late final ScrollController _albumScrollController;
  Timer? _autoScrollTimer;
  bool _isUserScrolling = false;

  @override
  void initState() {
    super.initState();
    _ambience.start();
    _albumScrollController = ScrollController();
    _albumScrollController.addListener(() {
      // Track if user is scrolling
      _isUserScrolling = true;
    });
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 60), (
      timer,
    ) {
      if (!mounted || _isUserScrolling) return;
      if (!_albumScrollController.hasClients) return;

      double maxScroll = _albumScrollController.position.maxScrollExtent;
      double currentScroll = _albumScrollController.position.pixels;

      if (currentScroll >= maxScroll - 10) {
        _albumScrollController.jumpTo(0);
      } else {
        _albumScrollController.animateTo(
          currentScroll + 1.5,
          duration: const Duration(milliseconds: 60),
          curve: Curves.linear,
        );
      }
    });

    // Stop auto-scroll after 10 seconds without user interaction
    Future.delayed(const Duration(milliseconds: 500), () {
      _isUserScrolling = false;
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _albumScrollController.dispose();
    _ambience.dispose();
    super.dispose();
  }

  void _openSection(int index) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 680),
        reverseTransitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, animation, __) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: SectionRoomScreen(section: portalSections[index], isEnglish: _isEnglish),
          );
        },
      ),
    );
  }

  /// Arabic window-to-action mapping by rect index.
  /// Returns: >=0 → portalSections index, -1 → disabled, -2 → KingChatScreen.
  int _arWindowAction(int rectIndex) {
    if (_bgIndex == 0) {
      // bg0 (right→left): biography, albums, singles | clips, يوميات(off), photos
      // rect: 0=top-left, 1=top-center, 2=top-right, 3=bot-left, 4=bot-center, 5=bot-right
      const m = [4, 0, 3, 1, -1, 5];
      return m[rectIndex];
    } else {
      // bg1 (right→left): راديو(off), حفلات(off), لقاءات | تواصل معي(chat), (motif), أخبار(off)
      const m = [-1, -1, 2, -2, -1, -1];
      return m[rectIndex];
    }
  }

  /// English window-to-action mapping by rect index.
  /// Returns: >=0 → portalSections index, -1 → disabled, -2 → KingChatScreen.
  int _enWindowAction(int rectIndex) {
    if (_bgIndex == 0) {
      // bg0 (left→right): Singles, Albums, Biography | Images, Reels(off), Clips
      // rect: 0=top-left(Singles), 1=top-center(Albums), 2=top-right(Biography)
      //        3=bot-left(Images),  4=bot-center(Reels=off), 5=bot-right(Clips)
      // portalSections indices: singles=4, albums=0, biography=3, photos=1, clips=5
      const m = [4, 0, 3, 1, -1, 5];
      return m[rectIndex];
    } else {
      // bg1 (left→right): Radio(off), Concerts(off), Interviews | ContactMe(chat), (motif=off), News(off)
      // rect: 0=top-left(Radio=off), 1=top-center(Concerts=off), 2=top-right(Interviews)
      //        3=bot-left(ContactMe=chat), 4=bot-center(motif=off), 5=bot-right(News=off)
      // portalSections indices: interviews=2
      const m = [-1, -1, 2, -2, -1, -1];
      return m[rectIndex];
    }
  }



  List<Widget> _buildWindowZones() {
    // Window rects calibrated to the 3×2 grid in both facade images.
    // Screen 1 row labels below each arch, Screen 2 same grid positions.
    const windowRects = [
      Rect.fromLTRB(0.03, 0.08, 0.36, 0.50), // 0 – top-left
      Rect.fromLTRB(0.34, 0.08, 0.67, 0.50), // 1 – top-center
      Rect.fromLTRB(0.65, 0.08, 0.98, 0.50), // 2 – top-right
      Rect.fromLTRB(0.03, 0.52, 0.36, 0.88), // 3 – bot-left
      Rect.fromLTRB(0.34, 0.52, 0.67, 0.88), // 4 – bot-center
      Rect.fromLTRB(0.65, 0.52, 0.98, 0.88), // 5 – bot-right
    ];

    return [
      // ── Swipe detector for background swap (both Arabic & English) ──
      Positioned.fill(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragEnd: (details) {
            if (_showSideMenu) return;
            final v = details.primaryVelocity ?? 0;
            if (_isEnglish) {
              if (v < -300 && _bgIndex == 0) setState(() => _bgIndex = 1);
              if (v > 300 && _bgIndex == 1) setState(() => _bgIndex = 0);
            } else {
              if (v > 300 && _bgIndex == 0) setState(() => _bgIndex = 1);
              if (v < -300 && _bgIndex == 1) setState(() => _bgIndex = 0);
            }
          },
        ),
      ),
      // ── Tappable window zones ──
      Positioned.fill(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            return Stack(
              children: [
                for (int i = 0; i < windowRects.length; i++)
                  Positioned(
                    left: windowRects[i].left * w,
                    top: windowRects[i].top * h,
                    width: windowRects[i].width * w,
                    height: windowRects[i].height * h,
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () {
                        final action = _isEnglish
                            ? _enWindowAction(i)
                            : _arWindowAction(i);
                        if (action == -1) return;
                        if (action == -2) {
                          // Contact Me → open 1-on-1 chat with The King
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => KingChatScreen(isEnglish: _isEnglish),
                            ),
                          );
                        } else {
                          _openSection(action);
                        }
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.night,
      bottomNavigationBar: Container(
        color: const Color(0xff4a2711),
        child: const SafeArea(
          child: DevMasterFooter(
            textColor: Colors.white,
            color: AppColors.gold,
          ),
        ),
      ),
      body: Column(
        children: [
          // ── Advertising Banner ──
          SafeArea(
            bottom: false,
            child: Container(
              width: double.infinity,
              height: 52,
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xff4a2711),
                    Color(0xff8a5429),
                    Color(0xff4a2711),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.7),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.08,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(
                            12,
                            (index) => const Icon(
                              Icons.grid_3x3_rounded,
                              color: AppColors.gold,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.campaign_rounded,
                            color: AppColors.gold,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isEnglish ? 'ADVERTISING SPACE' : 'مساحة إعلانية',
                            style: const TextStyle(
                              color: AppColors.plaster,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.campaign_rounded,
                            color: AppColors.gold,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Facade Area (fills most of screen)
          Expanded(
            child: Stack(
              children: [
                // ── Background switches based on language selection ──
                Positioned.fill(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 700),
                    layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
                      return Stack(
                        fit: StackFit.expand,
                        children: <Widget>[
                          ...previousChildren,
                          if (currentChild != null) currentChild,
                        ],
                      );
                    },
                    child: SizedBox.expand(
                      key: ValueKey('${_isEnglish}_$_bgIndex'),
                      child: Image.asset(
                        _isEnglish
                            ? (_bgIndex == 0
                                ? 'assets/images/background english.png'
                                : 'assets/images/background english_2.png')
                            : (_bgIndex == 0
                                ? 'assets/images/home_facade_background.png'
                                : 'assets/images/home_facade_background_2.png'),
                        fit: BoxFit.fill,
                        errorBuilder: (context, error, stackTrace) {
                          // Fallback if image fails to load
                          return Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xff3a2010),
                                  Color(0xff1a0e06),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                color: AppColors.gold,
                                size: 48,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                // Clickable window zones — positioned proportionally over the
                // 3×2 grid of windows in the facade image (750×998 mockup).
                // Row 1: top ~8%, bottom ~47% | Row 2: top ~50%, bottom ~90%
                // Col 1: 0–33% | Col 2: 33–66% | Col 3: 66–100%
                ..._buildWindowZones(),
                // Menu toggle button — visible floating button
                // Arabic: top-right corner | English: top-left corner
                Positioned(
                  top: 52,
                  right: _isEnglish ? null : 12,
                  left: _isEnglish ? 12 : null,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _showSideMenu = true;
                      });
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.45),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.menu_rounded,
                        color: AppColors.gold,
                        size: 22,
                      ),
                    ),
                  ),
                ),
                // Audio control button and animated visualizer
                // Arabic: top-left | English: top-right
                Positioned(
                  top: 52,
                  left: _isEnglish ? null : 12,
                  right: _isEnglish ? 12 : null,
                  child: AnimatedBuilder(
                    animation: _ambience,
                    builder: (context, _) {
                      final isAR = !_isEnglish;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        // visualizer before icon in English, after in Arabic
                        textDirection:
                            isAR ? TextDirection.ltr : TextDirection.rtl,
                        children: [
                          IconButton.filled(
                            tooltip:
                                _ambience.enabled
                                    ? (_isEnglish
                                        ? 'Mute Shababek'
                                        : 'كتم شبابيك')
                                    : (_isEnglish
                                        ? 'Play Shababek'
                                        : 'تشغيل شبابيك'),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black.withValues(
                                alpha: 0.55,
                              ),
                              foregroundColor: AppColors.gold,
                            ),
                            onPressed: _ambience.toggle,
                            icon: Icon(
                              _ambience.enabled
                                  ? Icons.volume_up_rounded
                                  : Icons.volume_off_rounded,
                            ),
                          ),
                          if (_ambience.enabled) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.turquoise.withValues(
                                    alpha: 0.3,
                                  ),
                                  width: 1,
                                ),
                              ),
                              child: _AudioVisualizer(
                                isPlaying: _ambience.enabled,
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
                // Dark Scrim when Custom Side Menu is Open
                if (_showSideMenu)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _showSideMenu = false;
                        });
                      },
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                // Custom Side Menu — opens from right (AR) or left (EN)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  top: 0,
                  bottom: 0,
                  // Arabic: slides in from right
                  right:
                      _isEnglish
                          ? null
                          : (_showSideMenu
                              ? 0
                              : -MediaQuery.sizeOf(context).width * 0.62),
                  // English: slides in from left
                  left:
                      _isEnglish
                          ? (_showSideMenu
                              ? 0
                              : -MediaQuery.sizeOf(context).width * 0.62)
                          : null,
                  width: MediaQuery.sizeOf(context).width * 0.62,
                  child: _SideMenu(
                    ambience: _ambience,
                    isEnglish: _isEnglish,
                    onClose: () {
                      setState(() {
                        _showSideMenu = false;
                      });
                    },
                    onSectionTap: (index) {
                      setState(() {
                        _showSideMenu = false;
                      });
                      _openSection(index);
                    },
                    onContactTap: () {
                      setState(() => _showSideMenu = false);
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => KingChatScreen(isEnglish: _isEnglish),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          // Albums Carousel Strip (Bottom)
          Container(
            height: 130,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xff221107),
                  Color(0xff4a2711),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Listener(
                    onPointerDown: (_) {
                      _isUserScrolling = true;
                      if (_albumScrollController.hasClients) {
                        _albumScrollController.jumpTo(_albumScrollController.offset);
                      }
                    },
                    onPointerUp: (_) {
                      Future.delayed(const Duration(seconds: 3), () {
                        if (mounted) {
                          _isUserScrolling = false;
                        }
                      });
                    },
                    child: NotificationListener<ScrollNotification>(
                        onNotification: (notification) {
                          if (notification is ScrollStartNotification) {
                            _isUserScrolling = true;
                          } else if (notification is ScrollEndNotification) {
                            _isUserScrolling = false;
                            Future.delayed(const Duration(seconds: 2), () {
                              if (mounted) {
                                _isUserScrolling = false;
                              }
                            });
                          }
                          return false;
                        },
                        child: (() {
                          final albums = portalSections.firstWhere((s) => s.id == 'albums').items;
                          return ListView.builder(
                            controller: _albumScrollController,
                            scrollDirection: Axis.horizontal,
                            itemCount: albums.length * 100,
                            itemBuilder: (context, index) {
                              final album = albums[index % albums.length];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    PageRouteBuilder<void>(
                                      transitionDuration: const Duration(milliseconds: 550),
                                      reverseTransitionDuration: const Duration(milliseconds: 350),
                                      pageBuilder: (_, animation, __) {
                                        return FadeTransition(
                                          opacity: CurvedAnimation(
                                            parent: animation,
                                            curve: Curves.easeOut,
                                          ),
                                          child: AlbumSongsScreen(albumItem: album),
                                        );
                                      },
                                    ),
                                  );
                                },
                                child: Container(
                                  width: 105,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppColors.gold,
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.5,
                                        ),
                                        blurRadius: 5,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(9),
                                    child: Stack(
                                      children: [
                                        Positioned.fill(
                                          child: Image.asset(
                                            album.thumbnailUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, _) =>
                                                Container(
                                                  color: const Color(0xff3a2010),
                                                  child: Column(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      const Icon(Icons.album_rounded, color: AppColors.gold, size: 28),
                                                      const SizedBox(height: 4),
                                                      Padding(
                                                        padding: const EdgeInsets.symmetric(horizontal: 4),
                                                        child: Text(
                                                          album.title,
                                                          maxLines: 2,
                                                          textAlign: TextAlign.center,
                                                          style: const TextStyle(color: AppColors.gold, fontSize: 8, fontWeight: FontWeight.bold),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                          ),
                                        ),
                                        Positioned.fill(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.transparent,
                                                  Colors.black.withValues(
                                                    alpha: 0.7,
                                                  ),
                                                ],
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 6,
                                          left: 5,
                                          right: 5,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                album.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                album.year,
                                                style: TextStyle(
                                                  color: AppColors.gold,
                                                  fontSize: 8,
                                                  fontWeight: FontWeight.w700,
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
                            },
                          );
                        })(),
                    ),
                  ),
                ),
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: MotifStrip(height: 8),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SideMenu extends StatelessWidget {
  const _SideMenu({
    required this.ambience,
    required this.onSectionTap,
    required this.onClose,
    required this.onContactTap,
    this.isEnglish = false,
  });

  final AmbienceController ambience;
  final ValueChanged<int> onSectionTap;
  final VoidCallback onClose;
  final VoidCallback onContactTap;
  final bool isEnglish;

  // English labels for each section (same order as portalSections)
  static const _enLabels = [
    'Albums',
    'Photos',
    'Interviews',
    'Biography',
    'Singles',
    'Music Videos',
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.cream.withValues(alpha: 0.96),
                    AppColors.plaster.withValues(alpha: 0.92),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -40,
                    right: -50,
                    child: Opacity(
                      opacity: 0.08,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.wood,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -80,
                    left: -60,
                    child: Opacity(
                      opacity: 0.06,
                      child: Transform.rotate(
                        angle: 0.785,
                        child: Container(
                          width: 240,
                          height: 240,
                          decoration: const BoxDecoration(
                            color: AppColors.gold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 250,
                    right: 20,
                    child: Opacity(
                      opacity: 0.04,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: const BoxDecoration(
                          color: AppColors.turquoise,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset:
                      isEnglish
                          ? const Offset(
                            8,
                            0,
                          ) // shadow on right when left-drawer
                          : const Offset(
                            -8,
                            0,
                          ), // shadow on left when right-drawer
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Row(
                      // Close button on the right for English (left-drawer)
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (isEnglish)
                          IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.wood,
                            ),
                            onPressed: onClose,
                          )
                        else
                          const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment:
                              isEnglish
                                  ? CrossAxisAlignment.start
                                  : CrossAxisAlignment.end,
                          children: [
                            Text(
                              isEnglish ? 'The King' : 'الكينج',
                              style: Theme.of(
                                context,
                              ).textTheme.headlineMedium?.copyWith(
                                color: AppColors.wood,
                                fontWeight: FontWeight.w900,
                                letterSpacing: isEnglish ? 1.5 : 0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isEnglish
                                  ? 'Art & Heritage Portal'
                                  : 'بوابة الفن والتراث',
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        if (!isEnglish)
                          IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.wood,
                            ),
                            onPressed: onClose,
                          )
                        else
                          const SizedBox(width: 8),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: AnimatedBuilder(
                      animation: ambience,
                      builder: (context, _) {
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: AppColors.wood.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: SwitchListTile(
                            value: ambience.enabled,
                            onChanged: (_) => ambience.toggle(),
                            secondary: Icon(
                              ambience.enabled
                                  ? Icons.volume_up_rounded
                                  : Icons.volume_off_rounded,
                              color: AppColors.wood,
                            ),
                            title: Text(
                              isEnglish ? 'Shababek' : 'شبابيك',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.separated(
                      itemCount: portalSections.length + 4 + 1,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      separatorBuilder: (_, __) => const SizedBox(height: 6),
                      itemBuilder: (context, index) {
                        // ── Contact Me item ─────────────────────────────
                        if (index == portalSections.length + 4) {
                          return _ContactMenuButton(
                            isEnglish: isEnglish,
                            onContactTap: onContactTap,
                          );
                        }

                        // ── Extra items: يوميات / حفلات / راديو / أخبار ─
                        if (index >= portalSections.length) {
                          final extraIndex = index - portalSections.length;
                          const arLabels = ['يوميات', 'حفلات', 'راديو', 'أخبار'];
                          const enLabels2 = ['Dailies', 'Concerts', 'Radio', 'News'];
                          const extraIcons = [
                            Icons.calendar_today_rounded,
                            Icons.event_rounded,
                            Icons.radio_rounded,
                            Icons.newspaper_rounded,
                          ];
                          return Container(
                            decoration: BoxDecoration(
                              color: AppColors.wood.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.wood.withValues(alpha: 0.15),
                              ),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                leading: Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: AppColors.wood.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    extraIcons[extraIndex],
                                    color: AppColors.wood,
                                  ),
                                ),
                                title: Text(
                                  isEnglish ? enLabels2[extraIndex] : arLabels[extraIndex],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.gold.withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: AppColors.gold.withValues(alpha: 0.6),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    isEnglish ? 'Soon' : 'قريباً',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.wood,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }

                        // ── Section items ───────────────────────────────
                        final section = portalSections[index];
                        final label =
                            isEnglish && index < _enLabels.length
                                ? _enLabels[index]
                                : section.title;
                        return Container(
                          decoration: BoxDecoration(
                            color: AppColors.wood.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.wood.withValues(alpha: 0.15),
                            ),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              leading: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.wood.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  section.icon,
                                  color: AppColors.wood,
                                ),
                              ),
                              title: Text(
                                label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              trailing: Icon(
                                isEnglish
                                    ? Icons.chevron_right_rounded
                                    : Icons.chevron_left_rounded,
                                color: AppColors.wood.withValues(alpha: 0.5),
                              ),
                              onTap: () => onSectionTap(index),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  const DevMasterFooter(
                    textColor: AppColors.wood,
                    color: AppColors.wood,
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Contact Me Button ────────────────────────────────────────────────────────
class _ContactMenuButton extends StatefulWidget {
  const _ContactMenuButton({
    required this.isEnglish,
    required this.onContactTap,
  });

  final bool isEnglish;
  final VoidCallback onContactTap;

  @override
  State<_ContactMenuButton> createState() => _ContactMenuButtonState();
}

class _ContactMenuButtonState extends State<_ContactMenuButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onContactTap,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFB71C1C), // Deep premium red
                  Color(0xFFE53935), // Vibrant red
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2 + 0.3 * _pulse.value),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE53935).withValues(alpha: 0.25 * _pulse.value),
                  blurRadius: 10,
                  spreadRadius: 1,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: child,
          );
        },
        child: Material(
          color: Colors.transparent,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            leading: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.chat_bubble_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                // Glowing green online indicator dot top-right
                Positioned(
                  top: -1,
                  right: -1,
                  child: AnimatedBuilder(
                    animation: _pulse,
                    builder: (_, __) => Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00E676), // Bright green
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00E676).withValues(alpha: 0.6 * _pulse.value),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                        border: Border.all(
                          color: const Color(0xFFB71C1C),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            title: Text(
              widget.isEnglish ? 'Contact Me' : 'تواصل معي',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 15,
                color: Colors.white,
              ),
            ),
            subtitle: Text(
              widget.isEnglish ? 'Chat 1-on-1 with The King' : 'شات خاص مع الكينج',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
            trailing: Icon(
              widget.isEnglish
                  ? Icons.chevron_right_rounded
                  : Icons.chevron_left_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

class _AudioVisualizer extends StatefulWidget {
  final bool isPlaying;

  const _AudioVisualizer({required this.isPlaying});

  @override
  State<_AudioVisualizer> createState() => _AudioVisualizerState();
}

class _AudioVisualizerState extends State<_AudioVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<double> _heights = [15, 25, 20, 30, 10];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _AudioVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(5, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            double value = 1.0;
            if (widget.isPlaying) {
              value =
                  (sin((_controller.value * 2 * pi) + (index * 0.8)) + 1) / 2;
            }
            return Container(
              width: 3,
              height: 5 + (value * _heights[index]),
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              decoration: BoxDecoration(
                color: AppColors.turquoise,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          },
        );
      }),
    );
  }
}
