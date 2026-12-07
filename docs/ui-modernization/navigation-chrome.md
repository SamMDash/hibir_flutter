# Navigation chrome — implementation notes

The app shell now uses the existing `liquid_glass_widgets` renderer consistently across its primary navigation surfaces.

## Mobile

- Keep `GlassTabBar.bottom` as the floating iOS-style bottom bar.
- Preserve the package's liquid indicator and blend behavior; do not supply a flat primary-container fill through `indicatorColor`.
- Keep labels and selected/unselected icon colors semantic and readable in both brightness modes.
- The draggable More action now uses `HibirGlassActionButton` / `GlassButton.custom`, retaining the existing movable placement while replacing the opaque Material FAB.
- Pointer tracking uses a non-gesture `Listener` around the glass control so the package's own press/drag physics are not competing with a parent pan recognizer.

## Wide layout

- The desktop navigation rail is placed on a standalone `GlassContainer` surface.
- Navigation rows remain ordinary accessible Material interactions inside the rail; they are not nested glass controls inside a glass surface.
- The old opaque white/dark sidebar panel and hard vertical divider are removed.

## All Modules sheet

- The existing draggable sheet and its scroll controller are retained.
- Its opaque white/dark decorated panel is replaced by the package's standalone `GlassContainer` surface.
- Module cards and clinical content remain solid and readable.

## Regression coverage

`test/main_navigation_test.dart` now covers the More glass action, the liquid tab indicator configuration (no custom flat indicator fill), the glass desktop rail, and the glass module sheet. Existing tab labels, open/close behavior and drag behavior remain covered.

## Shared overlays and utility chrome

- The Ethiopian emergency directory uses a standalone liquid-glass sheet surface. Hotline rows and call targets remain high-contrast, solid interactions for rapid recognition and reliable tapping.
- The dual-calendar converter uses a transparent modal host with a glass outer surface. Calendar values, appointment scheduling controls and the calendar matrix remain ordinary readable content.
- The Ethiopian date wheel picker uses a transparent dialog host and a glass dialog surface. The date wheels and selected values are not rendered as translucent content.
- Universal search keeps categorized clinical result cards solid. Only the non-clinical search guidance panel uses a subtle glass surface; the query field and clinical result hierarchy remain legible.

## Regression coverage

- `test/universal_search_and_calendar_test.dart` asserts the dual-calendar sheet and Ethiopian date picker use the shared glass surface while retaining their existing conversion, appointment scheduling and search behavior tests.
- Flutter tests and analyzer have not been executed in this environment; the new tests are committed as coverage but are not reported as passing.

## Specialty and bedside hubs

- Favorites, ObGyn, Pediatrics, Internal Medicine and Surgery now use a floating liquid-glass SliverAppBar background with transparent Material chrome.
- Their specialty/bedside hub banners use the shared glass surface, retaining specialty-colored labels and semantic text.
- Calculator cards and clinical content remain solid for contrast and fast scanning.
- `test/specialty_glass_chrome_test.dart` checks that each of the five hubs renders both glass chrome surfaces.

## Calculator entry points

- The shared `CalculatorScreen` now uses the same floating glass SliverAppBar and specialty banner as the five hub screens. This covers calculators routed through the shared definition-driven screen.
- Calculator input controls, safety gates, result panels and clinical interpretation remain opaque/high-contrast. The glass migration is limited to navigation/header chrome.
- `test/calculator_screen_glass_test.dart` covers the shared calculator header and banner.

## Calculator headers — specialty-specific screens

- All 25 specialty-specific calculator screens now replace their old colored gradient SliverAppBar backgrounds with the shared Liquid Glass surface.
- Their SliverAppBar Material backgrounds and surface tints are transparent, with zero scrolled-under elevation, so the package renderer supplies the optical surface.
- The three definition-driven Medicine calculators inherit the same treatment through `CalculatorScreen`.
- Clinical input groups, dosing guidance, warnings, calculation outputs and escalation instructions remain solid/high-contrast; no patient-facing clinical data is placed on translucent glass.
- `test/calculator_glass_headers_test.dart` checks representative ObGyn, Pediatrics and Surgery calculators; `test/calculator_screen_glass_test.dart` checks the shared calculator path.

## Calculator dialogs and error states

- Added `HibirGlassDialog`, a shared dialog shell that uses the package-rendered glass surface while keeping titles, clinical messages and action buttons ordinary/high-contrast.
- Migrated error dialogs in SOFA, Weight-for-Height and Maintenance Fluid calculators.
- Migrated the LNMP and ultrasound scan date-change dialogs in the gestational-age calculator. The Ethiopian date picker opened from these dialogs retains its own glass date-wheel dialog.
- No calculator result, safety warning, dose, contraindication or escalation panel was moved onto translucent glass.
- `test/hibir_glass_dialog_test.dart` covers title/content/actions and dismissal.

## Clinical references, formulary and patient-care navigation

