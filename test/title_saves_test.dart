import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/title_screen/high_scores.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'the title can compute totals from its saves without another read',
    () async {
      SharedPreferences.setMockInitialValues({
        'scoreVersion': scoreVersion,
        'score': jsonEncode(HighScores(universalRecruits: 7).toJson()),
      });
      SaveFile save(String id, GameState? state) => SaveFile(
        gameId: id,
        version: '1.5.0',
        lastPlayed: null,
        saveData: {},
        gameState: state,
      );

      // Storage is intentionally unopened. Even an empty list is authoritative.
      final first = GameState()..stats.recruits = 3;
      final second = GameState()..stats.recruits = 2;
      final saves = [save('1', first), save('2', null), save('3', second)];
      final populated = await loadHighScores(savedGames: saves);
      expect(populated.universalRecruits, 12);
      final empty = await loadHighScores(savedGames: const []);
      expect(empty.universalRecruits, 7);
    },
  );
}
