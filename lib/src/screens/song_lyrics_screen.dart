import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/section.dart';
import '../theme/app_theme.dart';
import '../widgets/nubian_motifs.dart';
import '../widgets/devmaster_footer.dart';

/// شاشة موحدة تعرض: كلمات الأغنية / نص السيرة / محتوى اللقاء
/// مع دعم رابط يوتيوب وشرح المعاني.
class SongLyricsScreen extends StatefulWidget {
  const SongLyricsScreen({super.key, required this.item, this.isEnglish = false, this.isBiography = false});

  final SectionItem item;
  final bool isEnglish;
  final bool isBiography;

  @override
  State<SongLyricsScreen> createState() => _SongLyricsScreenState();
}

class _SongLyricsScreenState extends State<SongLyricsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  bool _showMeaning = false;

  // ── محتوى يأتي من الـ API عبر SectionItem ──
  String get _lyrics {
    if (widget.item.lyrics != null && widget.item.lyrics!.isNotEmpty) {
      return widget.item.lyrics!;
    }
    return _defaultLyrics;
  }

  String get _meaning {
    if (widget.item.meaning != null && widget.item.meaning!.isNotEmpty) {
      return widget.item.meaning!;
    }
    return _defaultMeaning;
  }

  bool get _hasMeaning =>
      widget.item.meaning != null && widget.item.meaning!.isNotEmpty;

  String get _youtubeUrl {
    if (widget.item.youtubeUrl != null &&
        widget.item.youtubeUrl!.isNotEmpty &&
        !widget.item.youtubeUrl!.contains('dQw4w9WgXcQ')) {
      return widget.item.youtubeUrl!;
    }
    final query = Uri.encodeComponent('محمد منير ${widget.item.displayTitle(widget.isEnglish)}');
    return 'https://www.youtube.com/results?search_query=$query';
  }

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
      ..forward();
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _openYoutube() async {
    final uri = Uri.parse(_youtubeUrl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تعذر فتح يوتيوب')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0e0905),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/section_room_background.jpeg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withValues(alpha: 0.65)),
          ),
          const Positioned(
            top: 0, left: 0, right: 0,
            child: MotifStrip(height: 20),
          ),
          SafeArea(
            child: FadeTransition(
              opacity: _fade,
              child: Column(
                children: [
                  // ── Title bar ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                    child: Row(
                      textDirection: widget.isEnglish ? TextDirection.ltr : TextDirection.rtl,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(
                            widget.isEnglish ? Icons.arrow_back_ios_new_rounded : Icons.arrow_back_ios_rounded,
                            color: AppColors.gold,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: widget.isEnglish ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                            children: [
                              Text(
                                widget.item.displayTitle(widget.isEnglish),
                                textAlign: widget.isEnglish ? TextAlign.left : TextAlign.right,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.gold,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                widget.item.year.isNotEmpty
                                    ? (widget.isEnglish ? 'Mohamed Mounir • ${widget.item.year}' : 'محمد منير • ${widget.item.year}')
                                    : (widget.isEnglish ? 'Mohamed Mounir' : 'محمد منير'),
                                textAlign: widget.isEnglish ? TextAlign.left : TextAlign.right,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Thumbnail
                        if (!widget.isBiography) ...[
                          const SizedBox(width: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _buildThumb(),
                          ),
                        ],
                      ],
                    ),
                  ),

                  Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    color: AppColors.gold.withValues(alpha: 0.3),
                  ),

                  // ── Content ──
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: _showMeaning
                          ? _ContentView(
                              key: const ValueKey('meaning'),
                              text: _meaning,
                              isMeaning: true,
                              isEnglish: widget.isEnglish,
                            )
                          : _ContentView(
                              key: const ValueKey('lyrics'),
                              text: _lyrics,
                              isMeaning: false,
                              isEnglish: widget.isEnglish,
                            ),
                    ),
                  ),

                  // ── Bottom actions ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      children: [
                        if (!widget.isBiography) ...[
                          Row(
                            children: [
                              if (_hasMeaning)
                                Expanded(
                                  child: _ActionBtn(
                                    icon: Icons.lyrics_rounded,
                                    label: _showMeaning
                                        ? (widget.isEnglish ? 'Lyrics' : 'الكلمات')
                                        : (widget.isEnglish ? 'Explanation' : 'شرح المعاني'),
                                    color: AppColors.wood,
                                    onTap: () => setState(() => _showMeaning = !_showMeaning),
                                  ),
                                ),
                              if (_hasMeaning) const SizedBox(width: 10),
                              Expanded(
                                child: _ActionBtn(
                                  icon: Icons.play_circle_rounded,
                                  label: widget.isEnglish ? 'Open on YouTube' : 'افتح في يوتيوب',
                                  color: const Color(0xff0d6b80),
                                  onTap: _openYoutube,
                                ),
                              ),
                            ],
                          ),
                          if (_lyrics != _defaultLyrics) ...[
                            const SizedBox(height: 8),
                            _ActionBtn(
                              icon: Icons.copy_rounded,
                              label: widget.isEnglish ? 'Copy Content' : 'نسخ الكلمات',
                              color: const Color(0xff3a2e1a),
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: _lyrics));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(widget.isEnglish ? 'Copied to clipboard' : 'تم نسخ الكلمات'),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                            ),
                          ],
                          const SizedBox(height: 8),
                        ],
                        const DevMasterFooter(
                          textColor: Colors.white,
                          color: AppColors.gold,
                        ),
                      ],
                    ),
                  ),
                  const MotifStrip(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumb() {
    final url = widget.item.thumbnailUrl;
    if (url.startsWith('assets/')) {
      return Image.asset(url, width: 52, height: 52, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholderThumb());
    }
    if (url.startsWith('http')) {
      return Image.network(url, width: 52, height: 52, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholderThumb());
    }
    return _placeholderThumb();
  }

  Widget _placeholderThumb() => Container(
        width: 52, height: 52,
        color: AppColors.wood,
        child: const Icon(Icons.album_rounded, color: AppColors.gold),
      );
}

