import '../../features/home/domain/seed_models.dart';

/// Platform-agnostic persistence interface backed by SQLite on IO and
/// SharedPreferences JSON on Web.
abstract interface class RecoveryStorage {
  Future<void> init();
  Future<SeedUserState?> loadUserState();
  Future<void> saveUserState(SeedUserState state);
  Future<String?> getMeta(String key);
  Future<void> setMeta(String key, String? value);
}

/// Deterministic in-memory storage for unit and widget tests.
class InMemoryRecoveryStorage implements RecoveryStorage {
  SeedUserState? _userState;
  final Map<String, String> _meta = {};

  @override
  Future<void> init() async {}

  @override
  Future<SeedUserState?> loadUserState() async => _userState;

  @override
  Future<void> saveUserState(SeedUserState state) async {
    _userState = state;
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
