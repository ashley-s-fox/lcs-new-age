import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  final now = DateTime.utc(2025, 3, 5, 7, 9, 2);

  test('a broken world can still be named for export', () {
    final save = SaveFile(
      gameId: '37',
      version: '1.5.0',
      lastPlayed: null,
      saveData: {'damaged': true},
    );
    expect(
      backupFileName(save, now),
      'lcsna_unknown_2025_03_05-07_09_02-000.json',
    );
  });

  test('a loaded game keeps the original founder-based filename', () async {
    final file = File('test/saves/moe_1_5.json');
    final raw = SaveFile.fromJson(jsonDecode(await file.readAsString()));
    final loaded = SaveFile(
      gameId: raw.gameId,
      version: raw.version,
      lastPlayed: raw.lastPlayed,
      saveData: raw.saveData,
      gameState: GameState.fromJson(raw.saveData),
    );
    expect(
      backupFileName(loaded, now),
      'lcsna_moe_2025_03_05-07_09_02-000.json',
    );
  });
}
