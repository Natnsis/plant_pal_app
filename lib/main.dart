import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forui/forui.dart';

import 'routes.dart';
import 'theme/forui_theme.dart';
import 'theme/tokens.dart';

/// Run with `--dart-define=CATALOG=true` to open the screen catalog.
const _catalog = bool.fromEnvironment('CATALOG');

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const PlantPalApp());
}

final _foruiTheme = buildForuiTheme();

class PlantPalApp extends StatelessWidget {
  const PlantPalApp({super.key, this.initialRoute});

  /// Overrides the start screen (tests, deep links).
  final String? initialRoute;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PlantPal',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    localizationsDelegates: FLocalizations.localizationsDelegates,
    supportedLocales: FLocalizations.supportedLocales,
    // forui theme + toaster wrap every route.
    builder: (context, child) => FTheme(
      data: _foruiTheme,
      child: FToaster(child: child!),
    ),
    initialRoute: initialRoute ?? (_catalog ? R.catalog : R.splash),
    // Start on exactly the requested route, without '/' (the splash) under it.
    onGenerateInitialRoutes: (name) => [
      onGenerateRoute(RouteSettings(name: name)),
    ],
    onGenerateRoute: onGenerateRoute,
  );
}
