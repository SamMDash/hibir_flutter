# Liquid Glass Scrollable Header Modernization Plan

## Objective
Convert all screens, calculators, sheets, and hubs across the HIBIR clinical application to the modern scrollable collapsible header pattern pioneered in `ProtocolDetailScreen`. Ensure clean, 100% full-width styling (no elevated rectangular card stacks), flat surfaces (`elevation: 0`), and complete removal of yellow double-underline text artifacts.

---

## Architectural Standard: The Collapsible Header Pattern

Every screen uses a `CustomScrollView` with a pinned, collapsible `SliverAppBar` wrapped inside a `GlassScaffold`:

```dart
GlassScaffold(
  backgroundColor: cs.surface,
  body: Material(
    type: MaterialType.transparency,
    child: DefaultTextStyle(
      style: TextStyle(
        color: cs.onSurface,
        decoration: TextDecoration.none,
        fontFamily: theme.textTheme.bodyMedium?.fontFamily,
      ),
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140, // 188 when pinned TabBar or search bar is present
            pinned: true,
            backgroundColor: cs.surface,
            foregroundColor: cs.onSurface,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(60, 0, AppTheme.spaceLg, AppTheme.spaceMd),
              title: Text(
                'Screen Title',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      specialtyColor.withAlpha(30),
                      cs.surface,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(60, AppTheme.spaceSm, AppTheme.spaceLg, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spaceMd,
                            vertical: AppTheme.spaceXs,
                          ),
                          decoration: BoxDecoration(
                            color: specialtyColor.withAlpha(30),
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          ),
                          child: Text(
                            '🏷️ Category Badge',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: specialtyColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppTheme.spaceXs),
                        Text(
                          'Clinical Guideline or Standard Subtitle',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppTheme.spaceLg, AppTheme.spaceSm, AppTheme.spaceLg, AppTheme.spaceXxl),
            sliver: SliverToBoxAdapter(
              child: ...
            ),
          ),
        ],
      ),
    ),
  ),
)
```

### Key Rules
1. **Left offset (60dp)**: Applied to `titlePadding` and `FlexibleSpaceBar.background` padding so the back arrow button never overlaps badges or text.
2. **Category Indicator Badge**: Emits module context (e.g. `'🤰 Specialty Hub • Obstetrics & Gynecology'`).
3. **Full Width Layout**: 100% device width content with flat cards (`elevation: 0`, `color: cs.surfaceContainerLow` or transparent).
4. **No Double-Underlines**: All text roots wrapped in `DefaultTextStyle` without underline decorations.

---

## Complete File Inventory & Progress Checklist

### Part 1: OB/GYN & Clinical Protocols (Completed)
- [x] `lib/screens/protocols/protocol_detail_screen.dart` (Reference implementation)
- [x] `lib/screens/calculators/obgyn/gestational_age_calculator.dart`
- [x] `lib/screens/calculators/obgyn/bishop_score_calculator.dart`
- [x] `lib/screens/calculators/obgyn/mgso4_protocol_calculator.dart`
- [x] `lib/screens/obgyn_screen.dart` (Main OB/GYN Toolkit hub)
- [x] `lib/screens/protocols/clinical_protocols_screen.dart` (Main Protocols directory hub)
- [x] `lib/widgets/ethiopian_calendar_picker.dart` (Samsung-style picker dialog & trigger)

---

### Part 2: Internal Medicine (Completed)
- [x] `lib/screens/calculators/calculator_screen.dart` (Generic engine for CURB-65, CHA2DS2-VASc, DKA Protocol)
- [x] `lib/screens/calculators/medicine/egfr_crcl_calculator.dart`
- [x] `lib/screens/calculators/medicine/sofa_calculator.dart`
- [x] `lib/screens/calculators/medicine/vasopressor_calculator.dart`
- [x] `lib/screens/calculators/medicine/wells_score_calculator.dart`
- [x] `lib/screens/medicine_screen.dart` (Main Internal Medicine hub)
- [x] `lib/screens/calculators/medicine/cha2ds2_vasc_calculator.dart`
- [x] `lib/screens/calculators/medicine/curb65_calculator.dart`
- [x] `lib/screens/calculators/medicine/dka_protocol_calculator.dart`

