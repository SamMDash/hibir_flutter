# Liquid Glass UI modernization — phase tracker

This tracker follows the canonical sequence in [the implementation plan](../liquid_glass_ui_modernization_plan.md). Implementation completion is tracked separately from device, accessibility and performance validation.

## Status as of 2026-12-07

| Plan phase | Scope | Implementation status | Exit status |
|---|---|---|---|
| 0 | Baseline and dependency spike | Package research, dependency integration and app initialization are in place. | **Implementation complete; baseline screenshots and platform profiling remain in Phase 7.** |
| 1 | Design tokens and theme foundation | Shared light/dark glass tokens, theme extension, package theme configuration and reusable surface/action/dialog primitives are implemented. | **Implementation complete; static analysis and widget suite pass.** |
| 2 | App shell and navigation chrome | Mobile glass tab navigation, desktop glass sidebar, More action and module sheet have been migrated. | **Implementation complete; automated responsive/navigation tests pass. Device and assistive-technology checks remain in Phase 7.** |
| 3 | Shared component primitives | Shared-widget inventory reviewed. Calculator action row has glass controls with busy/disabled coverage; inputs, safety-gate actions and controls inside existing glass dialogs/sheets remain conventional intentionally. | **Implementation complete; component and semantics tests pass.** |
| 4 | Primary screens and specialty landing pages | All 11 files listed in the canonical plan have received their screen-level implementation pass: glass chrome/actions, responsive catalog/content widths, search/filter treatment and appropriate empty/error states. Clinical content and safety panels remain opaque. | **Implementation complete; automated integration tests pass. Visual/platform review remains in Phase 7.** |
| 5 | Calculator family migration | Generic calculator shell and all 25 custom calculator screens are migrated. Glass selectors/actions, opaque clinical outputs, safety treatment and 960 px content caps are in place. Focused control/state tests and responsive smoke coverage are recorded in the calculator audit. | **Implementation and automated validation complete. GitHub Actions run 47880809270: `flutter analyze` passed and all 188 tests passed, including phone/desktop calculator layout checks. Manual visual/platform review remains in Phase 7.** |
| 6 | Secondary clinical workflows and overlays | Formulary, drug detail, protocol detail, EHR patient chart, Ward Round patient list/detail, emergency hotlines, calendar converter and universal search have glass-aware shells/overlays. Tests cover formulary/protocol/search/calendar/emergency flows, patient workflow initial states, and explicit search/calendar/emergency dismissal. | **Implementation and automated validation complete. GitHub Actions run 47880809270: analysis passed and all 188 tests passed. Large-text, keyboard, screen-reader and device checks remain in Phase 7.** |
| 7 | QA, performance and release hardening | Automated analysis/test gate is active on pushes to `main`. Web/Android build gates, screenshots/goldens, platform fallback review, shader/performance profiling and accessibility validation remain. | **Active next phase.** |

## Phase gate

A phase is not complete merely because some screens have received glass styling. Its implementation and automated checks must be recorded, and any unperformed visual, accessibility or platform checks must remain explicit rather than being represented as passed.

## Current execution order

Phases 0–6 have implementation coverage and the current automated suite is green. Phase 7 is now the active phase: extend CI to web and Android builds, then address screenshot/golden coverage, platform fallback review, accessibility and performance profiling. No clinical formulas, dosing, protocol content, calendar conversion or persistence behavior should change as part of this QA phase.
