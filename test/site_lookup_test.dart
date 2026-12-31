import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _CountingState extends GameState {
  int flattenedLists = 0;

  @override
  List<Site> get sites {
    flattenedLists++;
    return super.sites;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test('site references resolve across cities without copying the world', () {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    final state = _CountingState();
    gameState = state;
    final first = City('First', 'A', '');
    final second = City('Second', 'B', '');
    cities.addAll([first, second]);
    first.addDistrict('Center', '').addSites([SiteType.bank]);
    final district = second.addDistrict('West', '');
    district.addSites([SiteType.warehouse]);
    final warehouse = district.sites.single;
    final member = Creature()..base = warehouse;
    final car = Vehicle(VehicleTypeIds.sportsCar)..location = warehouse;
    final story = NewsStory()..loc = warehouse;
    activeSafehouse = warehouse;

    state.flattenedLists = 0;
    expect(member.base, same(warehouse));
    expect(car.location, same(warehouse));
    expect(story.loc, same(warehouse));
    expect(activeSafehouse, same(warehouse));
    expect(state.flattenedLists, 0);

    member.base = null;
    expect(member.base, isNull);
    district.sites.clear();
    expect(car.location, isNull);
    district.addSites([SiteType.nursingHome]);
    story.loc = district.sites.single;
    expect(story.loc, same(district.sites.single));
  });
}
