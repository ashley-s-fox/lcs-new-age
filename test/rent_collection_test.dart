import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/gamestate/crime_squad.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';

import 'test_support.dart';

class _Squad extends CrimeSquad {
  int poolReads = 0;

  @override
  List<Creature> get pool {
    poolReads++;
    return super.pool;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test(
    'rent checks the roster once and applies sleeper benefits at work',
    () async {
      final previous = gameState;
      addTearDown(() => gameState = previous);
      final squad = _Squad();
      gameState = GameState()..lcs = squad;
      final city = City('City', 'C', '');
      cities.add(city);
      final district = city.addDistrict('Center', '');
      district.addSites([
        SiteType.apartment,
        SiteType.tenement,
        SiteType.upscaleApartment,
        SiteType.bank,
      ]);
      final office = district.sites[0]..rent = 650;
      final home = district.sites[1]
        ..controller = SiteController.lcs
        ..rent = 200;
      final vacant = district.sites[2];
      Creature landlord(Site workplace) => Creature()
        ..typeId = CreatureTypeIds.landlord
        ..workLocation = workplace
        ..location = home;
      pool.addAll([
        landlord(office)..sleeperAgent = true,
        landlord(home),
        landlord(vacant)
          ..sleeperAgent = true
          ..alive = false,
      ]);
      ledger.forceSetFunds(1000);
      squad.poolReads = 0;
      gameState.date = DateTime(2026, 1, 2);
      await collectRent();
      expect(squad.poolReads, 0);
      expect(ledger.funds, 1000);

      gameState.date = DateTime(2026, 1, 3);
      await collectRent();
      expect(squad.poolReads, 1);
      expect(office.controller, SiteController.lcs);
      expect(office.rent, 0);
      expect(vacant.controller, SiteController.unaligned);
      expect(ledger.funds, 800);
      expect(ledger.expense[Expense.rent], 200);
    },
  );
}
