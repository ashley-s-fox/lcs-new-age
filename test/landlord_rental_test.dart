import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/talk/talk_outside_combat.dart';

import 'test_support.dart';

class _RentalConsole extends Console {
  // Advance the greeting and quote, try the old threat key, then accept.
  final keys = [' ', ' ', 'c', 'a', ' ', ' '];

  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test('the old threat key cannot bypass the rental deposit or rent', () async {
    final oldConsole = console;
    final oldState = gameState;
    addTearDown(() {
      console = oldConsole;
      gameState = oldState;
    });
    console = _RentalConsole();
    gameState = GameState();
    final apartment = Site(SiteType.apartment);
    activeSite = apartment;
    ledger.forceSetFunds(1000);
    final renter = Creature()
      ..equippedClothing = Clothing('CLOTHING_CLOTHES')
      ..rawSkill[Skill.persuasion] = 20;
    final landlord = Creature()..typeId = CreatureTypeIds.landlord;

    await heyIWantToRentARoom(renter, landlord);

    expect(apartment.controller, SiteController.lcs);
    expect(apartment.newRental, isTrue);
    expect(apartment.rent, 650);
    expect(ledger.funds, 350);
  });
}
