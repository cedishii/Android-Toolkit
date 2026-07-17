import 'package:flutter_test/flutter_test.dart';

import 'package:omnitool/main.dart';

void main() {
  testWidgets('OmniTool home screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const OmniToolApp());

    expect(find.text('OmniTool'), findsOneWidget);
  });
}
