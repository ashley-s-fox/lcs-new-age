import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/teaching.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  test(
    'unburied squad members do not count toward class costs or teacher XP',
    () async {
      final oldState = gameState;
      addTearDown(() => gameState = oldState);
      gameState = GameState();
      final city = City('Seattle', 'SEA', '');
      cities.add(city);
      city.addDistrict('Downtown', '').addSites([SiteType.apartment]);
      final apartment = sites.single..controller = SiteController.lcs;
      Creature member() => Creature()
        ..align = Alignment.liberal
        ..location = apartment;

      final teacher = member()
        ..rawSkill[Skill.dodge] = 5
        ..activity = Activity(ActivityType.teachFighting);
      final student = member();
      final deceased = member()..alive = false;
      pool.addAll([teacher, student, deceased]);
      ledger.forceSetFunds(20);

      await doActivityTeach([teacher]);

      expect(ledger.expense[Expense.training], 10);
      expect(teacher.skillXP(Skill.teaching), 1);
      expect(student.skillXP(Skill.dodge), 5);
      expect(deceased.skillXP(Skill.dodge), 0);
    },
  );
}
