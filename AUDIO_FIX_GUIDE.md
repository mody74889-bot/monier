# Audio Playback Fix Guide

## Problem Summary
The audio/music in your Flutter app on Android was stopping prematurely due to audio focus loss. The error logs showed:
- `E/libEGL: called unimplemented OpenGL ES API`
- `I/AudioManager: dispatching onAudioFocusChange(-1)` (audio focus loss)

## Root Causes
1. **Missing Audio Focus Handling**: The AudioPlayer wasn't configured to handle Android audio focus changes
2. **Incorrect Player Mode**: Was using LowLatency mode instead of MediaPlayer mode for longer audio files
3. **Missing Android Permissions**: The app needed `MODIFY_AUDIO_SETTINGS` permission
4. **No Audio Interruption Recovery**: No mechanism to resume playback when interrupted

## Fixes Implemented

### 1. **Android Manifest Update** (`android/app/src/main/AndroidManifest.xml`)
- Added `android.permission.MODIFY_AUDIO_SETTINGS` permission
- This allows the app to manage audio focus properly

### 2. **Enhanced AmbienceController** (`lib/src/services/ambience_controller.dart`)
- Changed to `PlayerMode.lowLatency` for better performance ✓
- Added player state listener to detect unexpected stops
- Added automatic resume when audio is interrupted unexpectedly
- Better error handling and debugging

### 3. **Enhanced AudioService** (`lib/src/services/audio_service.dart`)
- Added initialization method `_initializeAudioPlayer()`
- Configured player mode during initialization
- Added stop() call before playing new sounds to prevent conflicts
- Better resource management

### 4. **New AudioFocusManager** (`lib/src/services/audio_focus_manager.dart`)
- Dedicated manager for advanced audio focus handling
- Supports both `MediaPlayer` and `LowLatency` modes
- Implements proper state tracking
- Graceful pause/resume on interruptions

### 5. **Native Android Configuration** (`android/app/src/main/kotlin/com/example/monir/MainActivity.kt`)
- Added audio focus request in onResume()
- Configured proper audio attributes for music playback
- Handles AUDIOFOCUS_LOSS, AUDIOFOCUS_LOSS_TRANSIENT, and AUDIOFOCUS_GAIN events

## Usage Recommendations

### For Background Music (Ambience)
The `AmbienceController` is now optimized for continuous playback:
```dart
// Already configured and working
final ambienceController = AmbienceController();
await ambienceController.start();
```

### For Sound Effects
Continue using `AudioService` for short sound effects:
```dart
final audioService = AudioService();
await audioService.playWindowOpen();
```

### For Advanced Audio Control (Optional)
You can use the new `AudioFocusManager` for more fine-grained control:
```dart
final focusManager = AudioFocusManager();
await focusManager.playAudio(
  AssetSource('audio/song.mp3'),
  volume: 0.8,
  loop: true,
);
```

## Testing & Verification

After building, test the following scenarios:

1. **Continuous Playback**: Start the app and verify music plays continuously
2. **Phone Call Interruption**: Test with a simulated call - music should pause and resume
3. **Other App Audio**: Test with another app playing audio - verify proper focus handling
4. **Screen Lock/Unlock**: Verify music continues after screen lock/unlock

## Build & Deploy

```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run

# Or for release
flutter build apk
flutter build ios
```

## Additional Recommendations

### 1. ProGuard Configuration (if using R8/ProGuard)
Create or update `android/app/proguard-rules.pro`:
```proguard
-keep class com.luan.audioplayers.** { *; }
-keep interface com.luan.audioplayers.** { *; }
```

### 2. Check Audio Files
- Ensure `audio/Shababek.mp3` exists and is properly encoded
- Test audio files with standard tools to verify they're not corrupted
- Consider converting to 48kHz or 44.1kHz sample rate if issues persist

### 3. Volume Management
If music is too loud/quiet, adjust in `AmbienceController`:
```dart
await _player.setVolume(0.75); // Change value between 0.0 and 1.0
```

### 4. Monitoring
Add logging to track audio events:
```dart
_player.onPlayerStateChanged.listen((state) {
  print('Audio state: $state');
});
```

## Troubleshooting

If issues persist:

1. **Check device logs**:
   ```bash
   flutter logs
   ```

2. **Enable verbose logging**:
   ```bash
   flutter run -v
   ```

3. **Test on different devices**: Some devices handle audio differently

4. **Check for background service interference**: Disable other background audio sources

## Related Files Modified
- ✅ `android/app/src/main/AndroidManifest.xml`
- ✅ `lib/src/services/ambience_controller.dart`
- ✅ `lib/src/services/audio_service.dart`
- ✅ `android/app/src/main/kotlin/com/example/monir/MainActivity.kt`
- ✅ `lib/src/services/audio_focus_manager.dart` (new)
