import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

class _Input extends Console {
  final keys = ['l', 'x'];

  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  test(
    'an unknown version can be managed without attempting migrations',
    () async {
      final original = console;
      final previous = gameState;
      addTearDown(() {
        console = original;
        gameState = previous;
      });
      for (final version in ['ERROR', '', '1..5', '1.x.2']) {
        console = _Input();
        final save = SaveFile(
          gameId: '23',
          version: version,
          lastPlayed: null,
          saveData: {},
          gameState: GameState(),
        );
        expect(await loadGame(save), isFalse);
        final menu = console.buffer
            .map((row) => row.map((cell) => cell.glyph).join())
            .join('\n');
        expect(menu, contains('Delete Save'));
        expect(menu, contains('Export Save File'));
        expect(menu, isNot(contains('L - Load Game')));
        expect(await loadGameFromSave(save), isFalse);
        expect(gameState, same(previous));
      }
    },
  );

  test('numeric version comparisons still support older saves', () {
    expect(compareVersionStrings('1.0', '1.2.0'), isNegative);
    expect(compareVersionStrings('1.2.0', '1.2.0'), 0);
    expect(compareVersionStrings('1.10.0', '1.2.0'), isPositive);
  });
}
