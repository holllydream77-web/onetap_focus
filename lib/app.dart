import 'package:material_ui/material_ui.dart';

import 'config/theme.dart';
import 'l10n/app_localizations.dart';
import 'screens/timer_screen.dart';
import 'services/app_services.dart';

class OneTapFocusApp extends StatelessWidget {
  const OneTapFocusApp({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return ServiceScope(
      services: services,
      child: ListenableBuilder(
        listenable: services.settings,
        builder: (context, _) => MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          // Dark mode by default.
          themeMode: ThemeMode.dark,
          locale: services.settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const TimerScreen(),
        ),
      ),
    );
  }
}
