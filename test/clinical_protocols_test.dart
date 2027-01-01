import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/data/protocol_data.dart';
import 'package:hibir/models/protocol_model.dart';
import 'package:hibir/screens/protocols/clinical_protocols_screen.dart';
import 'package:hibir/screens/protocols/protocol_detail_screen.dart';

import 'package:hibir/services/content_repository.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

class _FakeContentRepository extends ContentRepository {
  @override
  Future<List<ClinicalProtocol>> getProtocols() async => ProtocolData.all;
}

void main() {
  group('Clinical Protocols Data & Model Tests', () {
    test('ProtocolData contains 26 high-priority conditions', () {
      expect(ProtocolData.all.length, equals(26));
    });

    test('Covers all 5 categories with appropriate distribution', () {
      final categories = ProtocolData.all.map((p) => p.category).toSet();
      expect(categories, containsAll(ProtocolCategory.values));

      final infectious =
          ProtocolData.all.where((p) => p.category == ProtocolCategory.infectious);
      final obgyn =
          ProtocolData.all.where((p) => p.category == ProtocolCategory.obgyn);
      final pediatrics =
          ProtocolData.all.where((p) => p.category == ProtocolCategory.pediatrics);
      final medicine =
          ProtocolData.all.where((p) => p.category == ProtocolCategory.medicine);
      final surgery =
          ProtocolData.all.where((p) => p.category == ProtocolCategory.surgery);

      expect(infectious.length, equals(7));
      expect(obgyn.length, equals(5));
      expect(pediatrics.length, equals(4));
      expect(medicine.length, equals(5));
      expect(surgery.length, equals(5));
    });

    test('All protocols have complete clinical sections', () {
      for (final p in ProtocolData.all) {
        expect(p.id.isNotEmpty, isTrue, reason: 'ID should not be empty');
        expect(p.title.isNotEmpty, isTrue, reason: '${p.id} missing title');
        expect(p.subtitle.isNotEmpty, isTrue, reason: '${p.id} missing subtitle');
        expect(p.presentation.isNotEmpty, isTrue,
            reason: '${p.id} missing presentation');
        expect(p.investigations.primaryLevel.isNotEmpty, isTrue,
            reason: '${p.id} missing primary investigations');
        expect(p.management.bullets.isNotEmpty, isTrue,
            reason: '${p.id} missing management');
        expect(p.treatment.regimens.isNotEmpty, isTrue,
            reason: '${p.id} missing treatment regimens');
        expect(p.referralCriteria.isNotEmpty, isTrue,
            reason: '${p.id} missing referral criteria');
      }
    });

    test('Category extensions provide proper labels and emojis', () {
      expect(ProtocolCategory.infectious.label, 'Infectious Disease');
      expect(ProtocolCategory.infectious.emoji, '🦠');
      expect(ProtocolCategory.obgyn.label, 'ObGyn');
      expect(ProtocolCategory.pediatrics.label, 'Pediatrics');
      expect(ProtocolCategory.medicine.label, 'Internal Medicine');
      expect(ProtocolCategory.surgery.label, 'Surgery & Trauma');
    });
  });

  group('Clinical Protocols Screen UI Tests', () {
    testWidgets('Renders ClinicalProtocolsScreen with search and filter chips',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: ClinicalProtocolsScreen(contentRepository: _FakeContentRepository())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Clinical Protocols'), findsOneWidget);
      expect(find.byType(SearchBar), findsOneWidget);
      expect(find.byType(HibirHeaderBackdrop), findsOneWidget);
      expect(find.byType(HibirGlassSurface), findsAtLeastNWidgets(2));
      expect(find.byType(HibirGlassActionButton), findsNWidgets(6));
      expect(find.text('All'), findsOneWidget);
      expect(find.text('🦠 Infectious Disease'), findsOneWidget);
      expect(find.text('Malaria'), findsWidgets);

      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is HibirGlassActionButton &&
              widget.tooltip == 'Show Pediatrics protocols',
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is HibirGlassActionButton &&
              widget.tooltip == 'Pediatrics selected',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Search query filters protocols list', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: ClinicalProtocolsScreen(contentRepository: _FakeContentRepository())),
      );
      await tester.pumpAndSettle();

      final searchBar = find.byType(SearchBar);
      await tester.enterText(searchBar, 'Appendicitis');
      await tester.pumpAndSettle();

      expect(find.text('Acute Appendicitis'), findsOneWidget);
      expect(find.text('Malaria'), findsNothing);
    });



    testWidgets('empty protocol search uses a glass empty-state panel',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ClinicalProtocolsScreen(
            contentRepository: _FakeContentRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(SearchBar), 'no matching protocol');
      await tester.pumpAndSettle();

      expect(find.text('No protocols found'), findsOneWidget);
      expect(find.byType(HibirHeaderBackdrop), findsOneWidget);
      expect(find.byType(HibirGlassSurface), findsAtLeastNWidgets(3));
    });

    testWidgets('ProtocolDetailScreen renders all sections', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final sample = ProtocolData.all.first;
      await tester.pumpWidget(
        MaterialApp(home: ProtocolDetailScreen(protocol: sample)),
      );
      await tester.pumpAndSettle();

      expect(find.text(sample.title), findsOneWidget);
      expect(find.text('Clinical Presentation'), findsOneWidget);
      expect(find.text('Investigations (Ix)'), findsOneWidget);
      expect(find.text('Management (Mx)'), findsOneWidget);
      expect(find.text('Treatment (Tx)'), findsOneWidget);
      expect(find.text('Referral Criteria'), findsOneWidget);
    });

    testWidgets('Protocol section disclosure uses a semantic Liquid Glass control', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final sample = ProtocolData.all.first;
      await tester.pumpWidget(
        MaterialApp(home: ProtocolDetailScreen(protocol: sample)),
      );
      await tester.pumpAndSettle();

      final expandControl = find.byType(HibirGlassActionButton).first;
      expect(expandControl, findsOneWidget);
      expect(
        find.descendant(
          of: expandControl,
          matching: find.byIcon(Icons.keyboard_arrow_down_rounded),
        ),
        findsOneWidget,
      );

      await tester.tap(expandControl);
      await tester.pumpAndSettle();

      expect(find.byType(MarkdownBody), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(HibirGlassActionButton).first,
          matching: find.byIcon(Icons.keyboard_arrow_up_rounded),
        ),
        findsOneWidget,
      );
    });

    testWidgets('ProtocolDetailScreen sections are collapsed by default and expand on tap', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 2400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final sample = ProtocolData.all.first;
      await tester.pumpWidget(
        MaterialApp(home: ProtocolDetailScreen(protocol: sample)),
      );
      await tester.pumpAndSettle();

      // Contents are initially collapsed
      expect(find.byType(MarkdownBody), findsNothing);

      // Tapping on Clinical Presentation expands it
      await tester.tap(find.text('Clinical Presentation'));
      await tester.pumpAndSettle();

      expect(find.byType(MarkdownBody), findsOneWidget);
    });
  });
}
