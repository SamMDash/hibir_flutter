import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:provider/provider.dart';
import 'constants/theme.dart';
import 'constants/glass_theme_extension.dart';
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

    return MaterialApp(
      title: 'HIBIR Medical',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      builder: (context, child) {
        final lightTokens = HibirGlassTheme.light;
        final darkTokens = HibirGlassTheme.dark;

        final lightGlass = GlassThemeVariant.light.copyWith(
          settings: GlassThemeVariant.light.settings?.copyWith(
            glassColor: lightTokens.surfaceTint,
            blur: lightTokens.blurSigma,
            thickness: lightTokens.thickness,
            lightIntensity: lightTokens.lightIntensity,
            ambientStrength: lightTokens.ambientStrength,
            refractiveIndex: lightTokens.refractiveIndex,
            saturation: lightTokens.saturation,
            chromaticAberration: lightTokens.chromaticAberration,
          ),
          borderRadius: lightTokens.chromeRadius,
          glowColors: const GlassGlowColors(
            primary: AppTheme.primaryColor,
            success: AppTheme.successColor,
            warning: AppTheme.warningColor,
            danger: AppTheme.errorColor,
            info: AppTheme.infoColor,
          ),
        );
        final darkGlass = GlassThemeVariant.dark.copyWith(
          settings: GlassThemeVariant.dark.settings?.copyWith(
            glassColor: darkTokens.surfaceTint,
            blur: darkTokens.blurSigma,
            thickness: darkTokens.thickness,
            lightIntensity: darkTokens.lightIntensity,
            ambientStrength: darkTokens.ambientStrength,
            refractiveIndex: darkTokens.refractiveIndex,
            saturation: darkTokens.saturation,
            chromaticAberration: darkTokens.chromaticAberration,
          ),
          borderRadius: darkTokens.chromeRadius,
          glowColors: const GlassGlowColors(
            primary: AppTheme.primaryColor,
            success: AppTheme.successColor,
            warning: AppTheme.warningColor,
            danger: AppTheme.errorColor,
            info: AppTheme.infoColor,
          ),
        );

        return GlassTheme(
          data: GlassThemeData(light: lightGlass, dark: darkGlass),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const MainNavigationScreen(),
    );
  }
}
