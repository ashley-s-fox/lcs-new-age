import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final original = gameState;
    final current = gameState = GameState();
    addTearDown(() {
      final after = gameState;
      gameState = original;
      expect(after, same(current));
      expect(after.nextSiteId, 0);
      expect(after.nextCreatureId, 0);
      expect(after.nextVehicleId, 0);
    });
  });

  test('unreadable and malformed files fail before storage', () {
    for (final bytes in [
      null,
      Uint8List.fromList([0xff]),
      utf8.encode('{'),
    ]) {
      expect(() => decodeSaveForImport(bytes), throwsFormatException);
    }
  });

  test(
    'reject an unreadable world, invalid version, or mismatched ID',
    () async {
      final raw = await File('test/saves/moe_1_5.json').readAsString();
      final Map<String, dynamic> save = jsonDecode(raw);
      Uint8List changed(String key, Object value) =>
          utf8.encode(jsonEncode({...save, key: value}));
      expect(
        () => decodeSaveForImport(changed('saveData', {})),
        throwsA(isA<TypeError>()),
      );
      expect(
        () => decodeSaveForImport(changed('version', 'ERROR')),
        throwsFormatException,
      );
      expect(
        () => decodeSaveForImport(changed('gameId', '9999')),
        throwsFormatException,
      );
    },
  );

  test('reject a world that would fail during load-time repairs', () async {
    final raw = await File('test/saves/moe_1_5.json').readAsString();
    final Map<String, dynamic> save = jsonDecode(raw);
    (save['saveData'] as Map<String, dynamic>)['cities'] = [];
    final bytes = utf8.encode(jsonEncode(save));
    expect(() => decodeSaveForImport(bytes), throwsStateError);
  });

  test('both string and object saves import without switching games', () async {
    final current = gameState;
    for (final file in [
      'felix_1_0.json',
      'EQ_1_1.json',
      'ebony_1_2_9.json',
      'eevee_1_4_5.json',
      'moe_1_5.json',
    ]) {
      final bytes = await File('test/saves/$file').readAsBytes();
      final expected = SaveFile.fromJson(jsonDecode(utf8.decode(bytes)));
      expect(decodeSaveForImport(bytes).toJson(), expected.toJson());
      expect(gameState, same(current));
    }
  });
}
