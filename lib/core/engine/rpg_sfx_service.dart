import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

enum RpgSfx {
  hit('audio/sword_slash.wav'),
  criticalHit('audio/critical_hit.wav'),
  spellCast('audio/spell_cast.wav'),
  breath('audio/breath_inhale.wav'),
  breathExhale('audio/breath_exhale.wav'),
  chest('audio/chest_open.wav'),
  levelUp('audio/level_up.wav'),
  bossDefeat('audio/boss_defeat.wav'),
  tapGlass('audio/tap_glass.wav'),
  tap8Bit('audio/tap_8bit.wav'),
  chiptune('audio/chiptune_blip.wav');

  const RpgSfx(this.assetPath);
  final String assetPath;
}

enum AmbientSoundscape {
  campfire('Warm Campfire', 'audio/ambient_campfire.wav'),
  rain('Night Rain', 'audio/ambient_rain.wav'),
  brownNoise('Deep Brown Noise', 'audio/ambient_brown_noise.wav');

  const AmbientSoundscape(this.label, this.assetPath);
  final String label;
  final String assetPath;
}

/// Offline RPG SFX + ambient grounding soundscape player.
class RpgSfxService {
  RpgSfxService({this.testSilent = false});

  final bool testSilent;
  AudioPlayer? _sfxPlayer;
  AudioPlayer? _ambientPlayer;
  AmbientSoundscape? _activeAmbient;

  AmbientSoundscape? get activeAmbient => _activeAmbient;

  bool get _hasBinding {
    try {
      ServicesBinding.instance;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> play(RpgSfx sfx, {required bool enabled, bool retroMode = false}) async {
    if (!enabled || testSilent || !_hasBinding) return;
    final actual = retroMode && sfx == RpgSfx.tapGlass ? RpgSfx.tap8Bit : sfx;
    try {
      _sfxPlayer ??= AudioPlayer();
      await _sfxPlayer!.setReleaseMode(ReleaseMode.stop);
      await _sfxPlayer!.play(AssetSource(actual.assetPath), volume: 0.55);
    } catch (_) {
      // Headless/unsupported audio target — fail silently.
    }
  }

  Future<void> startAmbient(AmbientSoundscape soundscape, {double volume = 0.42}) async {
    _activeAmbient = soundscape;
    if (testSilent || !_hasBinding) return;
    try {
      _ambientPlayer ??= AudioPlayer();
      await _ambientPlayer!.setReleaseMode(ReleaseMode.loop);
      await _ambientPlayer!.play(AssetSource(soundscape.assetPath), volume: volume);
    } catch (_) {
      // Fail silently on unsupported audio host.
    }
  }

  Future<void> stopAmbient() async {
    _activeAmbient = null;
    try {
      await _ambientPlayer?.stop();
    } catch (_) {}
  }

  void dispose() {
    _sfxPlayer?.dispose();
    _ambientPlayer?.dispose();
  }
}
