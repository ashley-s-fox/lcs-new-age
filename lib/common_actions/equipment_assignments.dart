import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/location/site.dart';

/// The equipment screen keeps rows stable while items change bases.
class EquipmentAssignments {
  EquipmentAssignments(Iterable<Site> sites) {
    for (final site in sites) {
      if (site.siege.underSiege) continue;
      if (site.isSafehouse) bases.add(site);
      _sources.add(site);
      for (final item in site.loot) {
        items.add(item);
        _locations[item] = site;
      }
    }
  }

  final List<Site> _sources = [];
  final Map<Item, Site> _locations = {};
  final List<Site> bases = [];
  final List<Item> items = [];
  bool _sortedByType = false;

  bool get sortedByType => _sortedByType;
  Site locationOf(Item item) => _locations[item]!;

  void toggleSort() {
    _sortedByType = !sortedByType;
    if (sortedByType) {
      items.sort();
    } else {
      items
        ..clear()
        ..addAll(_sources.expand((site) => site.loot));
    }
  }

  void move(Item item, Site destination) {
    if (locationOf(item).loot.remove(item)) _append(item, destination);
  }

  void moveAllTo(Site destination) {
    // Visit bases in displayed order, retaining the inventory order within each.
    final sources = {for (final item in items) locationOf(item)}
      ..remove(destination);
    for (final source in sources) {
      for (final item in source.loot) {
        _append(item, destination);
      }
      source.loot.clear();
    }
  }

  void _append(Item item, Site destination) {
    destination.loot.add(item);
    _locations[item] = destination;
  }
}
