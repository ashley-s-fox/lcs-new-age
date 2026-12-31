import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/weapon.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  test('a torch cancels the entire stealth roll after clothing modifiers', () {
    final creature = Creature()
      ..equippedClothing = Clothing('CLOTHING_NINJASUIT');
    expect(creature.stealthMod(20), greaterThan(20));

    creature.equippedWeapon = Weapon('WEAPON_TORCH');
    expect(creature.stealthMod(20), 0);

    creature.equippedClothing = Clothing('CLOTHING_CLOTHES');
    expect(creature.stealthMod(20), 0);
    creature.equippedWeapon = null;
    expect(creature.stealthMod(20), greaterThan(0));
  });
}
