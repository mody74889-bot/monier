import 'package:flutter_test/flutter_test.dart';
import 'package:monir/src/app.dart';

void main() {
  testWidgets('renders onboarding screen', (tester) async {
    await tester.pumpWidget(const ElSheikhApp());

    expect(find.text('الكينج'), findsOneWidget);
    expect(find.text('ادخل البوابة'), findsOneWidget);
  });
}
