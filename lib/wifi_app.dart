import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/preferences.dart';
import 'core/theme.dart';
import 'features/wifi/domain/network_repository.dart';
import 'features/wifi/presentation/settings_page.dart';
import 'features/wifi/presentation/wifi_controller.dart';
import 'features/wifi/presentation/wifi_home.dart';
import 'features/wifi/presentation/wifi_widgets.dart';
import 'l10n/app_localizations.dart';

class WifiApp extends StatefulWidget {
  const WifiApp({required this.services, super.key});
  final GetIt services;

  @override
  State<WifiApp> createState() => _WifiAppState();
}

class _WifiAppState extends State<WifiApp> {
  final _router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const WifiHome()),
      GoRoute(path: '/settings', builder: (_, _) => const WifiSettingsPage()),
    ],
    errorBuilder: (_, _) => const WifiHome(),
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => widget.services<AppPreferences>()),
      ChangeNotifierProvider(
        create: (_) =>
            WifiController(widget.services<NetworkRepository>())..load(),
      ),
    ],
    child: Consumer<AppPreferences>(
      builder: (context, preferences, _) => MaterialApp.router(
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
        theme: wifiTheme(Brightness.light),
        darkTheme: wifiTheme(Brightness.dark),
        themeMode: preferences.theme,
        locale: Locale(preferences.language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        onGenerateTitle: (context) => context.strings.appTitle,
      ),
    ),
  );
}
