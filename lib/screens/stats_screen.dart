import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/app_services.dart';
import '../widgets/weekly_bar_chart.dart';

/// Screen 2: focus stats (today + last 7 days).
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final storage = ServiceScope.of(context).storage;
    final theme = Theme.of(context);
    final now = DateTime.now();
    final todayMinutes = storage.minutesOn(now);
    final todaySessions = storage.sessionCountOn(now);
    final week = storage.lastDaysMinutes(7, now: now);
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final dayFormat = DateFormat.E(localeTag);
    final labels = List.generate(7, (i) {
      final day = DateTime(now.year, now.month, now.day - (6 - i));
      return dayFormat.format(day);
    });
    final weekTotal = week.fold(0, (a, b) => a + b);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.statsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.todayFocus, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      l10n.minutesValue(todayMinutes),
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.sessionsCount(todaySessions),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.last7Days, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      l10n.weekTotal(weekTotal),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    WeeklyBarChart(values: week, labels: labels),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
