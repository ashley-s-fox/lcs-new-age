import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  test('mutant recruitment follows law changes in both directions', () {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
    final order = Activity(
      ActivityType.recruiting,
      idString: CreatureTypeIds.mutant,
    );

    laws[Law.pollution] = DeepAlignment.moderate;
    laws[Law.nuclearPower] = DeepAlignment.moderate;
    expect(order.recruitData, isNull);

    laws[Law.pollution] = DeepAlignment.archConservative;
    expect(order.recruitData?.difficulty, 6);
    laws[Law.nuclearPower] = DeepAlignment.archConservative;
    expect(order.recruitData?.difficulty, 2);
    laws[Law.pollution] = DeepAlignment.moderate;
    expect(order.recruitData?.difficulty, 6);
    laws[Law.nuclearPower] = DeepAlignment.moderate;
    expect(order.recruitData, isNull);
  });
}
