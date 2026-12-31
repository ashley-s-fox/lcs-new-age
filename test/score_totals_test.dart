import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/title_screen/game_over.dart';
import 'package:lcs_new_age/title_screen/high_scores.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'recording an ending needs only completed scores and the current game',
    () async {
      final previous = gameState;
      addTearDown(() => gameState = previous);
      SharedPreferences.setMockInitialValues({
        'scoreVersion': scoreVersion,
        'score': jsonEncode(HighScores(universalRecruits: 7).toJson()),
      });
      final prefs = await SharedPreferences.getInstance();
      HighScores stored() =>
          HighScores.fromJson(jsonDecode(prefs.getString('score')!));

      // The last autosave may still exist at game over. Recording the result
      // must not read any autosaves, so deliberately leave storage unopened.
      gameState = GameState();
      stats.recruits = 3;
      ledger.totalExpense = 90;
      await saveHighScore(Ending.dead);
      expect(stored().universalRecruits, 10);
      expect(stored().universalSpent, 90);
      expect(stored().universalLosses, 1);

      gameState = GameState();
      stats.recruits = 2;
      await saveHighScore(Ending.victory);
      final scores = stored();
      expect(scores.universalRecruits, 12);
      expect(scores.universalSpent, 90);
      expect(scores.universalVictories, 1);
      expect(scores.universalLosses, 1);
      expect(scores.scoreList.map((s) => s.statRecruits), [2, 3]);
    },
  );
}
