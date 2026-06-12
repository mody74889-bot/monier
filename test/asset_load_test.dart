import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Check if all assets can be loaded by RootBundle', () async {
    final assets = [
      'assets/images/background english.png',
      'assets/images/home_facade_background.png',
      'assets/images/onboarding_king.jpeg',
      'assets/images/section_room_background.png',
      'assets/audio/Shababek.mp3',
    ];

    for (final asset in assets) {
      try {
        final data = await rootBundle.load(asset);
        debugPrint('Loaded $asset: ${data.lengthInBytes} bytes');
        expect(data.lengthInBytes, greaterThan(0));
      } catch (e) {
        fail('Failed to load asset $asset: $e');
      }
    }
  });
}
