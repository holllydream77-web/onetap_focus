/// Sound catalogue.
///
/// Each sound has an [FocusSound.id] (used for storage / ids) and a file
/// extension. To swap a file format later (e.g. rain.wav -> rain.mp3), just
/// put the new file in assets/sounds/ and change that one `ext:` value below
/// (or drop it to use [SoundConfig.defaultExtension]).
///
/// All 8 sounds are generated .wav files (tools/gen_*.py). brown/pink/white
/// noise are final; TODO(audio): replace the placeholders rain, fireplace,
/// cafe, waves and forest with real CC0 recordings (e.g. .mp3 -> set ext).
/// Missing files are handled gracefully by AudioService.
class SoundConfig {
  SoundConfig._();

  static const String assetDir = 'assets/sounds/';

  /// Extension used by sounds that don't set their own `ext:`.
  static const String defaultExtension = 'mp3';
}

enum FocusSound {
  brownNoise('brown_noise', ext: 'wav', isPremium: false),
  rain('rain', ext: 'wav', isPremium: false),
  fireplace('fireplace', ext: 'wav', isPremium: true),
  cafe('cafe', ext: 'wav', isPremium: true),
  waves('waves', ext: 'wav', isPremium: true),
  forest('forest', ext: 'wav', isPremium: true),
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