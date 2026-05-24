import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:service_app/app.dart';

void main() {
  testWidgets('App boots without errors', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: HirfliApp()),
    );
    await tester.pump();

    // Replace the tree to dispose running controllers before the test ends.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
