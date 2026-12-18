import 'package:audioplayers/audioplayers.dart';

/// Shared local audio playback for card and other mini-games.
class AudioService {
  AudioService._();

  static final AudioService instance = AudioService._();

  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _voicePlayer = AudioPlayer();
  bool isMuted = false;

  Future<void> setMuted(bool muted) async {
    isMuted = muted;
    if (muted) await stopAll();
  }

  Future<void> playSfx(String fileName) async {
    await _play(_sfxPlayer, 'audio/sfx/$fileName');
  }

  Future<void> playVoice(String fileName) async {
    await _play(_voicePlayer, 'audio/voices/$fileName');
  }

  Future<void> stopVoice() => _voicePlayer.stop();

  Future<void> stopAll() async {
    await Future.wait([_sfxPlayer.stop(), _voicePlayer.stop()]);
  }

  Future<void> _play(AudioPlayer player, String assetPath) async {
    if (isMuted) return;
    try {
      await player.stop();
      await player.play(AssetSource(assetPath));
    } catch (_) {
      // A missing/unavailable optional audio asset should not interrupt gameplay.
    }
  }

  Future<void> dispose() async {
    await Future.wait([_sfxPlayer.dispose(), _voicePlayer.dispose()]);
  }
}
