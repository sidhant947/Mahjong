import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static bool isAudioEnabled = true;
  static final Map<String, AudioPlayer> _players = {};
  static final AudioContext _audioContext = AudioContextConfig(
    focus: AudioContextConfigFocus.mixWithOthers,
    respectSilence: true,
  ).build();

  static Future<void> playTileMatch() async {
    await _playEffect('audio/tile_match.mp3');
  }

  static Future<void> playLevelClear() async {
    await _playEffect('audio/level_clear.mp3');
  }

  static Future<void> _playEffect(String assetPath) async {
    if (!isAudioEnabled) return;

    var player = _players[assetPath];
    final isNew = player == null;
    player ??= _players[assetPath] = AudioPlayer();

    try {
      if (isNew) {
        await player.setAudioContext(_audioContext);
        await player.setPlayerMode(PlayerMode.lowLatency);
      } else {
        await player.stop();
      }
      await player.play(AssetSource(assetPath));
    } catch (_) {
      _players.remove(assetPath);
      player.dispose().catchError((_) {});
    }
  }

  static void dispose() {
    for (final player in _players.values.toList()) {
      player.dispose().catchError((_) {});
    }
    _players.clear();
  }
}
