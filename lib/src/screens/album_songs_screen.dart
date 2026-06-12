import 'package:flutter/material.dart';
import '../models/section.dart';
import '../theme/app_theme.dart';
import '../widgets/nubian_motifs.dart';
import '../widgets/devmaster_footer.dart';
import '../services/api_service.dart';
import 'song_lyrics_screen.dart';

class AlbumSongsScreen extends StatefulWidget {
  const AlbumSongsScreen({super.key, required this.albumItem, this.isEnglish = false});

  final SectionItem albumItem;
  final bool isEnglish;

  @override
  State<AlbumSongsScreen> createState() => _AlbumSongsScreenState();
}

class _AlbumSongsScreenState extends State<AlbumSongsScreen> {
  List<SectionItem> _songs = [];
  bool _loading = true;

  // Fallback hardcoded songs
  static const Map<String, List<String>> _fallback = {
    'علموني عنيكي': ['علموني عنيكي','يا عذاي','الرزق على الله','قول للغريب','يا صبية','أمانة يا بحر'],
    'بنتولد': ['بنتولد','سهيرة لالاي','سيا سيا','ع المدينة','نعناع الجنينة'],
    'شبابيك': ['شبابيك','الليلة يا سمرة','شجر الليمون','كريشندة','يا زماني','الكون كله بيدور'],
    'أتكلمي': ['أتكلمي','طريق','حواديت','يا بلدنا','قمر صيفي','من غير ما تتكلمي'],
    'الملك هو الملك': ['السبوع', 'الله يا دايم', 'تك تك', 'حادي يا بادي', 'شرم برم', 'طفوا النور', 'طنوش', 'عطشان يا صبايا', 'علي عليوه', 'موال الصبر', 'يامه مويل الهوا'],
    'بريء': ['بريء','يا ليل يا عين','عيون','خايف','غريبة'],
    'وسط الدايرة': ['وسط الدايرة','صفحة وطويتها','حكايتي','يا مراكبي','قلبي ما يشبهنيش'],
    'مقدرش': ['بندهك', 'يا نورس يا أبيض', 'مين ياخد قلبي', 'يا حبيبة', 'عمر الزمن', 'الورد كان شوك', 'فين السعادة', 'شدوا الستارة', 'مقدرش', 'أيام زمان'],
    'شوكولاتة': ['شوكولاتة','برة الشبابيك','كل الحاجات','غزال','مرمر'],
    'يا إسكندرية': ['يا إسكندرية','لو كان فرضاً','حبيبتي','يا أسمراني','بلاد طيبة'],
    'مشوار': ['افتح عيونك', 'اتكلمي', 'قول للغريب', 'يا مراكبي', 'شجر الليمون', 'علموني عنيكي', 'يا أماه', 'سهيرة ليالي', 'الليلة يا سمرة', 'عروسة النيل', 'أمانة يا بحر', 'الرزق على الله'],
    'افتح قلبك': ['افتح قلبك','لو بطلنا نحلم','ع الرملة','يا بني آدم','حواديت'],
    'الطول واللون والحرية': ['الطول واللون والحرية', 'تعلالي', 'جدو', 'سحر المغنى', 'صغير السن', 'عصفور', 'نانا', 'هيه'],
    'أسامينا': ['أسامينا','لما النسيم','سنين','قلبي مساكن شعبية','هيلا'],
    'ممكن': ['أجمل حكاية', 'الليلة ديه', 'برج حمام', 'حواديت', 'شتا', 'ممكن', 'نظرة واحدة', 'يا بنت ياللي'],
    'من أول لمسة': ['من أول لمسة','ليلى','يا لالي','قلب الوطن','غزال'],
    'المصير': ['علي صوتك', 'جمر الهوى', 'يا عشاق الحياة', 'حدوتة مصرية', 'حكمت الأقدار'],
    'الفرحة': ['الفرحة','سيا سيا','عيني','بحبك','نجوم الليل'],
    'في عشق البنات': ['في عشق البنات','أنا بعشق البحر','طلب السماح','هون يا ليل','ربك لما يريد'],
    'فى عشق البنات': ['فى عشق البنات','أنا بعشق البحر','طلب السماح','هون يا ليل','ربك لما يريد'],
    'أنا قلبي مساكن شعبية': ['أنا قلبي مساكن شعبية','سو يا سو','حارة السقايين','جنينة','إقرار'],
    'الأرض والسلام': ['الأرض والسلام','مدد يا رسول الله','إفرح بالخير','صلي على النبي','وطن'],
    'أحمر شفايف': ['إقرار', 'بنات', 'أحمر شفايف', 'بحر الحياة', 'آه يا أسمراني', 'شمندورة', 'حرية', 'حبيبي لولا السهر', 'إبكي', 'حنينة'],
    'حبيبتي': ['حبيبتي','لسه العيون بتخاف','يا لالي','دنيا','صوتك'],
    'إمبارح كان عمري عشرين': ['إمبارح كان عمري عشرين','ضلي شباكك','حارة السقايين','قلبي ما يشبهنيش','يا لالي'],
    'طعم البيوت': ['طعم البيوت','تحت الياسمينة','كان فاضل','لو كان فرضاً','مش محتاج'],
    'يا أهل العرب والطرب': ['يا أهل العرب والطرب','يا رمان','البلياتشو','حارة السقايين','قلبي ما يشبهنيش'],
    'الروح للروح بتحن': ['الروح للروح بتحن', 'عاجبني فيك', 'يا للالي', 'أهل الدرب'],
    'وطن': ['وطن', 'طاق طاقية', 'لو باقي في عمري', 'روح', 'ابعد يا حزن'],
    'انا رايق': ['انا رايق', 'كل حاجة بخير', 'عيني عليك', 'يا نجمة'],
    'باب الجمال': ['باب الجمال', 'يا سلام', 'بسمة وحنية', 'روح الأصل'],
  };

