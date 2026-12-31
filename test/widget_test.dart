import 'package:flutter_test/flutter_test.dart';
import 'package:pitchpulse_fc/main.dart';

void main() {
  testWidgets('PitchPulseApp builds', (WidgetTester tester) async {
    await tester.pumpWidget(const PitchPulseApp());
    expect(find.byType(PitchPulseApp), findsOneWidget);
  });
}
