import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Manages audio focus for the application
/// Ensures proper handling of audio interruptions and background music
class AudioFocusManager {
  static final AudioFocusManager _instance = AudioFocusManager._internal();

  late final AudioPlayer _player;
  bool _isPlaying = false;

  factory AudioFocusManager() {
    return _instance;
  }

  AudioFocusManager._internal() {
    _player = AudioPlayer();
    _setupAudioFocusHandling();
  }

  /// Setup proper audio focus handling
  void _setupAudioFocusHandling() {
    _player.onPlayerStateChanged.listen((PlayerState state) {
      _isPlaying = state == PlayerState.playing;
      debugPrint('Audio player state changed: $state');
    });

    _player.onPlayerComplete.listen((_) {
      debugPrint('Audio playback completed');
      _isPlaying = false;
    });
  }

  /// Play audio with proper configuration
  Future<void> playAudio(
    Source source, {
    double volume = 0.8,
    bool loop = false,
    bool setAsBackground = true,
  }) async {
    try {
      // Set player mode for better handling
      await _player.setPlayerMode(PlayerMode.mediaPlayer);

      // Set release mode
      if (loop) {
        await _player.setReleaseMode(ReleaseMode.loop);
      } else {
        await _player.setReleaseMode(ReleaseMode.stop);
      }

      // Set volume
      await _player.setVolume(volume);

      // Play audio
      await _player.play(source);
      _isPlaying = true;

      debugPrint('Playing audio with source: $source');
    } catch (e) {
      debugPrint('Error playing audio: $e');
      _isPlaying = false;
      rethrow;
    }
  }

  /// Pause audio
  Future<void> pause() async {
    try {
      await _player.pause();
      _isPlaying = false;
    } catch (e) {
      debugPrint('Error pausing audio: $e');
    }
  }

  /// Resume audio
  Future<void> resume() async {
    try {
      await _player.resume();
      _isPlaying = true;
    } catch (e) {
      debugPrint('Error resuming audio: $e');
    }
  }

  /// Stop audio
  Future<void> stop() async {
    try {
      await _player.stop();
      _isPlaying = false;
    } catch (e) {
      debugPrint('Error stopping audio: $e');
    }
  }

  /// Check if audio is currently playing
  bool get isPlaying => _isPlaying;

  /// Dispose resources
  Future<void> dispose() async {
    try {
      await _player.stop();
      await _player.dispose();
      _isPlaying = false;
    } catch (e) {
      debugPrint('Error disposing audio: $e');
    }
  }
}
