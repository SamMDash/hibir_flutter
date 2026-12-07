import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/models/patient.dart';
import 'package:hibir/screens/ehr/patient_chart_screen.dart';
import 'package:hibir/screens/ward_round/patient_detail_screen.dart';
import 'package:hibir/screens/ward_round/patient_list_screen.dart';
import 'package:hibir/widgets/hibir_glass_components.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('Ward Round patient list keeps glass chrome in its database fallback state',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(home: PatientListScreen()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Ward Round'), findsOneWidget);
    expect(find.byType(HibirGlassSurface), findsOneWidget);
    expect(find.text('Failed to load patients'), findsOneWidget);
  });

  testWidgets('Patient Chart keeps glass chrome in its database fallback state',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(home: PatientChartScreen(patientId: 'test')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Patient Chart'), findsOneWidget);
    expect(find.byType(HibirGlassSurface), findsOneWidget);
  });

  testWidgets('Patient Detail renders glass actions and task fallback',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    const patient = Patient(
      id: 1,
      name: 'Test Patient',
      age: 42,
      sex: 'Female',
      location: 'Ward 3, Bed 5',
      diagnosis: 'Pneumonia',
    );

    await tester.pumpWidget(
      const MaterialApp(home: PatientDetailScreen(patient: patient)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Test Patient'), findsOneWidget);
    expect(find.byType(HibirGlassSurface), findsWidgets);
    expect(find.byType(HibirGlassActionButton), findsAtLeastNWidgets(2));
    expect(find.textContaining('Error loading tasks:'), findsOneWidget);
  });
}
