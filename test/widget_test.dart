// This is a basic Flutter widget test for the A Rover Controller app.
//
// To run the tests: `flutter test`

import 'package:flutter_test/flutter_test.dart';

import 'package:akbar_rover_controller/main.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    // Build the root widget and trigger a frame.
    await tester.pumpWidget(const AkbarRoverApp());
    // Verify the connection panel title is visible.
    expect(find.text('A Rover'), findsOneWidget);
  });
}
