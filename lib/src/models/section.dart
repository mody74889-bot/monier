import 'package:flutter/material.dart';

// ─── Section Item ─────────────────────────────────────────────────────────────
class SectionItem {
  const SectionItem({
    required this.title,
    required this.subtitle,
    required this.year,
    required this.duration,
    required this.icon,
    required this.thumbnailUrl,
    this.youtubeUrl,
    this.lyrics,
    this.meaning,
    this.id,
    this.trackNumber,
    this.titleEn,
    this.subtitleEn,
  });

  final int? id;
  final String title;
  final String subtitle;
  final String year;
  final String duration;
  final IconData icon;
  final String thumbnailUrl;
  final String? youtubeUrl;
  final String? lyrics;
  final String? meaning;
  final int? trackNumber;
  final String? titleEn;
  final String? subtitleEn;

  String displayTitle(bool isEnglish) {
    if (isEnglish && titleEn != null && titleEn!.isNotEmpty) {
      return titleEn!;
    }
    return title;
  }

  String displaySubtitle(bool isEnglish) {
    if (isEnglish && subtitleEn != null && subtitleEn!.isNotEmpty) {
      return subtitleEn!;
    }
    return subtitle;
  }

  factory SectionItem.fromAlbumSongJson(Map<String, dynamic> json, String albumThumb) {
    return SectionItem(
      id: json['id'],
      title: json['title'] ?? '',
      subtitle: '',
      year: '',
      duration: json['duration'] ?? '',
      icon: Icons.music_note_rounded,
      thumbnailUrl: albumThumb,
      youtubeUrl: json['youtube_url'],
      lyrics: json['lyrics'],
      meaning: json['meaning'],
      trackNumber: json['track_number'],
    );
  }

  factory SectionItem.fromSongJson(Map<String, dynamic> json) {
    return SectionItem(
      id: json['id'],
      title: json['title'] ?? '',
      subtitle: json['artist'] ?? 'محمد منير',
      year: json['year'] ?? json['release_date'] ?? '',
      duration: json['duration'] ?? '',
      icon: Icons.music_note_rounded,
      thumbnailUrl: json['cover_image'] ?? '',
      youtubeUrl: json['youtube_url'],
      lyrics: json['lyrics'],
      meaning: json['meaning'],
    );
  }

  factory SectionItem.fromPhotoJson(Map<String, dynamic> json) {
    return SectionItem(
      id: json['id'],
      title: json['title'] ?? 'بدون عنوان',
      subtitle: json['occasion'] ?? '',
      year: json['year'] ?? json['date_taken'] ?? '',
      duration: '',
      icon: Icons.photo_rounded,
      thumbnailUrl: json['image_url'] ?? '',
    );
  }

  factory SectionItem.fromInterviewJson(Map<String, dynamic> json) {
    return SectionItem(
      id: json['id'],
      title: json['title'] ?? '',
      subtitle: json['guest_name'] ?? '',
      year: json['year'] ?? json['date'] ?? '',
      duration: json['duration'] ?? '',
      icon: Icons.mic_rounded,
      thumbnailUrl: '',
      youtubeUrl: json['youtube_url'] ?? json['video_url'],
      lyrics: json['transcript'],
    );
  }

  factory SectionItem.fromBiographyJson(Map<String, dynamic> json) {
    return SectionItem(
      id: json['id'],
      title: json['title'] ?? '',
      subtitle: json['life_stage'] ?? '',
      year: '${json['year_from'] ?? ''} – ${json['year_to'] ?? 'الآن'}',
      duration: 'التفاصيل',
      icon: Icons.info_outline_rounded,
      thumbnailUrl: json['image_url'] ?? '',
      lyrics: json['content'],
    );
  }

  factory SectionItem.fromClipJson(Map<String, dynamic> json) {
    return SectionItem(
      id: json['id'],
      title: json['title'] ?? '',
      subtitle: json['description'] ?? '',
      year: json['year'] ?? json['release_date'] ?? '',
      duration: json['duration'] ?? '',
      icon: Icons.play_circle_fill_rounded,
      thumbnailUrl: json['thumbnail'] ?? '',
      youtubeUrl: json['youtube_url'] ?? json['video_url'],
    );
  }
}

// ─── Portal Section ───────────────────────────────────────────────────────────
class PortalSection {
  const PortalSection({
    required this.id,
    required this.title,
    required this.shortLabel,
    required this.icon,
    required this.coverUrl,
    required this.roomUrl,
    required this.roomTint,
    required this.items,
    this.titleEn,
    this.shortLabelEn,
  });

  final String id;
  final String title;
  final String shortLabel;
  final IconData icon;
  final String coverUrl;
  final String roomUrl;
  final Color roomTint;
  final List<SectionItem> items;
  final String? titleEn;
  final String? shortLabelEn;

  String displayTitle(bool isEnglish) {
    if (isEnglish && titleEn != null && titleEn!.isNotEmpty) {
      return titleEn!;
    }
    return title;
  }

  String displayShortLabel(bool isEnglish) {
    if (isEnglish && shortLabelEn != null && shortLabelEn!.isNotEmpty) {
      return shortLabelEn!;
    }
    return shortLabel;
  }

  PortalSection copyWith({List<SectionItem>? items}) {
    return PortalSection(
      id: id,
      title: title,
      shortLabel: shortLabel,
      icon: icon,
      coverUrl: coverUrl,
      roomUrl: roomUrl,
      roomTint: roomTint,
      items: items ?? this.items,
      titleEn: titleEn,
      shortLabelEn: shortLabelEn,
    );
  }
}

// ─── Album ────────────────────────────────────────────────────────────────────
class Album {
  const Album({
    required this.id,
    required this.title,
    required this.year,
    required this.coverImage,
    this.description,
    this.youtubeUrl,
    this.songs = const [],
  });

  final int id;
  final String title;
  final String year;
  final String coverImage;
  final String? description;
  final String? youtubeUrl;
  final List<SectionItem> songs;

  factory Album.fromJson(Map<String, dynamic> json) {
    final cover = json['cover_image'] ?? '';
    return Album(
      id: json['id'],
      title: json['title'] ?? '',
      year: json['year'] ?? json['release_date'] ?? '',
      coverImage: cover,
      description: json['description'],
      youtubeUrl: json['youtube_url'],
      songs: (json['songs'] as List<dynamic>? ?? [])
          .map((s) => SectionItem.fromAlbumSongJson(s, cover))
          .toList(),
    );
  }
}
