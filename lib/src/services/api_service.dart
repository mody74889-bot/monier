import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/section.dart';

class ApiService {
  // ── غيّر هذا الـ URL لما تشغل الباك اند على سيرفر حقيقي ──
  static const String baseUrl = 'http://10.0.2.2:8000/api';
  // للموبايل الحقيقي استخدم IP السيرفر مثل: 'http://192.168.1.x:8000/api'

  static final _client = http.Client();

  static Future<List<Album>> getAlbums() async {
    try {
      final res = await _client
          .get(Uri.parse('$baseUrl/albums?limit=100'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((j) => Album.fromJson(j)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<List<SectionItem>> getAlbumSongs(int albumId) async {
    try {
      final res = await _client
          .get(Uri.parse('$baseUrl/albums/$albumId/songs'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((j) => SectionItem.fromAlbumSongJson(j, '')).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<List<SectionItem>> getPhotos() async {
    try {
      final res = await _client
          .get(Uri.parse('$baseUrl/photos?limit=100'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((j) => SectionItem.fromPhotoJson(j)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<List<SectionItem>> getInterviews() async {
    try {
      final res = await _client
          .get(Uri.parse('$baseUrl/interviews?limit=100'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((j) => SectionItem.fromInterviewJson(j)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<List<SectionItem>> getBiography() async {
    try {
      final res = await _client
          .get(Uri.parse('$baseUrl/biography?limit=100'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((j) => SectionItem.fromBiographyJson(j)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<List<SectionItem>> getSongs() async {
    try {
      final res = await _client
          .get(Uri.parse('$baseUrl/songs?limit=100'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((j) => SectionItem.fromSongJson(j)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<List<SectionItem>> getClips() async {
    try {
      final res = await _client
          .get(Uri.parse('$baseUrl/clips?limit=100'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((j) => SectionItem.fromClipJson(j)).toList();
      }
    } catch (_) {}
    return [];
  }

  /// جلب كل أغاني الألبوم بمعرفه (مع الكلمات والمعاني)
  static Future<List<SectionItem>> getItemsForSection(
      String sectionId, {int? albumId, String? albumThumb}) async {
    switch (sectionId) {
      case 'albums':    return getAlbums().then((a) => a.map((al) => SectionItem(
            id: al.id,
            title: al.title,
            subtitle: 'ألبوم ${al.year}',
            year: al.year,
            duration: '',
            icon: Icons.album_rounded,
            thumbnailUrl: al.coverImage,
            youtubeUrl: al.youtubeUrl,
          )).toList());
      case 'photos':    return getPhotos();
      case 'interviews':return getInterviews();
      case 'biography': return getBiography();
      case 'singles':   return getSongs();
      case 'clips':     return getClips();
      default:          return [];
    }
  }
}
