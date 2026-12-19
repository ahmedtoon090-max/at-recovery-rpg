import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

enum CalmTrack {
  softRain('Soft Rain', 'audio/soft_rain.wav'),
  brownNoise('Deep Brown Noise', 'audio/deep_brown_noise.wav'),
  warmHum('Warm Night Hum', 'audio/warm_night_hum.wav');

  const CalmTrack(this.label, this.assetPath);
  final String label;
  final String assetPath;
}

/// 100% offline calm ambient audio loop player for Panic & Sleep.
class CalmAudioService {
  CalmAudioService({this.testSilent = false});

  final bool testSilent;
  AudioPlayer? _player;
  CalmTrack? _active;

  CalmTrack? get activeTrack => _active;

  bool get _hasBinding {
    try {
      ServicesBinding.instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> toggle(CalmTrack track) async {
    if (_active == track) {
      await stop();
      return;
    }
    _active = track;
    if (testSilent || !_hasBinding) return;
    try {
      _player ??= AudioPlayer();
      await _player!.setReleaseMode(ReleaseMode.loop);
      await _player!.play(AssetSource(track.assetPath), volume: 0.45);
    } catch (_) {}
  }

  Future<void> stop() async {
    _active = null;
    if (testSilent || !_hasBinding) return;
    try {
      await _player?.stop();
    } catch (_) {}
  }

  void dispose() {
    _player?.dispose();
  }
}
