import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/clothing_creation.dart';
import 'package:lcs_new_age/daily/activities/flag_creation.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';

import 'test_support.dart';

class _SewingConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);

  late Creature tailor;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    console = _SewingConsole();
    gameState = GameState();
    final city = City('Seattle', 'SEA', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([SiteType.apartment]);
    tailor = Creature()
      ..location = sites.single
      ..rawSkill[Skill.tailoring] = 10;
  });

  test(
    'clothing only consumes the last cloth when the discounted cost is paid',
    () async {
      final cloth = Loot(LootTypeIds.recycledCloth);
      sites.single.loot.add(cloth);
      tailor.activity = Activity(
        ActivityType.makeClothing,
        idString: 'CLOTHING_CLOTHES',
      );
      final cost = tailor.activity.clothingType!.makePrice ~/ 2;
      ledger.forceSetFunds(cost - 1);
      await doActivityMakeClothing(tailor);
      expect(sites.single.loot, [cloth]);
      expect(ledger.funds, cost - 1);

      ledger.forceSetFunds(cost);
      await doActivityMakeClothing(tailor);
      expect(sites.single.loot.single.typeName, 'CLOTHING_CLOTHES');
      expect(ledger.expense[Expense.sewingSupplies], cost);
    },
  );

  test('flag sewing only decrements stacked cloth after payment', () async {
    final cloth = Loot(LootTypeIds.recycledCloth, stackSize: 2);
    sites.single.loot.add(cloth);
    final order = Activity(ActivityType.makeFlag, idString: 'FLAG_RAINBOW');
    final cost = order.flagType!.makePrice ~/ 2;
    tailor.activity = order;
    ledger.forceSetFunds(cost - 1);
    await doActivityMakeFlag(tailor);
    expect(cloth.stackSize, 2);
    expect(ledger.funds, cost - 1);

    tailor.activity = order;
    ledger.forceSetFunds(cost);
    await doActivityMakeFlag(tailor);
    expect(cloth.stackSize, 1);
    expect(sites.single.loot.last.typeName, 'FLAG_RAINBOW');
    expect(ledger.expense[Expense.sewingSupplies], cost);
  });
}
