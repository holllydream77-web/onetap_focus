import '../config/sounds.dart';
import '../l10n/app_localizations.dart';

String soundLabel(AppLocalizations l10n, FocusSound sound) => switch (sound) {
  FocusSound.brownNoise => l10n.soundBrownNoise,
  FocusSound.rain => l10n.soundRain,
  FocusSound.fireplace => l10n.soundFireplace,
  FocusSound.cafe => l10n.soundCafe,
  FocusSound.waves => l10n.soundWaves,
  FocusSound.forest => l10n.soundForest,
  FocusSound.pinkNoise => l10n.soundPinkNoise,
  FocusSound.whiteNoise => l10n.soundWhiteNoise,
};
