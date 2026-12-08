import 'package:material_ui/material_ui.dart';

import '../config/sounds.dart';
import '../l10n/app_localizations.dart';
import 'sound_labels.dart';

/// Sound selection chips. Premium sounds show a lock until unlocked.
class SoundChips extends StatelessWidget {
  const SoundChips({
    super.key,
    required this.selected,
    required this.isPro,
    required this.onSelected,
    required this.onLockedTap,
  });

  final FocusSound selected;
  final bool isPro;
  final ValueChanged<FocusSound> onSelected;
  final VoidCallback onLockedTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final sound in FocusSound.values)
          _chip(context, l10n, sound, locked: sound.isPremium && !isPro),
      ],
    );
  }

  Widget _chip(
    BuildContext context,
    AppLocalizations l10n,
    FocusSound sound, {
    required bool locked,
  }) {
    return ChoiceChip(
      label: Text(soundLabel(l10n, sound)),
      avatar: locked ? const Icon(Icons.lock_outline, size: 16) : null,
      selected: !locked && selected == sound,
      showCheckmark: false,
      onSelected: (_) => locked ? onLockedTap() : onSelected(sound),
    );
  }
}
