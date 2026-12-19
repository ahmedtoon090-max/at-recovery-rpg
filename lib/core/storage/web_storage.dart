import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/home/domain/quit_porn_models.dart';
import 'recovery_storage.dart';

/// SharedPreferences-backed JSON storage for Web builds (v9 schema).
class WebRecoveryStorage implements RecoveryStorage {
  static const _stateKey = 'atp_guild_hero_v9';
  static const _metaPrefix = 'atp_guild_meta_v9_';
  static const _legacyThemeResetKey = 'v9_theme_reset_done';
  SharedPreferences? _prefs;

  @override
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    if (prefs.getBool(_legacyThemeResetKey) != true) {
      await prefs.setString('theme_id', 'retro_rpg_guild');
      await prefs.remove('selected_theme');
      await prefs.remove('atp_theme_id');
      await prefs.setBool(_legacyThemeResetKey, true);
    }
  }

  SharedPreferences get _requirePrefs {
    final p = _prefs;
    if (p == null) throw StateError('WebRecoveryStorage not initialized');
    return p;
  }

  @override
  Future<GuildHeroState?> loadHeroState() async {
    final raw = _requirePrefs.getString(_stateKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return GuildHeroState.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveHeroState(GuildHeroState state) async {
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
