# HIBIR UI Modernization Plan

## Objective

Create a consistent, modern cross-platform medical UI for HIBIR using Material 3 foundations and `liquid_glass_widgets` for navigation chrome and interactive surfaces. Preserve clinical readability, Ethiopian calendar workflows, calculator behavior, accessibility, and responsive mobile/desktop layouts.

This plan is implementation-ready and intentionally staged. Each phase ends with a runnable validation step before the next phase begins.

## Package Decision

### Selected package: `liquid_glass_widgets`

Recommended version at research time: `1.8.1`

Why it fits HIBIR:

- Declares Android, iOS, Web, Windows, macOS, and Linux support.
- Requires Flutter `>=3.41.0`; this workspace currently runs Flutter `3.47.4` and Dart `3.13.3`.
- Provides a complete widget system rather than only a shader surface:
  - `GlassScaffold`, `GlassAppBar`, `GlassTabBar`, `GlassToolbar`
  - `GlassCard`, `GlassContainer`, `GlassGroupedSection`, `GlassListTile`
  - `GlassButton`, `GlassIconButton`, `GlassChip`, `GlassSwitch`, `GlassSlider`
  - `GlassTextField`, `GlassSearchBar`, `GlassPicker`, `GlassFormField`
  - `GlassDialog`, `GlassSheet`, `GlassModalSheet`, menus, popovers, and toasts
- Uses platform-appropriate rendering: shader/refraction where supported and a graceful blur/tint fallback elsewhere.
- Includes adaptive quality, reduced-motion handling, reduced-transparency behavior, keyboard focus, screen-reader semantics, and RTL support.
- Has no external package dependencies beyond Flutter itself.
- Strongest adoption signal among the candidates checked: 331 pub.dev likes and 160/160 pub points at research time.

### Alternatives considered

| Package | Decision | Reason |
|---|---|---|
| `flutter_liquid_glasses` | Do not select as the app-wide foundation | Very interesting and technically faithful, but new with only 2 pub.dev likes and focused more on low-level Impeller glass surfaces. Web uses a fallback. It can be reconsidered for a focused premium surface later. |
| `liquid_glass_easy` | Do not select as the primary foundation | Strong shader and morph demonstrations, but the package metadata does not declare platforms and it is less conservative for a clinical app-wide rollout. Good candidate for a later isolated experiment. |
| `liquid_glass_flutter` | Do not select | Older/simple package, lower pub points, and less complete widget coverage. |
| `flutter_liquid_glass` | Do not select | Older/simple package with low adoption and no declared platform metadata. |

Research sources:

