import 'package:lcs_new_age/saveload/save_load.dart';

abstract class GameStorage {
  /// Initialize the storage system
  Future<void> init();

  /// Save a game file
  Future<void> saveGame(SaveFile saveFile);

  /// Insert a legacy save without overwriting an existing ID, even if the
  /// existing record cannot be decoded. Returns false on an ID conflict.
  Future<bool> saveGameIfAbsent(SaveFile saveFile);

  /// Load a game file by ID
  Future<SaveFile?> loadGame(String gameId);

  /// List all available game IDs
  Future<List<String>> listGameIds();

  /// Delete a game by ID
  Future<void> deleteGame(String gameId);

  /// Close any open connections/resources
  Future<void> close();

  /// Update the last played game ID
  Future<void> updateLastGameId(String gameId);
}
