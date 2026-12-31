import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/console_widget.dart';
import 'package:lcs_new_age/engine/engine.dart' as engine;
import 'package:pixel_snap/material.dart';

void main() {
  testWidgets(
    'hover skips redundant redraws except on iOS',
    (tester) async {
      final oldConsole = engine.console;
      addTearDown(() => engine.console = oldConsole);
      final console = engine.console = Console();
      console.registerMouseRegion(5, 2, 2, 1, 'A');
      console.registerMouseRegion(5, 4, 1, 1, 'B');
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: ConsoleWidget(console))),
      );
      final text = find.descendant(
        of: find.byType(ConsoleWidget),
        matching: find.byType(RichText),
      );
      final bounds = tester.getRect(text);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);

      Future<RichText> hover(int column) async {
        await mouse.moveTo(
          bounds.topLeft +
              Offset(
                bounds.width * (column + 0.5) / console.width,
                bounds.height * 5.5 / console.height,
              ),
        );
        await tester.pump();
        expect(console.hoverX, column);
        expect(console.hoverY, 5);
        return tester.widget<RichText>(text);
      }

      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      final blank = await hover(0);
      final nextBlank = await hover(1);
      expect(nextBlank, ios ? isNot(same(blank)) : same(blank));
      final a = await hover(2);
      expect(a, isNot(same(nextBlank)));
      final nextA = await hover(3);
      expect(nextA, ios ? isNot(same(a)) : same(a));
      final b = await hover(4);
      expect(b, isNot(same(nextA)));
      expect(await hover(5), isNot(same(b)));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.iOS,
    }),
  );
}
