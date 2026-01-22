import 'package:graphy/src/role/audio/audio_player_interface.dart';

AudioPlayerInterface createPlayer(String id) =>
    throw UnsupportedError('Cannot create an audio player on this platform.');
