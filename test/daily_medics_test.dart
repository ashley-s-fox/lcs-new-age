import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Safehouse extends Site {
  _Safehouse() : super(SiteType.warehouse);

  int foodChecks = 0;

  @override
  int get foodDaysLeft {
    foodChecks++;
    return super.foodDaysLeft;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test('medics check rations only once per besieged site per day', () {
    final previous = gameState;
    addTearDown(() => gameState = previous);
    gameState = GameState();
    final city = City('City', 'C', '');
    cities.add(city);
    final district = city.addDistrict('Center', '');
    final home = _Safehouse();
    final besieged = _Safehouse()..siege.activeSiegeType = SiegeType.police;
    district.sites.addAll([home, besieged]);
    district.addSites([SiteType.bank, SiteType.universityHospital]);

    Creature medic(Site site, int skill) => Creature()
      ..align = Alignment.liberal
      ..location = site
      ..rawSkill[Skill.firstAid] = skill;

    for (final site in [home, besieged]) {
      pool.addAll([
        medic(site, 5),
        medic(site, 9),
        medic(site, 15)..alive = false,
        medic(site, 16)..sleeperAgent = true,
        medic(site, 17)..hidingDaysLeft = 1,
      ]);
    }

    final first = medicalSupportBySite();
    expect(first[home], 9);
    expect(first[besieged], 0);
    expect(first[district.sites[2]], 6);
    expect(first[district.sites[3]], 16);
    expect(home.foodChecks, 0);
    expect(besieged.foodChecks, 1);

    besieged.compound.rations = 10;
    expect(medicalSupportBySite()[besieged], 9);
    expect(besieged.foodChecks, 2);
  });
}
