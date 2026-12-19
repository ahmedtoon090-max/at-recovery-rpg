import '../../features/home/domain/recovery_models.dart';

abstract interface class RecoveryStorage {
  Future<void> init();
  Future<RecoveryState?> loadState();
  Future<void> saveState(RecoveryState state);
  Future<String?> getMeta(String key);
  Future<void> setMeta(String key, String? value);
}

class InMemoryRecoveryStorage implements RecoveryStorage {
  RecoveryState? _state;
  final Map<String, String> _meta = {};

  @override
  Future<void> init() async {}

  @override
  Future<RecoveryState?> loadState() async => _state;

  @override
  Future<void> saveState(RecoveryState state) async {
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
