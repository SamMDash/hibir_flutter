/// Calculation helpers for the local pediatric maintenance-fluid workflow.
///
/// These calculations reproduce the 100/50/20 and 4/2/1 methods and the
/// maintenance mixture described in the supplied Ethiopian reference.
/// They do not determine whether a fluid is clinically appropriate.
class MaintenanceFluidMath {
  MaintenanceFluidMath._();

  static double dailyRequirement(double weightKg) {
    if (!weightKg.isFinite || weightKg <= 0) {
      throw ArgumentError.value(weightKg, 'weightKg');
    }
    if (weightKg <= 10) return weightKg * 100;
    if (weightKg <= 20) return 1000 + (weightKg - 10) * 50;
    return (1500 + (weightKg - 20) * 20).clamp(0, 2400).toDouble();
  }

  static double hourlyRequirement(double weightKg) {
    if (!weightKg.isFinite || weightKg <= 0) {
      throw ArgumentError.value(weightKg, 'weightKg');
    }
    if (weightKg <= 10) return weightKg * 4;
    if (weightKg <= 20) return 40 + (weightKg - 10) * 2;
    return (60 + (weightKg - 20)).clamp(0, 100).toDouble();
  }

  /// Prepares D10 from two stock dextrose concentrations.
  /// Concentrations are expressed as percentage values (e.g. 5, 40).
  static Map<String, double> prepareDextrose({
    required double finalVolumeMl,
    required double stockA,
    required double stockB,
    double target = 10,
  }) {
    if (finalVolumeMl <= 0 ||
        !finalVolumeMl.isFinite ||
        stockA < target ||
        stockB > target ||
        stockA <= stockB) {
      throw ArgumentError('The selected stocks cannot produce the target concentration.');
    }
    final aVolume = finalVolumeMl * (target - stockB) / (stockA - stockB);
    return {
      'stockA': aVolume,
      'stockB': finalVolumeMl - aVolume,
    };
  }

  /// PDF recipe: one-third NS + two-thirds D10.
  /// D10 can be made from D5+D40 or NS+D40.
  static Map<String, double> maintenanceRecipe({
    required double finalVolumeMl,
    required bool makeD10WithNs,
  }) {
    if (!finalVolumeMl.isFinite || finalVolumeMl <= 0) {
      throw ArgumentError.value(finalVolumeMl, 'finalVolumeMl');
    }
    if (makeD10WithNs) {
      // 1/3 NS + 2/3 (3/4 NS + 1/4 D40)
      return {
        'NS': finalVolumeMl * 5 / 6,
        'D40': finalVolumeMl / 6,
      };
    }
    // 1/3 NS + 2/3 (6/7 D5 + 1/7 D40)
    return {
      'NS': finalVolumeMl / 3,
      'D5': finalVolumeMl * 4 / 7,
      'D40': finalVolumeMl * 2 / 21,
    };
  }

  /// Conversion of an existing bag to the PDF maintenance recipe.
  /// Returns the volume to retain, withdraw, and replace.
  static Map<String, double> convertBag({
    required double bagVolumeMl,
    required String baseFluid,
    required bool makeD10WithNs,
  }) {
    if (!bagVolumeMl.isFinite || bagVolumeMl <= 0) {
      throw ArgumentError.value(bagVolumeMl, 'bagVolumeMl');
    }
    final recipe = baseFluid == 'D10'
        ? <String, double>{'NS': bagVolumeMl / 3, 'D10': bagVolumeMl * 2 / 3}
        : maintenanceRecipe(
            finalVolumeMl: bagVolumeMl,
            makeD10WithNs: makeD10WithNs,
          );
    final fraction = recipe[baseFluid];
    if (fraction == null || fraction <= 0) {
      throw ArgumentError('The selected base fluid is not part of this preparation route.');
    }
    // maintenanceRecipe already returns absolute component volumes in mL.
    // Do not multiply its retained component by the bag volume a second time.
    final retain = fraction;
    return {
      'retainMl': retain,
      'withdrawMl': bagVolumeMl - retain,
      ...{
        for (final entry in recipe.entries)
          if (entry.key != baseFluid) entry.key: entry.value,
      },
    };
  }

  static double dropsPerMinute({
    required double volumeMl,
    required double durationHours,
    required double dropFactor,
  }) {
    if (volumeMl < 0 ||
        durationHours <= 0 ||
        dropFactor <= 0 ||
        !volumeMl.isFinite ||
        !durationHours.isFinite ||
        !dropFactor.isFinite) {
      throw ArgumentError('Enter a positive duration and drop factor, and a valid volume.');
    }
    return volumeMl * dropFactor / (durationHours * 60);
  }
}
