import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nabda/app.dart';


void main() {
  testWidgets('App renders without error', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    // The splash page shows a loading spinner on startup.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
