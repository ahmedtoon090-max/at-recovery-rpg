import '../../features/home/domain/quit_porn_models.dart';

/// Platform-agnostic persistence interface backed by SQLite (schemaVersion 9
/// with a dedicated `relapses` table) on IO and SharedPreferences JSON on Web.
abstract interface class RecoveryStorage {
  Future<void> init();
  Future<GuildHeroState?> loadHeroState();
  Future<void> saveHeroState(GuildHeroState state);
  Future<String?> getMeta(String key);
  Future<void> setMeta(String key, String? value);
}

/// Deterministic in-memory storage for unit and widget tests.
class InMemoryRecoveryStorage implements RecoveryStorage {
  GuildHeroState? _heroState;
  final Map<String, String> _meta = {};

  @override
  Future<void> init() async {}

  @override
  Future<GuildHeroState?> loadHeroState() async => _heroState;

  @override
  Future<void> saveHeroState(GuildHeroState state) async {
    _heroState = state;
  }

  @override
  Future<String?> getMeta(String key) async => _meta[key];

  @override
  Future<void> setMeta(String key, String? value) async {
    if (value == null) {
      _meta.remove(key);
    } else {
      _meta[key] = value;
    }
  }
}
