import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';
import 'constants/theme.dart';
import 'widgets/main_navigation.dart';
import 'services/favorites_service.dart';
import 'providers/theme_provider.dart';
import 'providers/content_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FavoritesService.instance.init();
  await LiquidGlassWidgets.initialize();

  runApp(
    LiquidGlassWidgets.wrap(
      brightnessResolver: Theme.maybeBrightnessOf,
      adaptiveQuality: true,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => ContentProvider()),
        ],
        child: const HibirApp(),
      ),
    ),
  );
}

class HibirApp extends StatelessWidget {
  const HibirApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    // The system UI overlay style is now handled by the MaterialApp theme.
    // The theme's appBarTheme.systemOverlayStyle will be used, which adapts to brightness.

    return MaterialApp(
      title: 'HIBIR Medical',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const MainNavigationScreen(),
    );
  }
}
