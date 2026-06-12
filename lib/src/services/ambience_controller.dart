import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AmbienceController extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  bool _enabled = true;
  bool _ready = false;

  bool get enabled => _enabled;

  Future<void> start() async {
    if (_ready) return;
    _ready = true;

    try {
      // Configure audio player for proper Android audio focus handling
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.setVolume(0.75);

      // Use mediaPlayer mode for long audio files (songs)
      await _player.setPlayerMode(PlayerMode.mediaPlayer);

      await _player.play(AssetSource('audio/Shababek.mp3'));
    } catch (e) {
      debugPrint('Error starting ambience: $e');
      _enabled = false;
      notifyListeners();
    }
  }

  Future<void> toggle() async {
    _enabled = !_enabled;
    if (_enabled) {
      await _player.resume();
    } else {
      await _player.pause();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
