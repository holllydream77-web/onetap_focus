/// Sound catalogue.
///
/// Each sound has an [FocusSound.id] (used for storage / ids) and a file
/// extension. To swap a file format later (e.g. rain.wav -> rain.mp3), just
/// put the new file in assets/sounds/ and change that one `ext:` value below
/// (or drop it to use [SoundConfig.defaultExtension]).
///
/// brown/pink/white noise are generated .wav files (tools/gen_*.py).
/// rain, fireplace, cafe, waves and forest are CC0 field recordings as
/// looped .mp3 (sources/licenses: tools/sound_licenses.txt).
/// Missing files are handled gracefully by AudioService.
class SoundConfig {
  SoundConfig._();

  static const String assetDir = 'assets/sounds/';

  /// Extension used by sounds that don't set their own `ext:`.
  static const String defaultExtension = 'mp3';
}

enum FocusSound {
  brownNoise('brown_noise', ext: 'wav', isPremium: false),
  rain('rain', ext: 'mp3', isPremium: false),
  fireplace('fireplace', ext: 'mp3', isPremium: true),
  cafe('cafe', ext: 'mp3', isPremium: true),
  waves('waves', ext: 'mp3', isPremium: true),
  forest('forest', ext: 'mp3', isPremium: true),
  pinkNoise('pink_noise', ext: 'wav', isPremium: true),
  whiteNoise('white_noise', ext: 'wav', isPremium: true);

  const FocusSound(
    this.id, {
    this.ext = SoundConfig.defaultExtension,
    required this.isPremium,
  });

  final String id;
  final String ext;
  final bool isPremium;

  String get fileName => '$id.$ext';

  String get assetPath => '${SoundConfig.assetDir}$fileName';

  static FocusSound fromId(String? id) => FocusSound.values.firstWhere(
    (s) => s.id == id,
    orElse: () => FocusSound.brownNoise,
  );
}