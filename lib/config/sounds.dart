/// Sound catalogue.
///
/// Each sound has an [FocusSound.id] (used for storage / ids) and a file
/// extension. To swap a file format later (e.g. rain.wav -> rain.mp3), just
/// put the new file in assets/sounds/ and change that one `ext:` value below
/// (or drop it to use [SoundConfig.defaultExtension]).
///
/// brown_noise.wav / rain.wav are generated placeholders
/// (tools/gen_brown_noise.py, tools/gen_rain.py).
/// TODO(audio): add the remaining files (fireplace, cafe, waves, forest,
/// pink_noise, white_noise) to assets/sounds/. Missing files are handled
/// gracefully by AudioService.
class SoundConfig {
  SoundConfig._();

  static const String assetDir = 'assets/sounds/';

  /// Extension used by sounds that don't set their own `ext:`.
  static const String defaultExtension = 'mp3';
}

enum FocusSound {
  brownNoise('brown_noise', ext: 'wav', isPremium: false),
  rain('rain', ext: 'wav', isPremium: false),
  fireplace('fireplace', isPremium: true),
  cafe('cafe', isPremium: true),
  waves('waves', isPremium: true),
  forest('forest', isPremium: true),
  pinkNoise('pink_noise', isPremium: true),
  whiteNoise('white_noise', isPremium: true);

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