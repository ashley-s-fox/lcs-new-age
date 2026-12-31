import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/sitemode/site_display.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';

void main() {
  test('the two map layouts differ only for their original room labels', () {
    for (final tile in TileSpecial.values) {
      final large = siteSpecialLabel(tile, smallMap: false);
      final small = siteSpecialLabel(tile, smallMap: true);
      switch (tile) {
        case TileSpecial.ovalOfficeNW:
        case TileSpecial.ovalOfficeNE:
        case TileSpecial.ovalOfficeSW:
        case TileSpecial.ovalOfficeSE:
          expect(large, 'The Office of the President');
          expect(small, "President's Office");
        case TileSpecial.insuranceCEO:
          expect(large, "CEO's Office");
          expect(small, isEmpty);
        case TileSpecial.nursingHomePatientDone:
          expect(large, isEmpty);
          expect(small, "Patient's Room");
        default:
          expect(large, small, reason: tile.name);
      }
    }
  });

  test('shared rooms, safes and unlabeled tiles retain their captions', () {
    for (final entry in {
      TileSpecial.prisonControlHigh: 'Prison Control Room',
      TileSpecial.nursingHomePatient: "Patient's Room",
      TileSpecial.insuranceClaimsTerminal: 'Claims Terminal',
      TileSpecial.corporateFiles: 'Safe',
      TileSpecial.insuranceFiles: 'Safe',
      TileSpecial.ceoSafe: 'Safe',
      TileSpecial.nursingHomeFiles: 'Safe',
      TileSpecial.none: '',
      TileSpecial.securitySecondVisit: '',
    }.entries) {
      expect(siteSpecialLabel(entry.key, smallMap: false), entry.value);
    }
  });
}