// ─── Content View ─────────────────────────────────────────────────────────────
class _ContentView extends StatelessWidget {
  const _ContentView({super.key, required this.text, required this.isMeaning, required this.isEnglish});
  final String text;
  final bool isMeaning;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final textDir = isEnglish ? TextDirection.ltr : TextDirection.rtl;
    final align = isEnglish ? TextAlign.left : TextAlign.right;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: isMeaning
          ? Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.25)),
              ),
              child: Directionality(
                textDirection: textDir,
                child: Column(
                  crossAxisAlignment: isEnglish ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded, color: AppColors.gold, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          isEnglish ? 'Song Meaning Explanation' : 'شرح معاني الأغنية',
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      text,
                      textAlign: align,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 15,
                        height: 2.0,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Directionality(
              textDirection: textDir,
              child: Text(
                text,
                textAlign: align,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  height: 2.1,
                  letterSpacing: 0.3,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
    );
  }
}

// ─── Action Button ────────────────────────────────────────────────────────────
class _ActionBtn extends StatelessWidget {
  const _ActionBtn({required this.icon, required this.label, required this.color, required this.onTap});
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Default content ──────────────────────────────────────────────────────────
const _defaultLyrics = '''
♪ الكلمات غير متاحة حالياً ♪

يمكنك البحث عن الأغنية
على يوتيوب للاستماع إليها

محمد منير • الكينج
''';

const _defaultMeaning = '''
هذه الأغنية من أعمال محمد منير الفنية الرائعة.

تعكس كلماتها عمق التجربة الإنسانية وتمزج بين الروح النوبية والموسيقى العربية الأصيلة.

محمد منير فنان استطاع أن يجمع بين الأصالة والمعاصرة في تجربة موسيقية فريدة من نوعها.
''';
