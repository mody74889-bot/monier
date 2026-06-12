import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// خدمة تشغيل الأصوات
/// Audio Service for managing window sounds
class AudioService {
  static final AudioService _instance = AudioService._internal();
  late final AudioPlayer _audioPlayer;

  factory AudioService() {
    return _instance;
  }

  AudioService._internal() {
    _audioPlayer = AudioPlayer();
    // Initialize audio player with proper settings
    _initializeAudioPlayer();
  }

  Future<void> _initializeAudioPlayer() async {
    try {
      await _audioPlayer.setPlayerMode(PlayerMode.lowLatency);
    } catch (e) {
      debugPrint('Error initializing audio player: $e');
    }
  }

  /// تشغيل صوت فتح النافذة
  /// Play window open sound
  Future<void> playWindowOpen() async {
    try {
      // Stop any currently playing audio before playing new sound
      await _audioPlayer.stop();

      // حاول تشغيل الصوت الأول، وإن لم يكن متوفراً، حاول الصوت الثاني
      try {
        await _audioPlayer.play(
          AssetSource('audio/wood_open.mp3'),
          volume: 0.8,
        );
      } catch (_) {
        // صوت بديل إذا لم يكن الأول متوفراً
        await _audioPlayer.play(
          AssetSource('audio/nubian_ambience.wav'),
          volume: 0.3,
        );
      }
    } catch (e) {
      debugPrint('Error playing open sound: $e');
    }
  }

  /// تشغيل صوت إغلاق النافذة
  /// Play window close sound
  Future<void> playWindowClose() async {
    try {
      // Stop any currently playing audio before playing new sound
      await _audioPlayer.stop();

      // حاول تشغيل الصوت الأول، وإن لم يكن متوفراً، حاول الصوت الثاني
      try {
        await _audioPlayer.play(
          AssetSource('audio/wood_close.mp3'),
          volume: 0.8,
        );
      } catch (_) {
        // صوت بديل إذا لم يكن الأول متوفراً
        await _audioPlayer.play(
          AssetSource('audio/nubian_ambience.wav'),
          volume: 0.2,
        );
      }
    } catch (e) {
      debugPrint('Error playing close sound: $e');
    }
  }

  /// إيقاف التشغيل
  /// Stop audio playback
  Future<void> stop() async {
    await _audioPlayer.stop();
  }

  /// التخلص من الموارد
  /// Dispose resources
  Future<void> dispose() async {
    await _audioPlayer.dispose();
  }
}
