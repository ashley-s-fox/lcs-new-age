import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/sitemode/fight.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

void main() {
  test('damaging torso hits can reach every available wound', () {
    Set<int> outcomes(int ribs) {
      reseedRNG(seed: 21);
      return {
        for (int i = 0; i < 256; i++)
          rollTorsoWound(ribs, bruiseOnly: false),
      };
    }

    final spineAndOrgans = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9};
    final withRibs = {...spineAndOrgans, 10, 11, 12, 13};
    expect(outcomes(10), withRibs);
    expect(outcomes(1), withRibs);
    expect(outcomes(0), spineAndOrgans);
  });

  test('bruise-only torso hits still select the rib case', () {
    expect(rollTorsoWound(10, bruiseOnly: true), 11);
  });
}
