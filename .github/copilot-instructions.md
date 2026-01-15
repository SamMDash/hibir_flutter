# Hibir Medical Flutter App - AI Assistant Guidelines

## Project Overview
**Hibir** is a medical calculator Flutter application providing OB/GYN, Internal Medicine, Surgery, and Pediatrics clinical tools with **Ethiopian calendar integration** and **WHO growth standards** for accurate assessments.

### Key Purpose & Context
- Multi-specialty medical reference/calculator app (not a medical record system)
- Ethiopian calendar support is a core feature (dates use Ethiopian calendar natively)
- Growth assessments use official WHO LMS (Lambda-Mu-Sigma) methodology with JSON data files
- Responsive UI supporting mobile (bottom navigation) and desktop (navigation rail)

---

## Architecture & Data Flow

### Core Components

**1. Ethiopian Calendar System** (`lib/models/ethiopian_date.dart`)
- Custom `EthiopianDate` class handles all date calculations using Julian Day Number epoch
- Not compatible with Gregorian `DateTime` - always convert explicitly
- Ethiopian months are Amharic names (13 months: 12 × 30 days + Pagume 5/6 days)
- **Why this matters**: Medical dates in Ethiopia must use Ethiopian calendar for local relevance; LNMP/EDD calculations depend on this

**2. Gestational Age (GA) Calculator** (`lib/utils/ga_calculator.dart`)
- Calculates GA from LNMP (Last Normal Menstrual Period) using Ethiopian dates
- Returns `GACalculationResult` with weeks, months, trimester, preterm/term classifications
- **Key detail**: Distinguishes between "while pregnant" (no DOD) vs "after delivery" classifications (with DOD)
- Preterm classifications follow WHO standards (extremely <28w, very <32w, moderate/late 32-37w)

**3. WHO Growth Standards Service** (`lib/services/growth_data_service.dart`)
- Loads JSON datasets from `assets/growth_data/` (HCFA, WFA, LHFA, WFH measurements)
- Uses **LMS interpolation** for exact data point matches and linear interpolation for missing data
- Calculates Z-scores and percentiles with error function approximation
- **Clinical integration**: Returns `GrowthAssessment` with severity levels (Normal/Mild Risk/Moderate/Severe)
- **Color coding**: Severity mapped to UI colors for clinical decision support

**4. Screen-Provider Pattern** (`lib/screens/obgyn_screen.dart`, etc.)
- Each screen (ObGyn, Medicine, Surgery, Pediatrics) uses `ChangeNotifierProvider` for state
- Screens create providers inline; no centralized state management
- Provider classes hold calculation logic and UI state together

**5. Responsive Navigation** (`lib/widgets/main_navigation.dart`)
- Adapts at 900px width: NavigationRail (wide) vs BottomNavigationBar (mobile)
- 5 main sections (ObGyn, IM, Surgery, Pediatrics, About)

---

## Developer Workflows

### Setup (First Time)
```bash
bash .devcontainer/setup.sh  # Installs Flutter, Android SDK, Java 21
flutter doctor              # Verify installation
flutter pub get             # Get dependencies
```

### Common Commands
```bash
flutter run                        # Run app on default device
flutter run -d web                 # Run on web (for testing responsive UI)
flutter clean && flutter pub get   # Clean state if issues arise
flutter test                       # Run unit tests (test/*.dart)
flutter build apk                  # Build Android app
```

### Testing Pattern
- Tests use `flutter_test` with `testWidgets()` for Flutter widget tests
- Minimal test coverage currently; add to `test/` directory
- Example: `neonate_growth_calculator_test.dart` shows basic widget building checks
- Run tests with: `flutter test` (watches test/ directory)

---

## Project-Specific Patterns & Conventions

### Calculator Widget Structure
**Key Pattern**: Pediatrics calculators use `StatefulWidget` (not Provider):
```dart
// Typical pediatrics calculator (e.g., HCFACalculator, ApgarCalculator)
class HCFACalculator extends StatefulWidget {
  @override
  State<HCFACalculator> createState() => _HCFACalculatorState();
}

class _HCFACalculatorState extends State<HCFACalculator> {
  // Manages state, calculations, and results display
}
```
**Why**: Pediatrics tools are embedded sub-screens within `PediatricsScreen`, so they manage their own state directly rather than through a Provider. Main screens (ObGyn) use `ChangeNotifierProvider` for complex multi-step calculations.

### Ethiopian Date Handling
**Pattern**: Always use `EthiopianDate` for medical dates; convert Gregorian only when needed:
```dart
// Correct:
final lnmp = EthiopianDate(year: 2016, month: 1, day: 15);
final ga = GAUtils.calculateGA(lnmp, EthiopianDate.now());

// Wrong:
final lnmp = DateTime(2023, 9, 15); // Don't use Gregorian internally
```

### Growth Data Service Caching
The service auto-caches loaded JSON files in `_cache` static map to avoid reloading. **Do not**:
- Create new `GrowthDataService` instances per call
- Load the same measurement type multiple times without using the service
- Modify cache directly; let service manage it

