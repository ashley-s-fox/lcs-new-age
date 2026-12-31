import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/console_widget.dart';
import 'package:lcs_new_age/engine/engine.dart' as engine;

void main() {
  testWidgets('iOS keeps the keyboard target small and the console tappable', (
    tester,
  ) async {
    final oldConsole = engine.console;
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      engine.console = oldConsole;
    });
    final console = engine.console = Console();
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: ConsoleWidget(console))),
    );
    final field = find.byType(TextField);
    final grid = find.byType(FittedBox);
    final before = tester.getRect(grid);
    expect(tester.getRect(field).height, lessThan(before.height / 2));
    expect(tester.getRect(field).width, lessThan(before.width / 2));

    // Tapping the console outside the tiny editor must still open input.
    await tester.tapAt(before.center);
    await tester.pump();
    expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    expect(tester.getRect(grid), before);
    tester.testTextInput.enterText(' a');
    await tester.pump();
    expect(console.lastKey?.character, 'a');
  });
}
