import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/widgets/responsive_sliver_padding.dart';

void main() {
  testWidgets('preserves mobile insets on narrow screens', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              ResponsiveSliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: SizedBox(
                    key: ValueKey('content'),
                    height: 100,
                    child: ColoredBox(color: Colors.blue),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const ValueKey('content'))).width,
        closeTo(368, 1));
  });

  testWidgets('centers and caps sliver content on wide screens',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              ResponsiveSliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: SizedBox(
                    key: ValueKey('content'),
                    height: 100,
                    child: ColoredBox(color: Colors.blue),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const ValueKey('content'))).width,
        closeTo(960, 1));
    expect(tester.getTopLeft(find.byKey(const ValueKey('content'))).dx,
        closeTo(120, 1));
  });
}
