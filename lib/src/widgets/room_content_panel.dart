import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/section.dart';
import '../screens/song_lyrics_screen.dart';
import '../screens/album_songs_screen.dart';
import '../theme/app_theme.dart';
import 'cached_art_image.dart';

class RoomContentPanel extends StatelessWidget {
  const RoomContentPanel({super.key, required this.section, this.isEnglish = false});

  final PortalSection section;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.cream.withValues(alpha: .92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.wood.withValues(alpha: .45)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .38),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: section.items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(section.icon, color: AppColors.wood, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      isEnglish ? 'No content found' : 'لا توجد محتويات بعد',
                      style: TextStyle(color: AppColors.wood, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(10),
              itemCount: section.items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _RoomItemAnimated(
                item: section.items[index],
                index: index,
                sectionId: section.id,
                isEnglish: isEnglish,
              ),
            ),
    );
  }
}

// ─── Animated wrapper ─────────────────────────────────────────────────────────
class _RoomItemAnimated extends StatefulWidget {
  const _RoomItemAnimated({
    required this.item,
    required this.index,
    required this.sectionId,
    this.isEnglish = false,
  });

  final SectionItem item;
  final int index;
  final String sectionId;
  final bool isEnglish;

  @override
  State<_RoomItemAnimated> createState() => _RoomItemAnimatedState();
}

class _RoomItemAnimatedState extends State<_RoomItemAnimated>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _slide = Tween<Offset>(
      begin: Offset(widget.isEnglish ? -0.3 : 0.3 + (widget.index * 0.05), 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: widget.index * 80), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slide,
      child: FadeTransition(
        opacity: _fade,
        child: _RoomItem(item: widget.item, sectionId: widget.sectionId, isEnglish: widget.isEnglish),
      ),
    );
  }
}

// ─── Room Item ────────────────────────────────────────────────────────────────
class _RoomItem extends StatefulWidget {
  const _RoomItem({required this.item, required this.sectionId, this.isEnglish = false});
  final SectionItem item;
  final String sectionId;
  final bool isEnglish;

  @override
  State<_RoomItem> createState() => _RoomItemState();
}

class _RoomItemState extends State<_RoomItem> {
  bool _pressed = false;

