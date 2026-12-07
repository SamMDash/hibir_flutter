import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

void main() {
  testWidgets('glass dialog preserves title, content and actions',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => HibirGlassDialog(
                  title: const Text('Confirm reset'),
                  content: const Text('Clear all calculator inputs?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ),
              child: const Text('Open dialog'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();

    expect(find.byType(HibirGlassDialog), findsOneWidget);
    expect(find.byType(HibirGlassSurface), findsOneWidget);
    expect(find.text('Confirm reset'), findsOneWidget);
    expect(find.text('Clear all calculator inputs?'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(HibirGlassDialog), findsNothing);
  });
}
