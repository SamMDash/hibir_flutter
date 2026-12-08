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


    testWidgets(
      'high contrast uses opaque outlined surfaces and accessible material actions',
      (tester) async {
        var pressed = false;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(400, 800),
                highContrast: true,
                disableAnimations: true,
              ),
              child: Scaffold(
                body: Column(
                  children: [
                    const HibirGlassSurface(
                      child: Text('Readable clinical chrome'),
                    ),
                    HibirGlassActionButton(
                      label: 'Open tools',
                      icon: const Icon(Icons.grid_view_rounded),
                      width: 32,
                      height: 32,
                      onPressed: () => pressed = true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(GlassContainer), findsNothing);
        expect(find.text('Readable clinical chrome'), findsOneWidget);
        expect(find.byType(FilledButton), findsOneWidget);
        expect(tester.getSize(find.byType(FilledButton)).width,
            greaterThanOrEqualTo(48));
        expect(tester.getSize(find.byType(FilledButton)).height,
            greaterThanOrEqualTo(48));

        final tickerMode = tester.widget<TickerMode>(
          find.ancestor(
            of: find.byType(FilledButton),
            matching: find.byType(TickerMode),
          ).first,
        );
        expect(tickerMode.enabled, isFalse);

        await tester.tap(find.byType(FilledButton));
        await tester.pump();
        expect(pressed, isTrue);
      },
    );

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
