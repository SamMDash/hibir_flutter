# Scrollable Header Modernization Plan

This document tracks the application of the unified scrollable header pattern (from `ProtocolDetailScreen`) across all non-main screens and calculators in HIBIR.

## Design Pattern Specification

The header follows the **Protocol Detail Screen** collapsible `SliverAppBar` architecture:

```dart
CustomScrollView(
  slivers: [
    SliverAppBar(
      expandedHeight: 140,
      pinned: true,
      backgroundColor: cs.surface,
      foregroundColor: cs.onSurface,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(
          60, 0, AppTheme.spaceLg, AppTheme.spaceMd,
        ),
        title: Text(
          '<Title>',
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
                <SpecialtyColor>.withAlpha(30),
                cs.surface,
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                60, AppTheme.spaceSm, AppTheme.spaceLg, 0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spaceMd,
                      vertical: AppTheme.spaceXs,
                    ),
                    decoration: BoxDecoration(
                      color: <SpecialtyColor>.withAlpha(30),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    child: Text(
                      '<Emoji> <Category>',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: <SpecialtyColor>,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spaceXs),
                  Text(
                    '<Subtitle or Guideline Reference>',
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
    // Content wrapped in SliverPadding / SliverToBoxAdapter / SliverList
  ],
)
```

Key features:
1. **Left offset (60px)** in both `titlePadding` and `background` `Padding` to prevent overlap with the back navigation button.
2. **Specialty indicator color badge** with emoji and category label.
3. **Guideline / Clinical Subtitle** with auto-ellipsis.
4. **Hero gradient background** fading into `colorScheme.surface`.
5. **No text double-underline artifacts** using proper `DefaultTextStyle` / `Material(type: MaterialType.transparency)`.

---

## Screen Checklist

### 1. OB/GYN Calculators & Protocol Reference (Completed)
- [x] `lib/screens/protocols/protocol_detail_screen.dart` (Reference implementation)
- [x] `lib/screens/calculators/obgyn/gestational_age_calculator.dart`
- [x] `lib/screens/calculators/obgyn/bishop_score_calculator.dart`
- [x] `lib/screens/calculators/obgyn/mgso4_protocol_calculator.dart`

---

### 2. Internal Medicine Calculators (Completed)
- [x] `lib/screens/calculators/calculator_screen.dart` (Generic engine for CURB-65, CHA2DS2-VASc, DKA Protocol)
- [x] `lib/screens/calculators/medicine/egfr_crcl_calculator.dart`
- [x] `lib/screens/calculators/medicine/sofa_calculator.dart`
- [x] `lib/screens/calculators/medicine/vasopressor_calculator.dart`
- [x] `lib/screens/calculators/medicine/wells_score_calculator.dart`

---

### 3. Pediatrics & Neonatology Calculators (Completed)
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

---

### 4. Surgery & Emergency Calculators (Completed)
- [x] `lib/screens/calculators/surgery/alvarado_score_calculator.dart`
- [x] `lib/screens/calculators/surgery/braden_calculator.dart`
- [x] `lib/screens/calculators/surgery/gcs_calculator.dart`
- [x] `lib/screens/calculators/surgery/parkland_calculator.dart`
- [x] `lib/screens/calculators/surgery/rabies_pep_calculator.dart`
- [x] `lib/screens/calculators/surgery/triage_calculator.dart`

---

### 5. Formulary, Lab & Content Screens (Completed)
- [x] `lib/screens/formulary/drug_formulary_screen.dart`
- [x] `lib/screens/formulary/drug_detail_screen.dart`
- [x] `lib/screens/lab_interpretation_screen.dart`
- [x] `lib/screens/content/content_centre_screen.dart`

---

### 6. Clinical Ward, EHR & Utility Screens (Completed)
- [x] `lib/screens/ward_round/patient_list_screen.dart`
- [x] `lib/screens/ward_round/patient_detail_screen.dart`
- [x] `lib/screens/ehr/patient_chart_screen.dart`
- [x] `lib/screens/history_screen.dart`
- [x] `lib/screens/about_screen.dart`

---

## Excluded Main Hub Screens (Per Specification)
- `lib/screens/favorites_screen.dart`
- `lib/screens/obgyn_screen.dart`
- `lib/screens/pediatrics_screen.dart`
- `lib/screens/protocols/clinical_protocols_screen.dart`
- `lib/screens/medicine_screen.dart`
- `lib/screens/surgery_screen.dart`
- `lib/screens/growth_assessment_screen.dart`