---

### Part 3: Pediatrics & Neonatology (Completed)
- [x] `lib/screens/calculators/pediatrics/apgar_calculator.dart`
- [x] `lib/screens/calculators/pediatrics/comprehensive_growth_calculator.dart`
- [x] `lib/screens/calculators/pediatrics/dehydration_fluid_calculator.dart`
- [x] `lib/screens/calculators/pediatrics/ga_delivery_calculator.dart`
- [x] `lib/screens/calculators/pediatrics/hcfa_calculator.dart`
- [x] `lib/screens/calculators/pediatrics/lhfa_calculator.dart`
- [x] `lib/screens/calculators/pediatrics/maintenance_fluid_calculator.dart`
- [x] `lib/screens/calculators/pediatrics/neonate_growth_calculator.dart`
- [x] `lib/screens/calculators/pediatrics/pediatric_dosing_calculator.dart`
- [x] `lib/screens/calculators/pediatrics/sam_calculator.dart`
- [x] `lib/screens/calculators/pediatrics/wfa_calculator.dart`
- [x] `lib/screens/calculators/pediatrics/wfh_calculator.dart`
- [x] `lib/screens/pediatrics_screen.dart` (Main Pediatrics hub)
- [x] `lib/screens/growth_assessment_screen.dart` (Main Growth Assessment hub)

---

### Part 4: Surgery & Emergency (Completed)
- [x] `lib/screens/calculators/surgery/alvarado_score_calculator.dart`
- [x] `lib/screens/calculators/surgery/braden_calculator.dart`
- [x] `lib/screens/calculators/surgery/gcs_calculator.dart`
- [x] `lib/screens/calculators/surgery/parkland_calculator.dart`
- [x] `lib/screens/calculators/surgery/rabies_pep_calculator.dart`
- [x] `lib/screens/calculators/surgery/triage_calculator.dart`
- [x] `lib/screens/surgery_screen.dart` (Main Surgery hub)
- [x] `lib/widgets/emergency_hotlines_sheet.dart` (Emergency Hotlines bottom sheet)

---

### Part 5: Formulary, Lab & Content Screens (Completed)
- [x] `lib/screens/formulary/drug_formulary_screen.dart`
- [x] `lib/screens/formulary/drug_detail_screen.dart`
- [x] `lib/screens/lab_interpretation_screen.dart`
- [x] `lib/screens/content/content_centre_screen.dart`
- [x] `lib/widgets/content_provenance_panel.dart` (Source & review provenance metadata panel)

---

### Part 6: Clinical Ward, EHR, Navigation & Utility Screens (Completed)
- [x] `lib/screens/ward_round/patient_list_screen.dart`
- [x] `lib/screens/ward_round/patient_detail_screen.dart`
- [x] `lib/screens/ehr/patient_chart_screen.dart`
- [x] `lib/screens/history_screen.dart`
- [x] `lib/screens/about_screen.dart`
- [x] `lib/screens/favorites_screen.dart` (Main Bedside Favorites home)
- [x] `lib/widgets/main_navigation.dart` (Bottom tab bar & "All Modules" bottom sheet routing)
- [x] `lib/widgets/calendar_converter_sheet.dart` (Dual-calendar converter bottom sheet)
- [x] `lib/widgets/universal_search_delegate.dart` (Universal clinical search delegate)
- [x] `lib/widgets/welcome_screen.dart` (Welcome intro screen)
- [x] `lib/widgets/clinical_calculator_card.dart` (Flat clean card widget)
- [x] `lib/widgets/calculator_widgets.dart` (Common input & result cards)

