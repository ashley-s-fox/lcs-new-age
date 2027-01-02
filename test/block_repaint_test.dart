import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/console_widget.dart';
import 'package:lcs_new_age/engine/engine.dart' as engine;
import 'package:pixel_snap/material.dart';

void main() {
  testWidgets('a console flush invalidates block-only changes', (tester) async {
    final oldConsole = engine.console;
    addTearDown(() => engine.console = oldConsole);
    final console = engine.console = Console();
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: ConsoleWidget(console))),
    );

    // Each of these glyphs occupies a space in the text layer. Only the
    // custom painter knows the difference between the two half blocks.
    for (final glyph in ['▀', '▄', ' ']) {
      expect(console.stale, isFalse);
      console.move(1, 1);
      console.addchar(glyph);
      console.flush();
      expect(
        BlockPainter(console).shouldRepaint(BlockPainter(console)),
        isTrue,
      );
      await tester.pump();
      expect(console.stale, isFalse);
    }
  });
}
