import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'constants/theme.dart';
import 'widgets/main_navigation.dart';
import 'services/favorites_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FavoritesService.instance.init();
  runApp(const HibirApp());
}

class HibirApp extends StatelessWidget {
  const HibirApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Set the status bar style (adapts to theme brightness)
    final lightOverlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: AppTheme.surfaceLight,
      systemNavigationBarIconBrightness: Brightness.dark,
    );
    // Apply light overlay by default; Flutter will update automatically per Theme
    SystemChrome.setSystemUIOverlayStyle(lightOverlay);

    return MaterialApp(
      title: 'HIBIR Medical',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const MainNavigationScreen(),
    );
  }
}
