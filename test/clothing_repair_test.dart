import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/activities/clothing_repair.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';

import 'test_support.dart';

class _RepairConsole extends Console {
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
    console = _RepairConsole();
    gameState = GameState();
    final city = City('Seattle', 'SEA', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([SiteType.warehouse]);
    tailor = Creature()..base = sites.single;
  });

  test(
    'two repairs fix two garments instead of reselecting an empty stack',
    () async {
      final loot = sites.single.loot;
      loot.add(Clothing('CLOTHING_CLOTHES')..damaged = true);
      loot.add(Clothing('CLOTHING_BLACKBLOC')..bloody = true);

      await doActivityRepairClothing(tailor);
      await doActivityRepairClothing(tailor);

      expect(
        loot.whereType<Clothing>().any((c) => c.bloody || c.damaged),
        isFalse,
      );
      expect(loot, hasLength(2));
      expect(loot.map((c) => c.stackSize), [1, 1]);
    },
  );

  test('one repair still splits just one item from a larger stack', () async {
    final loot = sites.single.loot;
    final stack = Clothing('CLOTHING_CLOTHES', stackSize: 2)..damaged = true;
    loot.add(stack);

    await doActivityRepairClothing(tailor);

    expect(stack.stackSize, 1);
    expect(stack.damaged, isTrue);
    expect(loot, hasLength(2));
    expect((loot.last as Clothing).damaged, isFalse);
  });

  test('empty stacks left in older saves do not block repairs', () async {
    final loot = sites.single.loot;
    loot.add(Clothing('CLOTHING_CLOTHES', stackSize: 0)..damaged = true);
    final garment = Clothing('CLOTHING_BLACKBLOC')..bloody = true;
    loot.add(garment);

    await doActivityRepairClothing(tailor);

    expect(garment.bloody, isFalse);
  });
}
