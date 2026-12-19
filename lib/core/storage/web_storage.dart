import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/home/domain/seed_models.dart';
import 'recovery_storage.dart';

class WebRecoveryStorage implements RecoveryStorage {
  SharedPreferences? _prefs;

  Future<SharedPreferences> _ensurePrefs() async =>
      _prefs ??= await SharedPreferences.getInstance();

  @override
  Future<void> init() async {
    await _ensurePrefs();
  }

  @override
  Future<SeedUserState?> loadUserState() async {
    final prefs = await _ensurePrefs();
    final raw = prefs.getString('atp_seed_user_state_v7');
    if (raw == null || raw.isEmpty) return null;
    try {
      return SeedUserState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveUserState(SeedUserState state) async {
    final prefs = await _ensurePrefs();
    await prefs.setString('atp_seed_user_state_v7', jsonEncode(state.toJson()));
  }

  @override
  Future<String?> getMeta(String key) async {
    final prefs = await _ensurePrefs();
    return prefs.getString('atp_meta_$key');
  }

  @override
  Future<void> setMeta(String key, String? value) async {
    final prefs = await _ensurePrefs();
    if (value == null) {
      await prefs.remove('atp_meta_$key');
    } else {
      await prefs.setString('atp_meta_$key', value);
    }
  }
}
