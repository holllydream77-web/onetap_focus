# OneTap Focus

One-tap focus timer with ambient sounds. Flutter (iOS + Android), local-only storage,
dark mode by default, English / Japanese / Korean.

## Structure
- `lib/screens/` – timer, stats, settings & paywall (3 screens)
- `lib/services/` – audio, timer, storage, notifications, ads, purchases (RevenueCat stub)
- `lib/config/constants.dart` – AdMob ids, RevenueCat keys/product ids, presets, storage keys
- `lib/config/sounds.dart` – sound list (free / premium) and asset file names
- `lib/l10n/` – ARB files (`flutter gen-l10n` generates `app_localizations*.dart`)

## TODO before release
1. Add real sound files to `assets/sounds/` (see README.txt there).
2. Replace AdMob TEST ids in `lib/config/constants.dart`, `AndroidManifest.xml`, `ios/Runner/Info.plist`.
3. Add `purchases_flutter`, set RevenueCat keys in `constants.dart`, implement `purchase_service.dart`.
4. iOS builds need a Mac with Xcode (`cd ios && pod install`).