  Future<void> _openYoutube(SectionItem item) async {
    String url = item.youtubeUrl ?? '';
    if (url.contains('dQw4w9WgXcQ') || url.isEmpty) {
      final query = Uri.encodeComponent('محمد منير ${item.displayTitle(widget.isEnglish)}');
      url = 'https://www.youtube.com/results?search_query=$query';
    }
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(widget.isEnglish ? 'Could not open YouTube' : 'تعذر فتح يوتيوب')));
      }
    }
  }

  void _onTap() {
    switch (widget.sectionId) {
      case 'albums':
        // فتح شاشة أغاني الألبوم
        Navigator.of(context).push(_fadeRoute(AlbumSongsScreen(albumItem: widget.item, isEnglish: widget.isEnglish)));
        break;

      case 'singles':
        // فتح شاشة الكلمات
        Navigator.of(context).push(_fadeRoute(SongLyricsScreen(item: widget.item, isEnglish: widget.isEnglish)));
        break;

      case 'clips':
      case 'interviews':
        // فتح يوتيوب مباشرة
        _openYoutube(widget.item);
        break;

      case 'biography':
        // فتح شاشة محتوى نصي (السيرة) - بدون أزرار شرح/يوتيوب/نسخ
        Navigator.of(context).push(_fadeRoute(SongLyricsScreen(item: widget.item, isEnglish: widget.isEnglish, isBiography: true)));
        break;

      case 'photos':
        // فتح الصورة بشكل كامل
        if (widget.item.thumbnailUrl.isNotEmpty) {
          _showPhotoDialog(context, widget.item);
        }
        break;

      default:
        Navigator.of(context).push(_fadeRoute(SongLyricsScreen(item: widget.item, isEnglish: widget.isEnglish)));
    }
  }

  PageRouteBuilder<void> _fadeRoute(Widget screen) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 500),
      reverseTransitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (_, animation, __) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: screen,
      ),
    );
  }

  void _showPhotoDialog(BuildContext context, SectionItem item) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            InteractiveViewer(
              child: item.thumbnailUrl.startsWith('http')
                  ? Image.network(item.thumbnailUrl, fit: BoxFit.contain)
                  : Image.asset(item.thumbnailUrl, fit: BoxFit.contain),
            ),
            Positioned(
              top: 8, right: 8,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            if (item.displayTitle(widget.isEnglish).isNotEmpty)
              Positioned(
                bottom: 0, left: 0, right: 0,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Colors.black87],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: widget.isEnglish ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                    children: [
                      Text(
                        item.displayTitle(widget.isEnglish),
                        textAlign: widget.isEnglish ? TextAlign.left : TextAlign.right,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      if (item.displaySubtitle(widget.isEnglish).isNotEmpty)
                        Text(
                          item.displaySubtitle(widget.isEnglish),
                          textAlign: widget.isEnglish ? TextAlign.left : TextAlign.right,
                          style: const TextStyle(color: AppColors.gold, fontSize: 12),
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

  @override
  Widget build(BuildContext context) {
    final hasYoutube = widget.sectionId == 'clips' || widget.sectionId == 'interviews';
    final isPhoto = widget.sectionId == 'photos';

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        _onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _pressed
                ? Colors.white.withValues(alpha: .95)
                : Colors.white.withValues(alpha: .78),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _pressed
                  ? AppColors.wood.withValues(alpha: .45)
                  : AppColors.wood.withValues(alpha: .18),
            ),
            boxShadow: _pressed
                ? [BoxShadow(color: AppColors.wood.withValues(alpha: .15), blurRadius: 8, offset: const Offset(0, 3))]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              textDirection: widget.isEnglish ? TextDirection.ltr : TextDirection.rtl,
              children: [
                // Thumbnail
                if (widget.sectionId != 'biography') ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: SizedBox.square(
                      dimension: 52,
                      child: _buildThumb(),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: widget.isEnglish ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                    children: [
                      Text(
                        widget.item.displayTitle(widget.isEnglish),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: widget.isEnglish ? TextAlign.left : TextAlign.right,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                          height: 1.15,
                        ),
                      ),
                      if (widget.item.displaySubtitle(widget.isEnglish).isNotEmpty)
                        Text(
                          widget.item.year.isNotEmpty
                              ? '${widget.item.displaySubtitle(widget.isEnglish)}  •  ${widget.item.year}'
                              : widget.item.displaySubtitle(widget.isEnglish),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: widget.isEnglish ? TextAlign.left : TextAlign.right,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.wood),
                        )
                      else if (widget.item.year.isNotEmpty)
                        Text(
                          widget.item.year,
                          textAlign: widget.isEnglish ? TextAlign.left : TextAlign.right,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.wood),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Duration / indicator
                if (!hasYoutube && !isPhoto && widget.item.duration.isNotEmpty)
                  Text(
                    widget.item.duration,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.wood),
                  ),
                if (hasYoutube && widget.item.youtubeUrl != null)
                  const Icon(Icons.play_circle_rounded, color: Color(0xFFFF0000), size: 22),
                if (isPhoto)
                  Icon(Icons.zoom_in_rounded, color: AppColors.wood, size: 20),
                const SizedBox(width: 6),
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.wood.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(
                    widget.isEnglish ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                    color: AppColors.wood,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumb() {
    final url = widget.item.thumbnailUrl;
    if (url.isEmpty) {
      return Container(
        color: AppColors.wood.withValues(alpha: .12),
        child: Icon(widget.item.icon, color: AppColors.wood, size: 24),
      );
    }
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: AppColors.wood.withValues(alpha: .2),
          child: Icon(widget.item.icon, color: AppColors.wood, size: 24),
        ),
      );
    }
    return CachedArtImage(url: url);
  }
}
