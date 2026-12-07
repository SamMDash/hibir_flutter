import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/constants/theme.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

void main() {
  group('HIBIR reusable Liquid Glass components', () {
    testWidgets('glass surface uses the package glass container', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: Center(
              child: HibirGlassSurface(
                child: Text('Floating controls'),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(HibirGlassSurface), findsOneWidget);
      expect(find.byType(GlassContainer), findsOneWidget);
      expect(find.text('Floating controls'), findsOneWidget);
    });

    testWidgets('glass action exposes its semantic label and action',
        (tester) async {
      var pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: HibirGlassActionButton(
                label: 'Open tools',
                tooltip: 'Open tools menu',
                icon: const Icon(Icons.grid_view_rounded),
                onPressed: () => pressed = true,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(GlassButton), findsOneWidget);
      expect(find.bySemanticsLabel('Open tools menu'), findsWidgets);
      await tester.tap(find.byType(GlassButton));
      await tester.pump();
      expect(pressed, isTrue);
    });

    testWidgets('disabled glass action does not invoke callback',
        (tester) async {
      var pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: HibirGlassActionButton(
                label: 'Unavailable',
                icon: const Icon(Icons.lock_outline),
                onPressed: () => pressed = true,
                enabled: false,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(GlassButton), findsOneWidget);
      await tester.tap(find.byType(GlassButton));
      await tester.pump();
      expect(pressed, isFalse);
    });
  });
}
