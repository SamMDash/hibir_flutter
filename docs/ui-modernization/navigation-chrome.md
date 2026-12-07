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

## Shared primitive inventory — Phase 3 audit

The shared-widget inventory under `lib/widgets/` was reviewed. It covers the glass component wrappers, calculator controls, safety shell, Ethiopian calendar picker, dual-calendar sheet, emergency directory, universal search, provenance panel, specialty banner, calculator card, logo, navigation and welcome surface.

- Calculator Calculate/Reset actions now use standalone Liquid Glass controls. Busy state disables both actions and retains the progress indicator; focused tests cover enabled and busy states.
- Calculator inputs and option dropdowns remain native Material form controls for predictable keyboard, focus, validation and accessibility behavior. Clinical result cards and values remain solid.
- The clinical safety shell deliberately retains high-contrast Material acknowledgement/cancel controls. These are safety gates, not decorative chrome; warnings and deprecated-content blockers must remain visually unambiguous.
- Ethiopian date picker and dual-calendar sheet actions/segmented controls remain Material controls inside their outer glass dialog/sheet surface. This avoids nested refractive surfaces and preserves established selection behavior.
- The provenance discrepancy dialog retains standard Material form and submit/cancel controls inside its glass dialog shell. The glass shell is the outer chrome; its form remains conventional and readable.
- Emergency directory and More Modules sheet close controls remain Material controls inside their glass sheets for the same non-nesting reason.
- Specialty banners and clinical calculator cards have no embedded interactive controls beyond their separately migrated favorite action.
- `ProfessionalButton` in `hibir_logo.dart` has no in-repository call sites; it remains an unused legacy helper and is not part of the active component path.

This completes the Phase 3 implementation inventory. Runtime widget tests, analyzer, keyboard/screen-reader checks and platform rendering checks remain validation work for the final QA phase.

## Phase 4 — primary screen pass (in progress)

- Favorites and the four specialty landing pages (Medicine, ObGyn, Pediatrics and Surgery) retain their glass app-bar and specialty/bedside banner treatment. The Favorites hub's universal search banner is now a full-width glass action alongside the Dual Calendar and Drug Formulary shortcuts. Calculator cards and clinical summaries remain solid; favorite affordances are standalone glass actions.
- The specialty app-bar search, calendar and history icons intentionally remain Material controls placed within the app bar's glass background. Replacing them with refractive controls inside that glass surface would create nested optical layers.
- About screen identity panel, theme preferences and feedback information now use glass surfaces; its email, Telegram and website actions use standalone Liquid Glass buttons.
- History entries now expose standalone glass Compare and Copy actions, and the patient-name filter uses a glass input surface. Patient/result summaries remain solid, and destructive history actions continue through the existing glass confirmation dialog with conventional readable dialog actions.
- Widget coverage now includes the About screen's four glass surfaces and three glass link actions; the specialty hub test's duplicate assertion was removed.
- Growth Assessment and Lab Interpretation already use glass app-bar/banner chrome. Lab tabs remain Material tabs inside the app-bar glass surface; lab reference values and calculator output remain solid.

### Responsive specialty catalogs and protocol discovery

- Added `ResponsiveCardGrid`: specialty catalogs use a centered maximum content width, one column on phone widths and two columns at tablet/desktop widths. The underlying calculator cards remain opaque, preserving readable clinical titles, descriptions and status badges.
- Medicine, Pediatrics and Surgery retain the Favorites section and all-calculators section; both now use the responsive grid. ObGyn and WHO Growth Assessment calculator catalogs use the same responsive layout.
- Clinical Protocols search is now hosted on a glass surface. Category filters use standalone Liquid Glass actions with a visible selected check state, semantic filter labels and 48-point minimum touch targets.
- Protocol search results and protocol content remain opaque. Existing search/filter behavior and category selection are preserved.
- Added focused responsive-layout tests for phone, tablet and wide desktop widths, plus specialty-catalog and protocol-filter regression assertions.

### Primary-screen content width and tablet behavior

- About content is centered and capped at 960 px; its identity, theme and feedback panels no longer stretch across ultra-wide displays.
- Lab reference and calculator tabs are centered within a 1040 px content column.
- Content Centre tabs are centered within a 1080 px content column while retaining their existing installed/updates/discrepancies state handling.
- History entries are centered within a 1040 px maximum width; its patient filter remains a standalone glass input surface.
- Clinical protocol result cards retain their 760 px readable card width, while the search/filter region remains horizontally scrollable.
- Long-form clinical reference values, patient/result data, and forms remain opaque and readable; the responsive treatment changes layout width, not clinical content presentation.

### Primary-screen empty and error states

- Favorites' no-favorites state and History's no-history state now use restrained glass panels; clinical record details remain solid.
- Clinical Protocols empty-search, no-content and load-error panels use glass surfaces without changing the search/filter or error semantics.
- Content Centre loading indicators, installed-content errors, discrepancy-report errors and the no-reports state use glass status panels. The retry control remains a conventional Material action inside its glass panel.
- Safety-critical warnings and deprecation gates remain high-contrast, opaque surfaces and are not restyled as translucent glass.

## Phase 5 — calculator family migration (in progress)

### Shared calculator shell

- Generic `CalculatorScreen` content is centered and capped at 960 px for desktop/tablet readability.
- Generic toggle inputs now sit on a glass surface; number/text fields and dropdowns remain conventional Material inputs for clear focus, validation and keyboard behavior.
- The shared Calculate/Reset row uses standalone Liquid Glass actions with a disabled/progress state. Result values, red flags, contraindications, monitoring and emergency escalation remain opaque/high contrast.

### Custom calculator controls migrated so far

- eGFR/CrCl: biological-sex segmented selector and creatinine-unit choice.
- Vasopressor: dose-to-rate / rate-to-dose selector.
- Magnesium sulfate: Pritchard / Zuspan regimen selector.
- SAM: edema-grade selector and feeding-schedule choices.
- GCS: adult/pediatric mode and pupil-reactivity selector.
- Rabies PEP: exposure category and vaccine regimen selectors.
- Gestational Age: Calculate and Save to Patient History actions.
- Pediatric Dosing: Save to History actions.
- Braden: Clear All action.

Selection controls use a glass surface around their existing accessible Material segmented/chip control; input fields, safety checklists and clinical result panels remain conventional/high contrast. The remaining custom calculator screens still require their own pass for responsive width, action states, dialogs, and regression coverage.

### Responsive width across the calculator family

- Added `ResponsiveSliverPadding` to all 25 custom calculator screens that use their own sliver content layout. It preserves each screen's existing vertical/mobile padding and adds balanced side gutters on wide viewports, capping the readable content column at 960 px.
- The generic `CalculatorScreen` uses the same 960 px content cap.
- Added focused widget tests for phone insets and wide-screen centering/capping. The 27 individual calculator routes are now covered by either the shared generic shell or the custom responsive sliver layout.
