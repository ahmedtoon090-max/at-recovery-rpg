import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/home/domain/rpg_models.dart';
import 'recovery_storage.dart';

class WebRecoveryStorage implements RecoveryStorage {
  static const _stateKey = 'atp_rpg_v11';
  static const _metaPrefix = 'atp_meta_v11_';
  static const _resetKey = 'v11_theme_reset_done';
  SharedPreferences? _prefs;

  @override
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    if (prefs.getBool(_resetKey) != true) {
      await prefs.setString('theme_id', 'snes_day');
      await prefs.setBool(_resetKey, true);
    }
  }

  SharedPreferences get _requirePrefs {
    final p = _prefs;
    if (p == null) throw StateError('WebRecoveryStorage not initialized');
    return p;
  }

  @override
  Future<RpgHeroState?> loadState() async {
    final raw = _requirePrefs.getString(_stateKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return RpgHeroState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveState(RpgHeroState state) async {
    await _requirePrefs.setString(_stateKey, jsonEncode(state.toJson()));
    await _requirePrefs.setString('theme_id', state.themeId);
  }

  @override
  Future<String?> getMeta(String key) async =>
      _requirePrefs.getString('$_metaPrefix$key');

  @override
  Future<void> setMeta(String key, String? value) async {
    if (value == null) {
      await _requirePrefs.remove('$_metaPrefix$key');
    } else {
      await _requirePrefs.setString('$_metaPrefix$key', value);
    }
  }
}
