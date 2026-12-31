import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/items/ammo.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/sitemode/shop.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  test('bulk loot sales preserve protected items and inventory order', () {
    final fabric = Loot(LootTypeIds.fineCloth);
    final papers = Loot(LootTypeIds.amRadioFiles);
    final ammo = Ammo('AMMO_22');
    final inventory = <Item>[
      fabric,
      Loot(LootTypeIds.cheapJewelry, stackSize: 3),
      ammo,
      Loot(LootTypeIds.dirtySock),
      papers,
    ];
    expect(pawnAll(inventory, Key.l), 151);
    expect(inventory, [fabric, ammo, papers]);
    expect(pawnAll(inventory, Key.l), 0);
  });

  test('ammunition rounds each stack separately, even at zero proceeds', () {
    final inventory = <Item>[
      Ammo('AMMO_22', stackSize: 9),
      Ammo('AMMO_22', stackSize: 9),
    ];
    expect(pawnAll(inventory, Key.a), 0);
    expect(inventory, isEmpty);
  });

  test('sell only the requested category and leave unsellable clothes', () {
    final weapon = Weapon('WEAPON_9MM_HANDGUN');
    final suit = Clothing('CLOTHING_CHEAPSUIT');
    final bloody = Clothing('CLOTHING_CHEAPSUIT')..bloody = true;
    final inventory = <Item>[weapon, bloody, suit];
    expect(suit.isForSale, isTrue);
    expect(pawnAll(inventory, Key.c), suit.stackFenceValue.round());
    expect(inventory, [weapon, bloody]);
    expect(pawnAll(inventory, Key.w), weapon.stackFenceValue.round());
    expect(inventory, [bloody]);
  });

  test('selective sale, cancellation and unrelated keys do nothing', () {
    final jewelry = Loot(LootTypeIds.cheapJewelry);
    final inventory = <Item>[jewelry];
    for (final key in [Key.f, 0, Key.e]) {
      expect(pawnAll(inventory, key), 0);
      expect(inventory, [jewelry]);
    }
  });
}
