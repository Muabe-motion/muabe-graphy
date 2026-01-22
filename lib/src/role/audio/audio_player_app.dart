import 'package:graphy/src/role/audio/audio_player_common.dart';
import 'package:graphy/src/role/audio/audio_player_interface.dart';
import 'package:just_audio/just_audio.dart';

AudioPlayerInterface createPlayer(String id) {
  return JustAudioPlayerWrapper(
    AudioPlayer(handleAudioSessionActivation: false),
  );
}
