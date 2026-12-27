import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

/// Offline calming ambient loop player + 16-bit retro SFX player.
class CalmAudioService {
  AudioPlayer? _ambientPlayer;
  AudioPlayer? _sfxPlayer;
  Timer? _sleepTimer;
  String? _activeTrackId;
  bool _isPlaying = false;
  bool sfxEnabled = true;

  String? get activeTrackId => _activeTrackId;
  bool get isPlaying => _isPlaying;

  Future<void> playSfx(String assetPath) async {
    if (!sfxEnabled) return;
    try {
      _sfxPlayer ??= AudioPlayer();
      await _sfxPlayer!.setReleaseMode(ReleaseMode.stop);
      await _sfxPlayer!.play(AssetSource(assetPath));
    } catch (_) {}
  }

  Future<void> playTrack(String id, String assetPath, {int? sleepMinutes}) async {
    _sleepTimer?.cancel();
    _ambientPlayer ??= AudioPlayer();
    try {
      await _ambientPlayer!.setReleaseMode(ReleaseMode.loop);
      await _ambientPlayer!.play(AssetSource(assetPath));
      _activeTrackId = id;
      _isPlaying = true;
      if (sleepMinutes != null && sleepMinutes > 0) {
        _sleepTimer = Timer(Duration(minutes: sleepMinutes), stop);
      }
    } catch (_) {
      _isPlaying = false;
    }
  }

  Future<void> stop() async {
    _sleepTimer?.cancel();
    try {
      await _ambientPlayer?.stop();
    } catch (_) {}
    _isPlaying = false;
    _activeTrackId = null;
  }

  Future<void> dispose() async {
    _sleepTimer?.cancel();
    try {
      await _ambientPlayer?.dispose();
      await _sfxPlayer?.dispose();
    } catch (_) {}
    _ambientPlayer = null;
    _sfxPlayer = null;
  }
}
