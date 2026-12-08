/// Sound catalogue.
///
/// TODO(audio): Add the real audio files to assets/sounds/ using the file
/// names below (or change [SoundConfig.fileExtension] / ids). Missing files
/// are handled gracefully by AudioService.
class SoundConfig {
  SoundConfig._();

  static const String assetDir = 'assets/sounds/';
  static const String fileExtension = 'mp3';
}

enum FocusSound {
  brownNoise('brown_noise', isPremium: false),
  rain('rain', isPremium: false),
  fireplace('fireplace', isPremium: true),
  cafe('cafe', isPremium: true),
  waves('waves', isPremium: true),
  forest('forest', isPremium: true),
  pinkNoise('pink_noise', isPremium: true),
  whiteNoise('white_noise', isPremium: true);

  const FocusSound(this.id, {required this.isPremium});

  final String id;
  final bool isPremium;

  String get assetPath =>
      '${SoundConfig.assetDir}$id.${SoundConfig.fileExtension}';

  static FocusSound fromId(String? id) => FocusSound.values.firstWhere(
    (s) => s.id == id,
    orElse: () => FocusSound.brownNoise,
  );
}
