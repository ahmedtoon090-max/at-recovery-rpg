import '../../features/home/domain/rpg_models.dart';

abstract interface class RecoveryStorage {
  Future<void> init();
  Future<RpgHeroState?> loadState();
  Future<void> saveState(RpgHeroState state);
  Future<String?> getMeta(String key);
  Future<void> setMeta(String key, String? value);
}

class InMemoryRecoveryStorage implements RecoveryStorage {
  RpgHeroState? _state;
  final Map<String, String> _meta = {};

  @override
  Future<void> init() async {}

  @override
  Future<RpgHeroState?> loadState() async => _state;

  @override
  Future<void> saveState(RpgHeroState state) async {
    _state = state;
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
