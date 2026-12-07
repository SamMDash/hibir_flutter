# Liquid Glass UI modernization — phase tracker

This tracker follows the canonical sequence in [the implementation plan](../liquid_glass_ui_modernization_plan.md). A phase is not complete merely because some of its screens have received glass styling.

## Status as of 2026-12-07

| Plan phase | Scope | Implementation status | Exit status |
|---|---|---|---|
| 0 | Baseline and dependency spike | Package research, dependency integration and app initialization are in place. Baseline screenshots and platform profiling have not been captured. | **Open — runtime baseline/validation pending** |
| 1 | Design tokens and theme foundation | Shared light/dark glass tokens, theme extension, package theme configuration and reusable surface/action/dialog primitives are implemented. | **Implementation complete; validation pending** |
| 2 | App shell and navigation chrome | Mobile glass tab navigation, desktop glass sidebar, More action and module sheet have been migrated. | **Implementation complete; responsive/accessibility validation pending** |
| 3 | Shared component primitives | The full shared-widget inventory has been reviewed. Calculator action row uses glass controls with busy/disabled coverage; inputs, safety-gate actions and controls inside existing glass dialogs/sheets remain conventional intentionally to preserve clinical clarity, accessibility and non-nested optical layers. | **Implementation complete; runtime validation pending** |
| 4 | Primary screens and specialty landing pages | All 11 files listed in the canonical plan have received their screen-level implementation pass: glass chrome/actions, responsive catalog/content widths, search/filter treatment and appropriate empty/error states. Clinical content and safety panels remain opaque. | **Implementation complete; visual/runtime validation pending** |
| 5 | Calculator family migration | Generic calculator shell and all 25 custom calculator sliver layouts now cap readable content width at 960 px. Generic toggles, eGFR, vasopressor, MgSO4, SAM, GCS and Rabies selectors use glass surfaces; Gestational Age, Pediatric Dosing and Braden actions use glass. Remaining work is the per-screen audit of custom dialogs, secondary actions, states and regression tests. | **In progress** |
| 6 | Secondary clinical workflows and overlays | Formulary, protocols, Content Centre, EHR, Ward Round, calendar and related screens have partial header/dialog/action migrations. Search, emergency overlays and remaining controls need a full pass. | **In progress** |
| 7 | QA, performance and release hardening | No current Flutter analyze/test/build results are available for the latest commits. The most recent GitHub Actions runs predate this modernization work. | **Not started — blocked on a runnable Flutter validation environment** |

## Phase gate

A phase may be marked complete only after:

1. Every file and screen listed in that phase has been inspected.
2. Every interactive control is either migrated or explicitly documented as intentionally remaining Material/opaque for clinical readability or platform/accessibility reasons.
3. Focused regression tests have been added or updated.
4. `flutter analyze` and relevant tests have been run where a Flutter toolchain is available.
5. Any unperformed visual, accessibility or platform checks are explicitly recorded; they must not be represented as passed.

## Current execution order

The earlier implementation touched some Phase 4–6 files before their systematic passes were complete. That work is retained, but it does not close those phases. Phases 3 and 4 are now implementation-complete, with runtime/visual validation still pending. The next active phase is Phase 5: systematically migrate the generic calculator shell and every calculator screen, then proceed to Phase 6 before final QA in Phase 7.