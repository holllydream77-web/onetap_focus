import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/constants.dart';
import '../l10n/app_localizations.dart';
import '../services/app_services.dart';
import '../services/purchase_service.dart';

/// Screen 3: settings + subscription (paywall).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  SubscriptionPlan _plan = SubscriptionPlan.annual;
  bool _busy = false;

  static const Map<String, String> _languageNames = {
    'en': 'English',
    'ja': '日本語',
    'ko': '한국어',
  };

  Future<void> _run(Future<PurchaseResult> Function() action) async {
    setState(() => _busy = true);
    final result = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    final l10n = AppLocalizations.of(context);
    final message = switch (result) {
      PurchaseResult.success => l10n.purchaseSuccess,
      PurchaseResult.cancelled => l10n.purchaseCancelled,
      PurchaseResult.notConfigured => l10n.purchaseNotConfigured,
      PurchaseResult.nothingToRestore => l10n.restoreNothing,
      PurchaseResult.error => l10n.purchaseError,
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openUrl(String url) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).linkOpenFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final services = ServiceScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([services.settings, services.purchases]),
          builder: (context, _) {
            final purchases = services.purchases;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Language (applies immediately, persisted).
                Text(l10n.language, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: [
                    for (final code in AppConstants.supportedLanguageCodes)
                      ButtonSegment(
                        value: code,
                        label: Text(_languageNames[code] ?? code),
                      ),
                  ],
                  selected: {services.settings.locale.languageCode},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) =>
                      services.settings.setLanguage(s.first),
                ),
                const SizedBox(height: 32),

                // Subscription / paywall.
                Text(l10n.proTitle, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  l10n.proDescription,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                if (purchases.isPro)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.verified_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(l10n.proActive),
                    ),
                  )
                else ...[
                  _PlanTile(
                    title: l10n.planMonthly,
                    price: l10n.pricePerMonth(purchases.monthlyPrice),
                    selected: _plan == SubscriptionPlan.monthly,
                    onTap: () =>
                        setState(() => _plan = SubscriptionPlan.monthly),
                  ),
                  const SizedBox(height: 8),
                  _PlanTile(
                    title: l10n.planAnnual,
                    price: l10n.pricePerYear(purchases.annualPrice),
                    badge: l10n.bestValue,
                    selected: _plan == SubscriptionPlan.annual,
                    onTap: () =>
                        setState(() => _plan = SubscriptionPlan.annual),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: _busy
                          ? null
                          : () => _run(() => purchases.purchase(_plan)),
                      child: Text(l10n.subscribe),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                // Required by App Store review.
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: _busy ? null : () => _run(purchases.restore),
                    child: Text(l10n.restorePurchases),
                  ),
                ),
                const SizedBox(height: 16),
                // Auto-renewal notice (required by store review).
                Text(
                  l10n.autoRenewNotice,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => _openUrl(LegalLinks.privacyPolicyUrl),
                      child: Text(l10n.privacyPolicy),
                    ),
                    TextButton(
                      onPressed: () => _openUrl(LegalLinks.termsOfUseUrl),
                      child: Text(l10n.termsOfUse),
                    ),
                  ],
                ),
                // Debug builds only: lets you test Pro behaviour without keys.
                // Overrides Pro in memory only (not persisted, resets on restart).
                if (kDebugMode) ...[
                  const Divider(height: 32),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('[DEBUG] Pro 상태 전환'),
                    value: purchases.isPro,
                    onChanged: purchases.debugSetPro,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.title,
    required this.price,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String price;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    Text(price),
                  ],
                ),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badge!,
                    style: TextStyle(color: scheme.onPrimary, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
