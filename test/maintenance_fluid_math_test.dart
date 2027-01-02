import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/utils/maintenance_fluid_math.dart';

void main() {
  group('MaintenanceFluidMath', () {
    test('calculates the PDF 100/50/20 daily requirement', () {
      expect(MaintenanceFluidMath.dailyRequirement(27), closeTo(1640, 0.001));
    });

    test('keeps the separate hourly 4/2/1 method', () {
      expect(MaintenanceFluidMath.hourlyRequirement(27), closeTo(67, 0.001));
    });

    test('prepares the local recipe using D5 and D40', () {
      final result = MaintenanceFluidMath.maintenanceRecipe(
        finalVolumeMl: 1000,
        makeD10WithNs: false,
      );
      expect(result['NS'], closeTo(333.333, 0.01));
      expect(result['D5'], closeTo(571.429, 0.01));
      expect(result['D40'], closeTo(95.238, 0.01));
      expect(result.values.reduce((a, b) => a + b), closeTo(1000, 0.001));
    });

    test('prepares the local recipe using NS and D40', () {
      final result = MaintenanceFluidMath.maintenanceRecipe(
        finalVolumeMl: 1000,
        makeD10WithNs: true,
      );
      expect(result['NS'], closeTo(833.333, 0.01));
      expect(result['D40'], closeTo(166.667, 0.01));
      expect(result.values.reduce((a, b) => a + b), closeTo(1000, 0.001));
    });

    test('converts a 1000 mL NS bag without changing final volume', () {
      final result = MaintenanceFluidMath.convertBag(
        bagVolumeMl: 1000,
        baseFluid: 'NS',
        makeD10WithNs: true,
      );
      expect(result['retainMl'], closeTo(833.333, 0.01));
      expect(result['withdrawMl'], closeTo(166.667, 0.01));
      expect(result['D40'], closeTo(166.667, 0.01));
    });

    test('converts an existing D10 bag to the local maintenance mixture', () {\n      final result = MaintenanceFluidMath.convertBag(\n        bagVolumeMl: 1000, baseFluid: 'D10', makeD10WithNs: false,\n      );\n      expect(result['retainMl'], closeTo(666.667, 0.01));\n      expect(result['withdrawMl'], closeTo(333.333, 0.01));\n      expect(result['NS'], closeTo(333.333, 0.01));\n    });\n\n    test('calculates drop rate using the selected drop factor', () {
      expect(
        MaintenanceFluidMath.dropsPerMinute(
          volumeMl: 1000,
          durationHours: 10,
          dropFactor: 20,
        ),
        closeTo(33.333, 0.01),
      );
    });
  });
}
