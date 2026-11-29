import 'package:flutter_test/flutter_test.dart';

import 'package:career_guidance_portal/app.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CareerGuidanceApp());

    // Verify the app loads
    expect(find.text('Career Guidance Portal'), findsOneWidget);
  });
}
