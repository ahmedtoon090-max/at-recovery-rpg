import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

/// Offline calming loop audio player with optional sleep timer.
class CalmAudioService {
  AudioPlayer? _player;
  Timer? _sleepTimer;
  String? _activeTrackId;
  bool _isPlaying = false;

  String? get activeTrackId => _activeTrackId;
  bool get isPlaying => _isPlaying;

  Future<void> playTrack(String id, String assetPath, {int? sleepMinutes}) async {
    _sleepTimer?.cancel();
    _player ??= AudioPlayer();
    try {
      await _player!.setReleaseMode(ReleaseMode.loop);
      await _player!.play(AssetSource(assetPath));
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
      await _player?.stop();
    } catch (_) {}
    _isPlaying = false;
    _activeTrackId = null;
  }

  Future<void> dispose() async {
    _sleepTimer?.cancel();
    try {
      await _player?.dispose();
    } catch (_) {}
    _player = null;
  }
}