- Clinical Protocols list/detail, Essential Drug Formulary list/detail, Content Centre, Ward Round patient list/detail now use the same floating Liquid Glass SliverAppBar treatment as specialty hubs and calculators.
- Content Centre rollback and discrepancy-clear confirmations use `HibirGlassDialog`, retaining explicit Cancel/confirm actions.
- Ward Round patient creation uses the shared glass dialog shell; the add-task sheet and due-date picker use glass surfaces.
- Gestational-age LNMP/scan date dialogs and biometric week/day selector sheets use the shared glass treatment.
- Patient names, diagnoses, medication details, dose information, observations, and editable clinical form controls remain high-contrast and are not translucent.

## EHR, growth, laboratory and support screens

- Patient Chart, WHO Growth Assessment, Lab Interpretation, History and About screens now use the shared floating Liquid Glass header.
- History clear/compare dialogs and About error dialogs use `HibirGlassDialog`.
- The EHR and ward-round data surfaces remain opaque and high-contrast; glass is limited to navigation chrome and modal frames.

- The same reusable glass error-dialog treatment now covers pediatric Weight-for-Age, Head-Circumference-for-Age, Length/Height-for-Age, Neonate Growth and Comprehensive Growth calculators, alongside SOFA, Weight-for-Height and Maintenance Fluid.

- Native Gregorian date pickers opened from both the dual-calendar converter and Ward Round task editor now use transparent Material dialog hosts over the shared Liquid Glass surface. The date grid itself remains fully legible.

## Welcome / launch screen

- Replaced the full-screen primary-to-primaryContainer gradient with the app's neutral adaptive surface and one floating Liquid Glass content surface.
- The logo and copy now use theme-aware foreground colors, and the continue action uses the package-native refractive glass button. Existing fade/slide entrance and timed continuation are preserved.
- `test/welcome_screen_glass_test.dart` covers the surface and continue action.

## Clinical disclosure controls

Protocol-detail sections and formulary-detail panels retain opaque, high-contrast clinical content surfaces. Their disclosure affordances now use the package-native Liquid Glass action control, with a 48-point minimum target, explicit expand/collapse semantics, and a directional state icon. The title area remains independently tappable for discoverability. This applies glass to the interactive control without turning protocol text, dosing guidance, contraindications, or stewardship information into translucent surfaces.

Regression coverage:
- Protocol section disclosure toggles through its Liquid Glass control and updates the icon.
- Drug-detail disclosure panels expose the same control and update their expanded state.

## Specialty quick actions and clinical cards

- Calculator and reference cards remain solid, high-contrast information surfaces so titles, clinical summaries and category labels remain easy to scan.
- The optional favorite action on each calculator card is now a standalone package-native Liquid Glass button with a 48-point minimum target and state-aware accessible label.
- Favorites hub shortcuts (Dual Calendar and Drug Formulary) use the same native glass action treatment instead of conventional opaque Material tiles.
- Ward Round refresh and Add Patient actions use native glass controls; patient identity, demographics and diagnosis remain on solid cards.
- Regression coverage checks the specialty hub surfaces, favorite action behavior and Favorites quick-action controls.

## Patient chart, bedside task and provenance actions

- Patient Chart refresh is a standalone Liquid Glass action in the floating app bar; patient records remain solid and high contrast.
- Ward Round patient detail uses Liquid Glass for the app-bar Add Task action and the floating Add Task control. Task forms, patient identifiers, diagnoses, task status and due dates remain readable on conventional surfaces.
- Content provenance source/report actions use standalone Liquid Glass controls. Source metadata, review status, safety notices and discrepancy text remain opaque.
- The action controls retain explicit semantic labels/tooltips and the shared 48-point minimum target.

## Content management and Ward Round quick actions

- Content Centre update checks, per-item defer/undefer actions, rollback and discrepancy cleanup now use standalone Liquid Glass action controls.
- Update progress and disabled states are preserved; destructive rollback/clear operations still require the existing confirmation dialogs.
- Ward Round patient-detail shortcuts (eGFR, DKA Protocol, Observations and Formulary) now use individual Liquid Glass controls rather than conventional bordered tiles.
- Patient and clinical content remains on solid surfaces; the migration is limited to the interactive chrome.

## Search, Ethiopian calendar and emergency overlays

- Universal Search back/clear controls use standalone Liquid Glass actions; search results and clinical reference content remain solid.
- The Ethiopian calendar launch action uses Liquid Glass, while the picker itself remains a readable glass dialog with conventional controls inside its glass surface. Ethiopian date conversion and selection logic are unchanged.
- The emergency directory sheet uses a glass outer surface; its close action intentionally remains a Material control to avoid nesting a refractive glass control inside a glass surface. Emergency numbers and dialing rows remain opaque and high contrast.
- Updated widget tests assert the search and Ethiopian calendar glass actions and preserve emergency-sheet coverage.
