import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_actions/equipment_assignments.dart';
import 'package:lcs_new_age/items/money.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  test(
    'only free safehouses are destinations but other sites can supply items',
    () {
      final safehouse = Site(SiteType.homelessEncampment);
      final supplier = Site(SiteType.homelessEncampment)
        ..controller = SiteController.unaligned;
      final besieged = Site(SiteType.homelessEncampment)
        ..siege.activeSiegeType = SiegeType.police;
      final available = Money(50);
      final trapped = Money(10);
      supplier.loot.add(available);
      besieged.loot.add(trapped);

      final assignments = EquipmentAssignments([safehouse, supplier, besieged]);
      expect(assignments.bases, [safehouse]);
      expect(assignments.items, [available]);
      assignments.moveAllTo(safehouse);
      expect(safehouse.loot, [available]);
      expect(besieged.loot, [trapped]);
    },
  );

  test(
    'individual moves follow one stack across bases without reordering rows',
    () {
      final first = Site(SiteType.homelessEncampment);
      final second = Site(SiteType.homelessEncampment);
      final a = Money(42);
      final b = Money(42);
      first.loot.addAll([a, b]);
      final assignments = EquipmentAssignments([first, second]);

      assignments.move(a, second);
      expect(assignments.locationOf(a), second);
      expect(assignments.locationOf(b), first);
      expect(first.loot, [b]);
      expect(second.loot, [a]);
      assignments.move(a, first);
      expect(second.loot, isEmpty);
      expect(first.loot, [b, a]);
      expect(assignments.items, [a, b]);
      expect(a.stackSize, 42);
      assignments.move(b, first);
      expect(first.loot, [a, b]);
    },
  );

  test(
    'bulk move follows displayed sources but each inventory retains its order',
    () {
      final first = Site(SiteType.homelessEncampment);
      final second = Site(SiteType.homelessEncampment);
      final destination = Site(SiteType.homelessEncampment);
      final a = Money(1);
      final b = Money(2);
      final weapon = Weapon('WEAPON_22_REVOLVER');
      final existing = Money(3);
      first.loot.add(a);
      second.loot.addAll([b, weapon]);
      destination.loot.add(existing);
      final assignments = EquipmentAssignments([first, second, destination]);
      assignments.toggleSort();
      expect(assignments.sortedByType, isTrue);
      expect(assignments.items.first, weapon);

      assignments.moveAllTo(destination);
      assignments.moveAllTo(destination);
      expect(first.loot, isEmpty);
      expect(second.loot, isEmpty);
      expect(destination.loot, [existing, b, weapon, a]);
      expect(assignments.items.first, weapon);
      for (final item in assignments.items) {
        expect(assignments.locationOf(item), destination);
      }

      assignments.move(weapon, first);
      assignments.toggleSort();
      expect(assignments.sortedByType, isFalse);
      expect(assignments.items, [weapon, existing, b, a]);
      expect(destination.loot, [existing, b, a]);
    },
  );
}
