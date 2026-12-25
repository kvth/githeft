import 'package:path/path.dart' as p;

/// Where the player is in the audio playing now.
typedef AudioState = ({Duration position, Duration duration, bool playing, bool finished});

const AudioState stoppedAudio = (position: Duration.zero, duration: Duration.zero, playing: false, finished: false);

const _audioTypes = {
  '.m4a': 'audio/mp4',
  '.aac': 'audio/aac',
  '.mp3': 'audio/mpeg',
  '.ogg': 'audio/ogg',
  '.oga': 'audio/ogg',
  '.opus': 'audio/ogg',
  '.wav': 'audio/wav',
  '.flac': 'audio/flac',
  '.webm': 'audio/webm',
  '.3gp': 'audio/3gpp',
  '.amr': 'audio/amr',
};

/// Sound files, like recorded voice notes, by their name.
bool isAudioName(String name) => _audioTypes.containsKey(p.extension(name).toLowerCase());

/// The media type of a sound file by its name.
String audioMimeType(String name) => _audioTypes[p.extension(name).toLowerCase()] ?? 'application/octet-stream';
