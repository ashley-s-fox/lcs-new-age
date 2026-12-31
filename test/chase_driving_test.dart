import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  test('injuries can reduce driving skill to zero even at full blood', () {
    final driver = Creature()..rawSkill[Skill.driving] = 6;
    final car = Vehicle(VehicleTypeIds.sportsCar);
    final healthy = driveskill(driver, car);
    expect(healthy, greaterThan(0));

    (driver.body as HumanoidBody).lowerSpine = InjuryState.untreated;
    reseedRNG(seed: 27);
    final scores = List.generate(16, (_) => driveskill(driver, car));
    expect(scores, contains(0));
    expect(scores, everyElement(inInclusiveRange(0, healthy)));
  });

  test('a lone injured passenger can always take over the wheel', () {
    final passenger = Creature();
    (passenger.body as HumanoidBody).puncturedLeftLung = true;
    final car = Vehicle(VehicleTypeIds.sportsCar);
    reseedRNG(seed: 27);
    for (int i = 0; i < 16; i++) {
      expect(chooseReplacementDriver([passenger], car), same(passenger));
    }
  });
}
