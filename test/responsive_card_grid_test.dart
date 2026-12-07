import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/widgets/responsive_card_grid.dart';

void main() {
  testWidgets('uses a single full-width column on phone layouts',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ResponsiveCardGrid(
            children: [
              SizedBox(height: 80, child: ColoredBox(color: Colors.red)),
              SizedBox(height: 80, child: ColoredBox(color: Colors.blue)),
            ],
          ),
        ),
      ),
    );

    final firstCard = tester.getSize(find.byKey(const ValueKey('responsive-card-0')));
    final secondCard = tester.getSize(find.byKey(const ValueKey('responsive-card-1')));
    expect(firstCard.width, closeTo(400, 1));
    expect(secondCard.width, closeTo(400, 1));
    expect(tester.getTopLeft(find.byKey(const ValueKey('responsive-card-1'))).dy,
        greaterThan(tester.getTopLeft(find.byKey(const ValueKey('responsive-card-0'))).dy));
  });

  testWidgets('uses two centered columns on tablet and desktop layouts',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ResponsiveCardGrid(
            children: [
              SizedBox(height: 80, child: ColoredBox(color: Colors.red)),
              SizedBox(height: 80, child: ColoredBox(color: Colors.blue)),
            ],
          ),
        ),
      ),
    );

    final first = find.byKey(const ValueKey('responsive-card-0'));
    final second = find.byKey(const ValueKey('responsive-card-1'));
    final firstSize = tester.getSize(first);
    final secondSize = tester.getSize(second);
    expect(firstSize.width, closeTo(494, 1));
    expect(secondSize.width, closeTo(494, 1));
    expect(tester.getTopLeft(second).dy, closeTo(tester.getTopLeft(first).dy, 1));
    expect(tester.getTopLeft(second).dx, greaterThan(tester.getTopLeft(first).dx));
  });

  testWidgets('constrains wide content to a readable maximum width',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1600, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ResponsiveCardGrid(
            children: [
              SizedBox(height: 80, child: ColoredBox(color: Colors.red)),
              SizedBox(height: 80, child: ColoredBox(color: Colors.blue)),
            ],
          ),
        ),
      ),
    );

    final size = tester.getSize(
      find.byKey(const ValueKey('responsive-card-0')),
    );
    expect(size.width, closeTo(574, 1));
  });
}
