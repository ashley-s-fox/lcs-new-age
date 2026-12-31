import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/saveload/storage/game_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryStorage extends Fake implements GameStorage {
  final games = <String, SaveFile?>{};
  final attempts = <String>[];
  final failWrites = <String>{};

  @override
  Future<bool> saveGameIfAbsent(SaveFile saveFile) async {
    final id = saveFile.gameId;
    attempts.add(id);
    if (failWrites.contains(id)) throw StateError('Write failed');
    if (games.containsKey(id)) return false;
    games[id] = saveFile;
    return true;
  }
}

Future<SharedPreferences> _legacySaves(List<String> ids) {
  SharedPreferences.setMockInitialValues({
    'savedGameIds': ids,
    for (final id in ids) ...{
      'savedGame$id': '{"turn":1}',
      'gameVersion$id': '1.4.9',
      'lastPlayed$id': '2025-06-15T12:00:00Z',
    },
  });
  return SharedPreferences.getInstance();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const completed = 'has_migrated_to_indexeddb';

  test('retry skips saves that were played or deleted after import', () async {
    final prefs = await _legacySaves(['1', '2', '3', '4']);
    await prefs.setString('savedGame2', 'malformed');
    final storage = _MemoryStorage()..failWrites.add('3');

    await migrateLegacySaves(prefs, storage);
    expect(prefs.getStringList('savedGameIds'), ['2', '3']);
    expect(prefs.getBool(completed), isNot(true));
    expect(prefs.getString('savedGame2'), 'malformed');
    expect(prefs.getString('savedGame3'), '{"turn":1}');
    expect(prefs.getString('savedGame1'), isNull);
    expect(prefs.getString('gameVersion1'), isNull);
    expect(prefs.getString('lastPlayed1'), isNull);
    expect(storage.games['1']!.version, '1.4.9');
    expect(storage.games['1']!.lastPlayed, DateTime.utc(2025, 6, 15, 12));

    storage.games['1']!.saveData['turn'] = 10;
    storage.games.remove('4');
    storage.attempts.clear();
    storage.failWrites.clear();
    await migrateLegacySaves(prefs, storage);
    expect(storage.attempts, ['3']);
    expect(storage.games['1']!.saveData['turn'], 10);
    expect(storage.games.containsKey('4'), isFalse);
    expect(prefs.getStringList('savedGameIds'), ['2']);

    await prefs.setString('savedGame2', '{"turn":2}');
    await migrateLegacySaves(prefs, storage);
    expect(storage.games['2']!.saveData['turn'], 2);
    expect(prefs.getStringList('savedGameIds'), isNull);
    expect(prefs.getBool(completed), isTrue);
  });

  test('ID conflicts preserve both copies without queuing a retry', () async {
    final prefs = await _legacySaves(['1', '2', '3']);
    final storage = _MemoryStorage();
    storage.games['1'] = SaveFile(
      version: '1.5.6',
      saveData: {'turn': 100},
      gameId: '1',
      lastPlayed: null,
    );
    storage.games['2'] = null; // Present but undecodable.
    await prefs.setString('savedGame3', '[]');

    await migrateLegacySaves(prefs, storage);
    expect(storage.games['1']!.saveData['turn'], 100);
    expect(storage.games, containsPair('2', null));
    expect(prefs.getString('savedGame1'), '{"turn":1}');
    expect(prefs.getString('savedGame2'), '{"turn":1}');
    expect(prefs.getString('savedGame3'), '[]');
    expect(prefs.getStringList('savedGameIds'), ['3']);

    storage.games.clear();
    await migrateLegacySaves(prefs, storage);
    expect(storage.games, isEmpty);
  });

  test('bad legacy metadata does not block unrelated saves', () async {
    final prefs = await _legacySaves(['1', '2', '3']);
    await prefs.setString('gameVersion1', 'ERROR');
    await prefs.setInt('lastPlayed2', 42);
    final storage = _MemoryStorage();

    await migrateLegacySaves(prefs, storage);
    expect(storage.attempts, ['3']);
    expect(prefs.getStringList('savedGameIds'), ['1', '2']);
    expect(prefs.getString('savedGame1'), '{"turn":1}');
    expect(prefs.getInt('lastPlayed2'), 42);
  });
}
