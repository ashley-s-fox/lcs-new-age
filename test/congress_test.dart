import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart' show CantSeeReason;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/congress.dart';
import 'package:lcs_new_age/politics/politics.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState()..cantSeeReason = CantSeeReason.other;
    politics.supremeCourtPurged = true;
    politics.termLimitsPassed = true;

    // Whichever bills are chosen, they will move left and face a veto.
    laws.updateAll((_, _) => DeepAlignment.moderate);
    exec[Exec.president] = DeepAlignment.archConservative;
  });

  List<DeepAlignment> chamber(int seats, int yes) => List.generate(
    seats,
    (i) =>
        i < yes ? DeepAlignment.eliteLiberal : DeepAlignment.archConservative,
  );

  test('290 House votes and 67 Senate votes override a veto', () async {
    politics.house = chamber(435, 290);
    politics.senate = chamber(100, 67);
    await congress();
    expect(laws.values, contains(DeepAlignment.liberal));
  });

  test('289 House votes fall short of an override', () async {
    politics.house = chamber(435, 289);
    politics.senate = chamber(100, 67);
    await congress();
    expect(laws.values, everyElement(DeepAlignment.moderate));
  });

  test('66 Senate votes fall short even with enough House votes', () async {
    politics.house = chamber(435, 290);
    politics.senate = chamber(100, 66);
    await congress();
    expect(laws.values, everyElement(DeepAlignment.moderate));
  });
}