- [liquid_glass_widgets on pub.dev](https://pub.dev/packages/liquid_glass_widgets)
- [liquid_glass_widgets repository](https://github.com/sdegenaar/liquid_glass_widgets)
- [flutter_liquid_glasses repository](https://github.com/losewayy/flutter_liquid_glasses)
- [liquid_glass_easy repository](https://github.com/AhmeedGamil/liquid_glass_easy)
- [liquid_glass_flutter on pub.dev](https://pub.dev/packages/liquid_glass_flutter)
- [flutter_liquid_glass on pub.dev](https://pub.dev/packages/flutter_liquid_glass)

## Design Rules

1. **Glass is navigation chrome, not clinical content.** Use it for app bars, bottom navigation, desktop navigation chrome, floating actions, filters, controls, sheets, menus, and dialogs.
2. **Clinical content remains opaque.** Calculator input cards, result cards, protocol text, drug tables, patient data, charts, and dense lists must retain solid high-contrast surfaces.
3. **One surface language.** Use one spacing scale, one radius scale, one elevation/border language, and the same selected/pressed/focus states across every specialty.
4. **Color communicates clinical meaning.** Keep specialty and severity colors stable. Glass tint must never replace warning, error, normal, or risk colors.
5. **Responsive by layout, not by shrinking.** Mobile uses bottom navigation and stacked content; wide layouts use navigation rail/sidebar and constrained readable content widths.
6. **Accessibility is a release requirement.** Preserve labels, tooltips, minimum tap targets, keyboard navigation, focus visibility, contrast, reduced motion, and reduced transparency behavior.
7. **Performance is explicit.** Avoid many overlapping blur layers. Prefer one glass scaffold/chrome layer per region, use adaptive quality, and profile Web plus low-end mobile.
8. **No clinical behavior changes.** UI work must not change calculations, Ethiopian date conversion, WHO LMS data, drug data, protocol content, FHIR models, or persistence behavior.

## Implementation Sequence

### Phase 0: Baseline and dependency spike

Files:

- [pubspec.yaml](../pubspec.yaml)
- [lib/main.dart](../lib/main.dart)
- [lib/constants/theme.dart](../lib/constants/theme.dart)
- [lib/widgets/main_navigation.dart](../lib/widgets/main_navigation.dart)

Work:

- Add `liquid_glass_widgets` at the selected compatible version.
- Run `flutter pub get`.
- Initialize shaders before `runApp`.
- Wrap the app with `LiquidGlassWidgets.wrap` using `Theme.maybeBrightnessOf` so app theme mode and glass brightness agree.
- Enable adaptive quality and retain the app's existing light/dark theme provider.
- Define a small app-level glass configuration in the theme layer rather than scattering package constants through screens.
- Record baseline screenshots and frame behavior at mobile, tablet, desktop, light, dark, and reduced-motion settings before replacing surfaces.

Validation:

- `flutter pub get`
- `flutter analyze`
- `flutter test`
- App launches on Web and one native target.

### Phase 1: Design tokens and theme foundation

Primary files:

- [lib/constants/theme.dart](../lib/constants/theme.dart)
- [lib/main.dart](../lib/main.dart)

Supporting files to audit for hardcoded styling:

- [lib/widgets/calculator_widgets.dart](../lib/widgets/calculator_widgets.dart)
- [lib/widgets/hibir_logo.dart](../lib/widgets/hibir_logo.dart)
- [lib/widgets/content_provenance_panel.dart](../lib/widgets/content_provenance_panel.dart)
- [lib/widgets/safety/clinical_safety_shell.dart](../lib/widgets/safety/clinical_safety_shell.dart)

Work:

- Establish semantic tokens for background, content surface, elevated surface, glass surface, outline, text, disabled, focus, success, warning, error, and specialty accents.
- Normalize light and dark color schemes around accessible contrast instead of one-off literal colors.
- Define spacing, corner radii, content max widths, minimum tap target, and standard section gaps.
- Normalize `TextTheme` and verify Nyala/SpaceMono usage is intentional and legible in medical data contexts.
- Configure app-wide themes for app bars, cards, buttons, inputs, chips, dialogs, sheets, navigation rail, snackbars, dividers, and menus.
- Keep content cards opaque; reserve glass tokens for chrome and floating controls.
- Add a documented rule for when a component uses Material 3 versus a liquid-glass widget.

Validation:

- Light/dark theme golden or screenshot comparison.
- Contrast checks for primary text, secondary text, disabled controls, and severity states.
- `flutter analyze` and existing widget tests.

### Phase 2: App shell and navigation chrome

Primary files:

- [lib/widgets/main_navigation.dart](../lib/widgets/main_navigation.dart)
- [lib/main.dart](../lib/main.dart)

Related overlay files:

- [lib/widgets/emergency_hotlines_sheet.dart](../lib/widgets/emergency_hotlines_sheet.dart)
- [lib/widgets/calendar_converter_sheet.dart](../lib/widgets/calendar_converter_sheet.dart)
- [lib/widgets/universal_search_delegate.dart](../lib/widgets/universal_search_delegate.dart)

Work:

- Replace the hand-built mobile `BackdropFilter` stack with the package's supported glass navigation surface where it fits the current responsive shell.
- Keep the selected item as one complete icon-plus-label control, with a full hit target and visible focus state.
- Use a consistent `GlassTabBar`/navigation configuration on mobile and a glass treatment for the desktop navigation rail/sidebar without making the entire rail translucent.
- Add content-aware icon/label contrast where supported.
- Convert the “More” action, search entry, emergency action, and calendar entry to the same control language.
- Ensure safe-area placement, keyboard inset behavior, landscape mode, and small-width label truncation are tested.
- Keep route/index state, overlay cleanup, and all existing navigation destinations unchanged.

Validation:

- Mobile widths: 320, 360, 390, 430, and landscape.
- Wide widths: 900, 1200, and 1440.
- Tap, keyboard focus, screen-reader labels, reduced motion, and dark mode.

### Phase 3: Shared component primitives

Primary files:

- [lib/widgets/calculator_widgets.dart](../lib/widgets/calculator_widgets.dart)
- [lib/widgets/content_provenance_panel.dart](../lib/widgets/content_provenance_panel.dart)
- [lib/widgets/safety/clinical_safety_shell.dart](../lib/widgets/safety/clinical_safety_shell.dart)
- [lib/widgets/ethiopian_calendar_picker.dart](../lib/widgets/ethiopian_calendar_picker.dart)
- [lib/widgets/hibir_logo.dart](../lib/widgets/hibir_logo.dart)
- [lib/widgets/welcome_screen.dart](../lib/widgets/welcome_screen.dart)

Work:

- Create/reuse shared opaque clinical cards and glass chrome components rather than repeating local `Container` decoration.
- Standardize input fields, segmented controls, dropdowns, date controls, result banners, severity badges, section headers, loading states, empty states, error states, and destructive confirmations.
- Use glass controls only where the control is floating or part of navigation chrome; do not nest refractive glass controls inside glass cards.
- Make Ethiopian calendar controls visually consistent with Gregorian-independent date handling.
- Preserve clinical safety messaging and make it visually prominent without using decorative translucency.

Validation:

- Focused widget tests for every shared primitive.
- Test disabled, error, loading, empty, selected, pressed, focused, and dark-mode states.

### Phase 4: Primary screens and specialty landing pages

Files to update:

- [lib/screens/favorites_screen.dart](../lib/screens/favorites_screen.dart)
- [lib/screens/obgyn_screen.dart](../lib/screens/obgyn_screen.dart)
- [lib/screens/medicine_screen.dart](../lib/screens/medicine_screen.dart)
- [lib/screens/surgery_screen.dart](../lib/screens/surgery_screen.dart)
- [lib/screens/pediatrics_screen.dart](../lib/screens/pediatrics_screen.dart)
- [lib/screens/protocols/clinical_protocols_screen.dart](../lib/screens/protocols/clinical_protocols_screen.dart)
- [lib/screens/about_screen.dart](../lib/screens/about_screen.dart)
- [lib/screens/content/content_centre_screen.dart](../lib/screens/content/content_centre_screen.dart)
- [lib/screens/history_screen.dart](../lib/screens/history_screen.dart)
- [lib/screens/lab_interpretation_screen.dart](../lib/screens/lab_interpretation_screen.dart)
- [lib/screens/growth_assessment_screen.dart](../lib/screens/growth_assessment_screen.dart)

Work:

- Apply the same page scaffold, app bar, content width, section rhythm, search/filter placement, card density, and empty/loading/error states.
- Use opaque surfaces for calculator catalogs and clinical data, with glass only for floating toolbars, filters, and navigation.
- Make specialty identity deliberate but restrained: accent color, icon, and status—not a separate unrelated visual system per screen.
- Improve responsive grids/list layouts and tablet behavior.
- Preserve all provider boundaries and content data.

Validation:

- Existing clinical, protocol, formulary, search, and calendar tests.
- Screenshot review for every primary screen in light/dark and mobile/wide layouts.

### Phase 5: Calculator family migration

#### Generic calculator shell

- [lib/screens/calculators/calculator_screen.dart](../lib/screens/calculators/calculator_screen.dart)

#### Medicine calculators

- [lib/screens/calculators/medicine/cha2ds2_vasc_calculator.dart](../lib/screens/calculators/medicine/cha2ds2_vasc_calculator.dart)
- [lib/screens/calculators/medicine/curb65_calculator.dart](../lib/screens/calculators/medicine/curb65_calculator.dart)
- [lib/screens/calculators/medicine/dka_protocol_calculator.dart](../lib/screens/calculators/medicine/dka_protocol_calculator.dart)
- [lib/screens/calculators/medicine/egfr_crcl_calculator.dart](../lib/screens/calculators/medicine/egfr_crcl_calculator.dart)
- [lib/screens/calculators/medicine/sofa_calculator.dart](../lib/screens/calculators/medicine/sofa_calculator.dart)
- [lib/screens/calculators/medicine/vasopressor_calculator.dart](../lib/screens/calculators/medicine/vasopressor_calculator.dart)
- [lib/screens/calculators/medicine/wells_score_calculator.dart](../lib/screens/calculators/medicine/wells_score_calculator.dart)

#### OB/GYN calculators

- [lib/screens/calculators/obgyn/bishop_score_calculator.dart](../lib/screens/calculators/obgyn/bishop_score_calculator.dart)
- [lib/screens/calculators/obgyn/gestational_age_calculator.dart](../lib/screens/calculators/obgyn/gestational_age_calculator.dart)
- [lib/screens/calculators/obgyn/mgso4_protocol_calculator.dart](../lib/screens/calculators/obgyn/mgso4_protocol_calculator.dart)

#### Pediatrics calculators

- [lib/screens/calculators/pediatrics/apgar_calculator.dart](../lib/screens/calculators/pediatrics/apgar_calculator.dart)
- [lib/screens/calculators/pediatrics/comprehensive_growth_calculator.dart](../lib/screens/calculators/pediatrics/comprehensive_growth_calculator.dart)
- [lib/screens/calculators/pediatrics/dehydration_fluid_calculator.dart](../lib/screens/calculators/pediatrics/dehydration_fluid_calculator.dart)
- [lib/screens/calculators/pediatrics/ga_delivery_calculator.dart](../lib/screens/calculators/pediatrics/ga_delivery_calculator.dart)
- [lib/screens/calculators/pediatrics/hcfa_calculator.dart](../lib/screens/calculators/pediatrics/hcfa_calculator.dart)
- [lib/screens/calculators/pediatrics/lhfa_calculator.dart](../lib/screens/calculators/pediatrics/lhfa_calculator.dart)
- [lib/screens/calculators/pediatrics/maintenance_fluid_calculator.dart](../lib/screens/calculators/pediatrics/maintenance_fluid_calculator.dart)
- [lib/screens/calculators/pediatrics/neonate_growth_calculator.dart](../lib/screens/calculators/pediatrics/neonate_growth_calculator.dart)
- [lib/screens/calculators/pediatrics/pediatric_dosing_calculator.dart](../lib/screens/calculators/pediatrics/pediatric_dosing_calculator.dart)
- [lib/screens/calculators/pediatrics/sam_calculator.dart](../lib/screens/calculators/pediatrics/sam_calculator.dart)
- [lib/screens/calculators/pediatrics/wfa_calculator.dart](../lib/screens/calculators/pediatrics/wfa_calculator.dart)
- [lib/screens/calculators/pediatrics/wfh_calculator.dart](../lib/screens/calculators/pediatrics/wfh_calculator.dart)

#### Surgery calculators

- [lib/screens/calculators/surgery/alvarado_score_calculator.dart](../lib/screens/calculators/surgery/alvarado_score_calculator.dart)
- [lib/screens/calculators/surgery/braden_calculator.dart](../lib/screens/calculators/surgery/braden_calculator.dart)
- [lib/screens/calculators/surgery/gcs_calculator.dart](../lib/screens/calculators/surgery/gcs_calculator.dart)
- [lib/screens/calculators/surgery/parkland_calculator.dart](../lib/screens/calculators/surgery/parkland_calculator.dart)
- [lib/screens/calculators/surgery/rabies_pep_calculator.dart](../lib/screens/calculators/surgery/rabies_pep_calculator.dart)
- [lib/screens/calculators/surgery/triage_calculator.dart](../lib/screens/calculators/surgery/triage_calculator.dart)

Calculator migration rules:

- Replace repeated decoration with shared theme/component primitives.
- Keep input order, calculation formulas, validation, reset behavior, and result semantics unchanged.
- Make results visually scannable: primary value, units, interpretation, warnings, and next action.
- Keep tables/charts and clinical explanatory text opaque and high contrast.
- Use glass only for floating calculator toolbars, segmented choices, and transient feedback.

Validation:

- Run all calculator tests after each specialty batch.
- Add regression tests for every migrated calculator's initial, valid, invalid, reset, and result states.

### Phase 6: Secondary clinical workflows and overlays

Files:

- [lib/screens/formulary/drug_formulary_screen.dart](../lib/screens/formulary/drug_formulary_screen.dart)
- [lib/screens/formulary/drug_detail_screen.dart](../lib/screens/formulary/drug_detail_screen.dart)
- [lib/screens/protocols/protocol_detail_screen.dart](../lib/screens/protocols/protocol_detail_screen.dart)
- [lib/screens/ehr/patient_chart_screen.dart](../lib/screens/ehr/patient_chart_screen.dart)
- [lib/screens/ward_round/patient_list_screen.dart](../lib/screens/ward_round/patient_list_screen.dart)
- [lib/screens/ward_round/patient_detail_screen.dart](../lib/screens/ward_round/patient_detail_screen.dart)
- [lib/widgets/emergency_hotlines_sheet.dart](../lib/widgets/emergency_hotlines_sheet.dart)
- [lib/widgets/calendar_converter_sheet.dart](../lib/widgets/calendar_converter_sheet.dart)
- [lib/widgets/universal_search_delegate.dart](../lib/widgets/universal_search_delegate.dart)

Work:

- Use glass sheets/dialogs/menus for transient actions and navigation overlays.
- Keep drug names, doses, contraindications, protocol steps, patient values, and safety warnings on opaque surfaces.
- Standardize toolbar actions, search, filters, expansion, sheet handles, dismissal, and focus behavior.
- Verify long text, large text settings, keyboard overlays, and screen-reader order.

Validation:

- Formulary, protocol, drug, search, and widget integration tests.
- Test modal dismissal, back navigation, deep links/routes if present, and state restoration.

### Phase 7: QA, performance, and release hardening

Files/configuration:

- [pubspec.yaml](../pubspec.yaml)
- [analysis_options.yaml](../analysis_options.yaml)
- [test/](../test/)
- Platform entry points only if runtime testing exposes a required change:
  - `android/`
  - `ios/`
  - `web/`
  - `windows/`
  - `macos/`
  - `linux/`

Work:

- Add widget tests for shared glass components and navigation semantics.
- Add screenshot/golden coverage for representative pages and both themes.
- Profile shader warm-up, first frame, scrolling, sheet presentation, and navigation transitions.
- Test Android, iOS, Web, Windows, macOS, and Linux rendering paths; document fallback differences.
- Test low-end hardware with adaptive quality enabled.
- Test accessibility: TalkBack/VoiceOver, keyboard-only navigation, text scaling, contrast, reduce motion, increase contrast/reduced transparency, and RTL.
- Run the full test suite and build checks before release.

Release checks:

- `flutter analyze`
- `flutter test`
- `flutter build web`
- `flutter build apk --debug`
- Native builds on available Apple and desktop runners.
- No clinical data, calculation, persistence, or calendar regressions.

## Explicitly Unchanged Until Needed

These files contain domain/data logic rather than UI styling and should not be modified during the visual migration unless a compile or integration issue proves it necessary:

- `lib/data/**`
- `lib/models/**`
- `lib/providers/**`
- `lib/services/**`
- `lib/utils/**`
- Generated files such as `*.freezed.dart` and `*.g.dart`

## Definition of Done

- The app has one coherent Material 3 plus liquid-glass visual language across mobile, desktop, and web.
- Navigation, app bars, toolbars, controls, sheets, menus, dialogs, and transient feedback share consistent glass behavior.
- Clinical content is readable, opaque where appropriate, and never visually confused with navigation chrome.
- Light/dark mode, responsive breakpoints, safe areas, keyboard input, accessibility, and RTL work consistently.
- All screens and calculator folders listed in this plan have been audited and either migrated or explicitly marked as intentionally unchanged.
- Existing clinical behavior and test coverage remain intact.
- Web and non-Impeller platforms have an intentional, tested fallback appearance.
- Performance remains acceptable after shader and blur profiling.
