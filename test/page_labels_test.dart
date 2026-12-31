import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/utils/game_options.dart';
import 'package:lcs_new_age/utils/interface_options.dart';

void main() {
  for (final (option, previous, next, pair) in [
    ('[', '[', ']', '[]'),
    (';', ';', '.', ';.'),
    (',', ',', '.', ',.'),
    ('legacy', 'PGUP', 'PGDN', 'PGUP/PGDN'),
  ]) {
    test('page prompts and both button styles for $option', () {
      final original = gameOptions.interfacePgUp;
      final oldConsole = console;
      addTearDown(() {
        gameOptions.interfacePgUp = original;
        console = oldConsole;
      });
      console = Console();
      gameOptions.interfacePgUp = option;
      expect(interfacePgDown, next);
      expect(previousPageStr, '$previous - Previous');
      expect(nextPageStr, '$next - Next');
      expect(
        pageStrWithCurrentAndMax(2, 5),
        '$pair - View other Liberal pages (2/5)',
      );
      expect(
        pageStrWithCurrentAndMaxX(2, 5),
        '&B$pair&x - View other Liberal pages (2/5)',
      );

      String row(int y) =>
          console.buffer[y].map((cell) => cell.glyph).join().trimRight();
      addPageButtons(y: 2, x: 0, current: 2, max: 5);
      expect(row(2), '$previous - Previous Page  $next - Next Page (2/5)');
      expect(console.buffer[2].first.mouseClickKey, previous);
      addPageButtons(y: 3, x: 0, short: true);
      expect(row(3), '$previous - Prev  $next - Next');
      expect(console.buffer[3][row(3).length - 1].mouseClickKey, next);
    });
  }
}
