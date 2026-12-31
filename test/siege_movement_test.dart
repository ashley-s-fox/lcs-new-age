import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/sitemode/siege_movement.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

void main() {
  final squad = levelMap[10][10][0];
  final origin = levelMap[4][4][0];
  final target = origin.right!;

  setUp(() {
    for (final tile in levelMap.all) {
      tile.flag = tile.siegeflag = tile.bloodCounter = 0;
    }
  });

  test('a step forward consumes one roll and never moves a unit twice', () {
    origin.siegeUnit = true;
    final expected = _rollDirection(1);
    moveSiegeUnits(squad);
    expect(origin.siegeUnit, isFalse);
    expect(target.siegeUnit, isTrue);
    expect(nextRngSeed, expected.nextInt(0x7fffffff));
  });

  test(
    'the squad holds units in place and attracts adjacent units without rolls',
    () {
      squad.siegeUnit = true;
      squad.up!.siegeUnitDamaged = true;
      reseedRNG(seed: 9);
      moveSiegeUnits(squad);
      expect(squad.up!.siegeUnitDamaged, isFalse);
      expect(squad.siegeUnit, isTrue);
      expect(squad.siegeUnitDamaged, isTrue);
      expect(squad.bloodCounter, 1);
      expect(nextRngSeed, Random(9).nextInt(0x7fffffff));
    },
  );

  test(
    'a unit on another floor wanders even when next to the squad in x and y',
    () {
      final upstairs = levelMap[squad.x - 1][squad.y][1];
      upstairs.siegeUnit = true;
      _rollDirection(2);
      moveSiegeUnits(squad);
      expect(upstairs.down!.siegeUnit, isTrue);
      expect(squad.siegeUnit, isFalse);
    },
  );

  test('opening a door costs a turn and clears its lock state', () {
    origin.siegeUnit = true;
    target.door = target.locked = target.knownLock = target.cantUnlock = true;
    _rollDirection(1);
    moveSiegeUnits(squad);
    expect(origin.siegeUnit, isTrue);
    expect(target.siegeUnit, isFalse);
    expect(target.flag, 0);
  });

  test('walls, heavy units and the map edge block wandering', () {
    origin.siegeUnit = true;
    target.wall = true;
    _rollDirection(1);
    moveSiegeUnits(squad);
    expect(origin.siegeUnit, isTrue);
    target.wall = false;
    target.siegeHeavyUnit = true;
    _rollDirection(1);
    moveSiegeUnits(squad);
    expect(origin.siegeUnit, isTrue);
    final edge = levelMap[0][0][0]..siegeUnit = true;
    _rollDirection(0);
    moveSiegeUnits(squad);
    expect(edge.siegeUnit, isTrue);
  });

  test('wandering into a trap wounds a fresh unit and consumes the trap', () {
    origin.siegeUnit = target.siegeTrap = true;
    _rollDirection(1);
    moveSiegeUnits(squad);
    expect(origin.siegeUnit, isFalse);
    expect(target.siegeTrap, isFalse);
    expect(target.megaBloody, isTrue);
    expect(target.siegeUnitDamaged, isTrue);
    expect(target.siegeUnit, isFalse);
  });

  test('a trap removes a wounded unit approaching the squad', () {
    squad.left!.siegeUnitDamaged = squad.siegeTrap = true;
    moveSiegeUnits(squad);
    expect(squad.left!.siegeUnitDamaged, isFalse);
    expect(squad.siegeflag, 0);
    expect(squad.megaBloody, isTrue);
  });

  test('only moving onto the squad applies peak fire damage', () {
    squad.down!.siegeUnit = squad.firePeak = true;
    origin.siegeUnit = target.firePeak = true;
    _rollDirection(1);
    moveSiegeUnits(squad);
    expect(squad.siegeUnit, isTrue);
    expect(squad.siegeUnitDamaged, isTrue);
    expect(target.siegeUnit, isTrue);
    expect(target.siegeUnitDamaged, isFalse);
  });
}

Random _rollDirection(int direction) {
  var seed = 0;
  while (Random(seed).nextInt(4) != direction) {
    seed++;
  }
  reseedRNG(seed: seed);
  return Random(seed)..nextInt(4);
}
