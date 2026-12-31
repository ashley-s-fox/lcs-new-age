import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/items/attack.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/sitemode/fight.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  test('armor reduces both melee and ranged dodge defense', () {
    final target = Creature()
      ..rawSkill[Skill.dodge] = 12
      ..equippedClothing = Clothing('CLOTHING_CLOTHES');
    final melee = Attack();
    final ranged = Attack()..ranged = true;
    final agility = target.attribute(Attribute.agility);

    expect(combatDefense(target, melee), agility + 12);
    expect(combatDefense(target, ranged), 22);

    target.equippedClothing = Clothing('CLOTHING_SWATARMOR');
    expect(combatDefense(target, melee), agility + 8);
    expect(combatDefense(target, ranged), 18);

    target.equippedClothing = Clothing('CLOTHING_HEAVYARMOR');
    expect(combatDefense(target, ranged), 2);

    target.rawSkill[Skill.dodge] = 0;
    expect(combatDefense(target, ranged), 0);
    expect(combatDefense(target, melee), 0);
  });

  test('tank suit accuracy penalty stacks with weapon accuracy', () {
    final attacker = Creature()..equippedClothing = Clothing('CLOTHING_CLOTHES');
    final attack = Attack()..accuracyBonus = 3;
    expect(accuracyModifier(attacker, attack), 3);

    attacker.equippedClothing = Clothing('CLOTHING_HEAVYARMOR');
    expect(accuracyModifier(attacker, attack), -3);
  });
}
