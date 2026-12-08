import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../config/constants.dart';
import '../l10n/app_localizations.dart';
import '../services/ad_service.dart';

/// Fixed area reserved at the bottom of the screen for an AdMob banner.
/// Shows a quiet placeholder until (or unless) a banner loads.
class AdBannerSlot extends StatefulWidget {
  const AdBannerSlot({super.key, required this.hidden});

  /// True for Pro users (no ads).
  final bool hidden;

  @override
  State<AdBannerSlot> createState() => _AdBannerSlotState();
}

class _AdBannerSlotState extends State<AdBannerSlot> {
  BannerAd? _banner;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _maybeLoad();
  }

  @override
  void didUpdateWidget(AdBannerSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hidden && _banner != null) {
      _banner?.dispose();
      _banner = null;
      _loaded = false;
    } else if (!widget.hidden && _banner == null) {
      _maybeLoad();
    }
  }

  void _maybeLoad() {
    if (widget.hidden || !AdConfig.adsEnabled || !AdService.isInitialized) {
      return;
    }
    _banner = AdService.createBanner(
      onLoaded: () {
        if (mounted) setState(() => _loaded = true);
      },
      onFailed: () {
        if (mounted) {
          setState(() {
            _banner = null;
            _loaded = false;
          });
        }
      },
    )..load();
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hidden) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final banner = _banner;
    return SizedBox(
      height: AdConfig.bannerHeight,
      width: double.infinity,
      child: banner != null && _loaded
          ? Center(
              child: SizedBox(
                width: banner.size.width.toDouble(),
                height: banner.size.height.toDouble(),
                child: AdWidget(ad: banner),
              ),
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              child: Center(
                child: Text(
                  AppLocalizations.of(context).adPlaceholder,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
    );
  }
}