### WHO Percentile Calculation
Uses two methods (try SD-based first, fallback to Z-score):
```dart
double? percentile = calculatePercentileFromSD(measurement, dataPoint);
if (percentile == null) {
  zScore = calculateZScore(measurement, dataPoint.l, dataPoint.m, dataPoint.s);
  percentile = zToPercentile(zScore);
}
```
**Why**: SD values in JSON are exact WHO percentiles; Z-score fallback for interpolated points.

### Styling & Theme
- All colors defined in `lib/constants/theme.dart` (don't hardcode color values)
- Material 3 design with `ColorScheme.fromSeed`
- Professional medical color palette: muted blue-greys (not bright colors)
- Theme auto-responds to system dark/light mode
- Specialty colors (obgynColor, medicineColor, etc.) all map to blue-grey variations

### Provider Pattern for State
Screens create local providers with `ChangeNotifierProvider`:
```dart
class ObGynScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ObGynProvider(),
      child: const ObGynView(),
    );
  }
}
```
**No Redux/GetX/Riverpod**: Keep state management simple and local to screens.

---

## Critical Files & Integration Points

| File | Purpose | Key Classes/Functions |
|------|---------|----------------------|
| `lib/models/ethiopian_date.dart` | Ethiopian calendar | `EthiopianDate`, `.fromGregorian()`, `.toGregorian()` |
| `lib/utils/ga_calculator.dart` | GA & EDD calculations | `GAUtils.calculateGA()`, `GACalculationResult` |
| `lib/services/growth_data_service.dart` | WHO growth data & assessments | `GrowthDataService.assessGrowth()`, `GrowthAssessment` |
| `lib/constants/theme.dart` | App theming | `AppTheme.lightTheme`, `AppTheme.darkTheme` |
| `lib/screens/obgyn_screen.dart` | Main OB/GYN calculator | `ObGynProvider`, calculation UI |
| `lib/screens/calculators/pediatrics/` | Pediatrics tools (GA, growth, APGAR) | StatefulWidget calculators |
| `lib/widgets/main_navigation.dart` | App routing & navigation | Responsive nav switch at 900px |
| `lib/widgets/ethiopian_calendar_picker.dart` | Date selection widget | `EthiopianCalendarPicker` |
| `assets/growth_data/*.json` | WHO anthropometric data | HCFA, WFA, LHFA, WFH by sex |
| `pubspec.yaml` | Dependencies | `provider` (state), `flutter_lints` (linting) |

---

## External Dependencies & Their Roles
- **provider**: State management for calculator screens
- **flutter_lints**: Code quality (uses standard Flutter best practices)
- **url_launcher**: For external links (web, email)
- **http**: Future-proofing for API calls (currently unused)
- **flutter_launcher_icons / flutter_native_splash**: Build-time icon/splash generation

---

## Common Gotchas & Solutions

**Issue**: "Unexpected symbol when working with dates"  
**Fix**: Check if you're mixing `DateTime` (Gregorian) with `EthiopianDate`. Always explicitly convert:
```dart
final ethiopianNow = EthiopianDate.fromGregorian(DateTime.now());
```

**Issue**: Growth calculation percentiles seem off  
**Fix**: Verify correct JSON file is loaded (HCFA for head circumference, WFA for weight-for-age, etc.). Check sex string case:
```dart
// Correct: "male" or "female" (lowercase)
final data = await GrowthDataService.getLMSValues("male", ageInDays, "hcfa");
```

**Issue**: Theme colors look wrong in dark mode  
**Fix**: Don't override theme colors directly; use `Theme.of(context).colorScheme` and let Material 3 handle dark mode.

**Issue**: UI doesn't adapt between mobile/desktop  
**Fix**: Check responsive threshold in `main_navigation.dart` (900px width). Use `MediaQuery.of(context).size.width` for layout decisions.

---

## Adding New Features

### Adding a New Calculator
1. Create screen in `lib/screens/` with `ChangeNotifierProvider`
2. Define provider with calculation methods
3. Add route to `main_navigation.dart` navigation destinations
4. Use theme colors from `AppTheme` constants
5. For date inputs: use `EthiopianDate` and `EthiopianCalendarPicker` widget

### Adding Growth Standards Data
1. Place JSON file in `assets/growth_data/` (e.g., `newMetricBoys.json`)
2. Add filename mapping to `GrowthDataService._getFilename()`
3. Ensure JSON has `Day` (or `Height` for WFH) + `L`, `M`, `S`, `SD*` fields
4. Test interpolation with edge cases (min/max ages)

---

## Questions to Ask Before Starting
- **Date calculations**: Is this Ethiopian or Gregorian calendar context?
- **Growth assessments**: Which WHO measurement type? (HCFA=head circumference, WFA=weight-for-age, etc.)
- **UI responsiveness**: Does this feature need mobile/desktop variants?
- **Localization**: Should output support Amharic text/dates (see `EthiopianDate.monthAmharic`)?