  @override
  void initState() {
    super.initState();
    _loadSongs();
  }

  Future<void> _loadSongs() async {
    // لو الـ albumItem عنده id جاي من الـ API، جيب الأغاني منه
    if (widget.albumItem.id != null) {
      final apiSongs = await ApiService.getAlbumSongs(widget.albumItem.id!);
      if (mounted && apiSongs.isNotEmpty) {
        setState(() { _songs = apiSongs; _loading = false; });
        return;
      }
    }
    // Fallback للبيانات الـ hardcoded
    final fallbackTitles = _fallback[widget.albumItem.title] ?? _fallback[widget.albumItem.displayTitle(false)] ?? [widget.albumItem.title];
    setState(() {
      _songs = fallbackTitles.asMap().entries.map((e) => SectionItem(
        title: e.value,
        subtitle: widget.isEnglish ? 'Album ${widget.albumItem.displayTitle(true)}' : 'ألبوم ${widget.albumItem.displayTitle(false)}',
        year: widget.albumItem.year,
        duration: '',
        icon: Icons.music_note_rounded,
        thumbnailUrl: widget.albumItem.thumbnailUrl,
      )).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          const Positioned(top: 0, left: 0, right: 0, child: MotifStrip(height: 22)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  // Title bar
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
                  const SizedBox(height: 12),
                  // Album header card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.cream.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.wood.withValues(alpha: 0.45)),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 8))],
                    ),
                    child: Row(
                      textDirection: widget.isEnglish ? TextDirection.ltr : TextDirection.rtl,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox.square(
                            dimension: 70,
                            child: widget.albumItem.thumbnailUrl.startsWith('assets/')
                                ? Image.asset(
                                    widget.albumItem.thumbnailUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: AppColors.wood,
                                      child: const Icon(Icons.album_rounded, color: AppColors.gold, size: 36),
                                    ),
                                  )
                                : (widget.albumItem.thumbnailUrl.startsWith('http')
                                    ? Image.network(widget.albumItem.thumbnailUrl, fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(color: AppColors.wood, child: const Icon(Icons.album_rounded, color: AppColors.gold, size: 36)))
                                    : Container(color: AppColors.wood, child: const Icon(Icons.album_rounded, color: AppColors.gold, size: 36))),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: widget.isEnglish ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                            children: [
                              Text(widget.albumItem.displayTitle(widget.isEnglish), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.ink)),
                              const SizedBox(height: 4),
                              Text(
                                widget.albumItem.year.isNotEmpty
                                    ? (widget.isEnglish ? 'Album released in ${widget.albumItem.year}' : 'ألبوم صدر عام ${widget.albumItem.year}')
                                    : (widget.isEnglish ? 'Mohamed Mounir Album' : 'ألبوم محمد منير'),
                                style: const TextStyle(fontSize: 12, color: AppColors.wood, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        if (_loading)
                          const SizedBox(
                            width: 18, height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Songs list header
                  Align(
                    alignment: widget.isEnglish ? Alignment.centerLeft : Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 4.0, left: 4.0),
                      child: Text(
                        widget.isEnglish ? 'Album Songs' : 'أغاني الألبوم',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.cream,
                          fontWeight: FontWeight.w900,
                          shadows: const [Shadow(color: Colors.black, blurRadius: 10)],
                        ),
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 480,
                      maxHeight: MediaQuery.sizeOf(context).height * 0.52,
                    ),
                    child: _loading
                        ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
                        : ListView.separated(
                            shrinkWrap: true,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 12),
                            itemCount: _songs.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (context, index) => _SongRow(
                              song: _songs[index],
                              index: index,
                              isEnglish: widget.isEnglish,
                            ),
                          ),
                  ),
                  const SizedBox(height: 8),
                  const DevMasterFooter(textColor: Colors.white, color: AppColors.gold),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Song Row ─────────────────────────────────────────────────────────────────
class _SongRow extends StatefulWidget {
  const _SongRow({required this.song, required this.index, this.isEnglish = false});
  final SectionItem song;
  final int index;
  final bool isEnglish;

  @override
  State<_SongRow> createState() => _SongRowState();
}

class _SongRowState extends State<_SongRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        Navigator.of(context).push(PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 500),
          reverseTransitionDuration: const Duration(milliseconds: 350),
          pageBuilder: (_, animation, __) => FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: SongLyricsScreen(item: widget.song, isEnglish: widget.isEnglish),
          ),
        ));
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _pressed ? Colors.white.withValues(alpha: 0.95) : Colors.white.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _pressed ? AppColors.wood.withValues(alpha: 0.45) : AppColors.wood.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            textDirection: widget.isEnglish ? TextDirection.ltr : TextDirection.rtl,
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: AppColors.wood.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${widget.song.trackNumber ?? widget.index + 1}',
                    style: const TextStyle(color: AppColors.wood, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: widget.isEnglish ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                  children: [
                    Text(
                      widget.song.title,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.ink),
                    ),
                    Row(
                      mainAxisAlignment: widget.isEnglish ? MainAxisAlignment.start : MainAxisAlignment.end,
                      children: [
                        Text(widget.isEnglish ? 'Mohamed Mounir' : 'محمد منير', style: TextStyle(fontSize: 11, color: AppColors.wood.withValues(alpha: 0.7))),
                        if (widget.song.lyrics != null && widget.song.lyrics!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.lyrics_rounded, size: 12, color: AppColors.gold),
                        ],
                        if (widget.song.youtubeUrl != null && widget.song.youtubeUrl!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.play_circle_rounded, size: 12, color: Color(0xFFFF0000)),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (widget.song.duration.isNotEmpty)
                Text(widget.song.duration, style: TextStyle(fontSize: 11, color: AppColors.wood.withValues(alpha: 0.7))),
              const SizedBox(width: 8),
              Icon(
                widget.isEnglish ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                color: AppColors.wood.withValues(alpha: 0.6),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
