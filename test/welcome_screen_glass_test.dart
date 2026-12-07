import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';
import 'package:hibir/widgets/welcome_screen.dart';

void main() {
  testWidgets('welcome screen uses glass surface and glass continue action',
      (tester) async {
    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: WelcomeScreen(onComplete: () => completed = true),
      ),
    );
    await tester.pump();

    expect(find.byType(HibirGlassSurface), findsOneWidget);
    expect(find.byType(HibirGlassActionButton), findsOneWidget);

    await tester.tap(find.byType(HibirGlassActionButton));
    expect(completed, isTrue);

    // Complete the screen's existing auto-dismiss timer to leave no pending
    // asynchronous work at the end of the widget test.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
  });
}
