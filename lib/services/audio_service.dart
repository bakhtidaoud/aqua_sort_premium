import 'package:audioplayers/audioplayers.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AudioService {
  static final AudioPlayer _musicPlayer = AudioPlayer();
  static final AudioPlayer _sfxPlayer = AudioPlayer();
  static final Box _settingsBox = Hive.box('settings');

  // Local Audio Assets
  static const String _bgMusicPath = 'sounds/midnight-ride-01a.mp3';
  static const String _clickSfxPath = 'sounds/button-1.mp3';
  static const String _pourSfxPath = 'sounds/lake-waves-01.mp3';
  static const String _winSfxPath = 'sounds/applause-01.mp3';

  static Future<void> init() async {
    _musicPlayer.setReleaseMode(ReleaseMode.loop);
    _updateMusicVolume();
  }

  static void _updateMusicVolume() {
    final double volume = _settingsBox.get('music_volume', defaultValue: 0.5);
    _musicPlayer.setVolume(volume);
  }

  static Future<void> startBackgroundMusic() async {
    final bool enabled = _settingsBox.get('music_enabled', defaultValue: true);
    if (enabled) {
      _updateMusicVolume();
      await _musicPlayer.play(AssetSource(_bgMusicPath));
    }
  }

  static Future<void> stopBackgroundMusic() async {
    await _musicPlayer.stop();
  }

  static Future<void> playClick() async {
    _playSfx(_clickSfxPath);
  }

  static Future<void> playPour() async {
    _playSfx(_pourSfxPath);
  }

  static Future<void> playWin() async {
    _playSfx(_winSfxPath);
  }

  static Future<void> _playSfx(String path) async {
    final bool enabled = _settingsBox.get('sfx_enabled', defaultValue: true);
    if (enabled) {
      await _sfxPlayer.play(AssetSource(path));
    }
  }

  /// Call this when settings change to update music state
  static void refreshSettings() {
    final bool enabled = _settingsBox.get('music_enabled', defaultValue: true);
    if (enabled) {
      if (_musicPlayer.state != PlayerState.playing) {
        startBackgroundMusic();
      } else {
        _updateMusicVolume();
      }
    } else {
      stopBackgroundMusic();
    }
  }
}
