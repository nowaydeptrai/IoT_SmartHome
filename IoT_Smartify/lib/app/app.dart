import 'package:flutter/material.dart';
import 'routes/route_names.dart';
import 'routes/app_router.dart';
import 'theme/app_theme.dart';

class SmartifyApp extends StatelessWidget {
  const SmartifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smartify Clone',
      theme: AppTheme.lightTheme,
      // We only want light mode for this UI clone
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
      initialRoute: RouteNames.auth,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
