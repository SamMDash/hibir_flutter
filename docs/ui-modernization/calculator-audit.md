# Phase 5 — Calculator family audit

This checklist covers all 28 calculator routes in `lib/screens/calculators/`. The generic `CalculatorScreen` is shared by the first three routes; the remaining 25 screens have custom layouts.

## Shared calculator shell

| Calculator | Implementation path | Glass treatment | Content / safety treatment | UI regression coverage |
|---|---|---|---|---|
| CHA2DS2-VASc | `medicine/cha2ds2_vasc_calculator.dart` | Shared glass header, glass Calculate/Reset actions, glass toggle surfaces | Inputs remain Material; result, red flags and contraindications remain opaque | Shared shell test uses this calculator |
| CURB-65 | `medicine/curb65_calculator.dart` | Shared glass header, glass Calculate/Reset actions, glass toggle surfaces where applicable | Inputs remain Material; result and escalation remain opaque | Shared-shell route smoke assertion added |
| DKA Protocol | `medicine/dka_protocol_calculator.dart` | Shared glass header, glass Calculate/Reset actions, glass toggle surfaces where applicable | Inputs remain Material; dosing and safety output remain opaque | Shared-shell route smoke assertion added |

## Custom calculator screens

| Calculator | Implementation path | Glass controls / overlays | Content / safety treatment | UI regression coverage |
|---|---|---|---|---|
| eGFR / CrCl | `medicine/egfr_crcl_calculator.dart` | Sex segmented selector and creatinine-unit choice are on glass surfaces | Numeric inputs and renal result remain conventional/high contrast | Glass selector assertion added |
| SOFA | `medicine/sofa_calculator.dart` | Glass header; reusable glass error dialog | Score, organ dysfunction and escalation remain opaque | Glass header smoke assertion added |
| Vasopressor | `medicine/vasopressor_calculator.dart` | Dose/rate mode selector and Calculate action use glass; glass header | Medication dropdown, dosing values and warnings remain opaque | Glass selector assertion added |
| Wells Score | `medicine/wells_score_calculator.dart` | Glass header | Clinical inputs and risk interpretation remain opaque | Glass header smoke assertion added |
| Bishop Score | `obgyn/bishop_score_calculator.dart` | Glass header | Clinical selection fields and readiness result remain opaque | Header assertion exists |
| Gestational Age | `obgyn/gestational_age_calculator.dart` | Glass Calculate/Save actions; glass date-selection sheets and dialogs | Dating inputs and EDD/GA results remain readable | Existing widget test plus glass action assertion |
| Magnesium Sulfate | `obgyn/mgso4_protocol_calculator.dart` | Pritchard/Zuspan selector on glass surface | High-alert badge, safety checklist and DO NOT ADMINISTER states remain opaque | Existing widget test; glass surface assertion added |
| APGAR | `pediatrics/apgar_calculator.dart` | Glass header | Neonatal assessment and score remain opaque | Header assertion exists |
| Comprehensive Growth | `pediatrics/comprehensive_growth_calculator.dart` | Glass header; reusable glass error dialog | Growth measurements and interpretation remain opaque | Glass header smoke assertion added |
| Dehydration Fluid | `pediatrics/dehydration_fluid_calculator.dart` | Glass header | Fluid calculations and clinical warnings remain opaque | Glass header smoke assertion added |
| Gestational Age at Delivery | `pediatrics/ga_delivery_calculator.dart` | Glass header | Dating and delivery assessment remain opaque | Glass header smoke assertion added |
| Head Circumference for Age | `pediatrics/hcfa_calculator.dart` | Glass header; reusable glass error dialog | Growth chart values and interpretation remain opaque | Glass header smoke assertion plus glass validation-dialog test |
| Length/Height for Age | `pediatrics/lhfa_calculator.dart` | Glass header; reusable glass error dialog | Growth chart values and interpretation remain opaque | Glass header smoke assertion added |
| Maintenance Fluid | `pediatrics/maintenance_fluid_calculator.dart` | Glass header; reusable glass error dialog | Weight inputs, fluid prescriptions and warnings remain opaque | Glass header smoke assertion added |
| Neonate Growth | `pediatrics/neonate_growth_calculator.dart` | Glass header; reusable glass error dialog | Neonatal measurements and clinical interpretation remain opaque | Glass header smoke assertion added |
| Pediatric Dosing | `pediatrics/pediatric_dosing_calculator.dart` | Glass Save to History actions; glass header | Medication, weight-based dose, regimen and administration remain opaque | Glass header smoke assertion added |
| Severe Acute Malnutrition | `pediatrics/sam_calculator.dart` | Edema selector and feeding schedule choices on glass surfaces; glass header | Complication flags, appetite assessment and admission/escalation remain opaque | Glass selector assertion added |
| Weight for Age | `pediatrics/wfa_calculator.dart` | Glass header; reusable glass error dialog | Growth chart values and interpretation remain opaque | Glass header smoke assertion plus glass validation-dialog test |
| Weight for Height | `pediatrics/wfh_calculator.dart` | Glass header; reusable glass error dialog | Growth chart values and interpretation remain opaque | Glass header smoke assertion plus glass validation-dialog test |
| Alvarado Score | `surgery/alvarado_score_calculator.dart` | Glass header | Score, appendicitis risk and referral guidance remain opaque | Header assertion exists |
| Braden | `surgery/braden_calculator.dart` | Glass Clear All action; glass header | Risk score and pressure-injury prevention guidance remain opaque | Glass header smoke assertion added |
| Glasgow Coma Scale | `surgery/gcs_calculator.dart` | Adult/pediatric and pupil selectors on glass surfaces; glass header | Neurological findings and escalation remain opaque | Glass selector assertion added |
| Parkland | `surgery/parkland_calculator.dart` | Glass header | Burn resuscitation values and monitoring guidance remain opaque | Glass header smoke assertion added |
| Rabies PEP | `surgery/rabies_pep_calculator.dart` | Exposure category and vaccine regimen selectors on glass surfaces; glass header | Exposure guidance, vaccine and immunoglobulin calculations remain opaque | Glass selector assertion added |
| Triage | `surgery/triage_calculator.dart` | Glass header | Triage priority and escalation remain opaque | Header smoke test plus RED/ORANGE discriminator and reset state tests |

## Shared responsive treatment

- `ResponsiveSliverPadding` is used by all 25 custom calculator screens to preserve mobile spacing and cap wide-screen content at 960 px.
- The shared `CalculatorScreen` uses a matching 960 px cap.
- `test/responsive_sliver_padding_test.dart` verifies phone insets and wide-screen centering.
- `test/calculator_screen_glass_test.dart` covers the CHA2DS2-VASc, CURB-65 and DKA routes through the shared glass shell; `test/calculator_widgets_test.dart` covers action-row states.
- `test/calculator_glass_controls_test.dart` covers eGFR, vasopressor, SAM, GCS and Rabies PEP segmented/chip glass surfaces.
- `test/calculator_remaining_glass_headers_test.dart` smoke-tests the glass headers on SOFA, Wells, Gestational Age, Comprehensive Growth, Dehydration Fluid, Gestational Age at Delivery, HCFA, LHFA, Maintenance Fluid, Neonate Growth, WFA, WFH, Braden, Parkland and Triage.
- `test/triage_calculator_state_test.dart` verifies RED and ORANGE discriminator escalation, waiting-time guidance and RED reset behavior.
- `test/pediatric_calculator_glass_dialog_test.dart` verifies missing-sex validation for WFH, WFA and HCFA is presented in the shared glass dialog.
- `test/obgyn_calculators_widget_test.dart` covers Gestational Age and MgSO4 behavior and glass controls; `test/calculator_glass_headers_test.dart` covers Bishop, APGAR and Alvarado headers.

## Remaining Phase 5 exit work

1. Finish focused glass-control regression assertions for custom calculators with newly migrated selectors or actions.
2. Complete the per-screen review of loading, empty, validation, calculation, error and critical-result states; triage RED/ORANGE state coverage is now added.
3. Verify no refractive glass control is nested inside another glass surface.
4. Run analyzer, all calculator widget/logic tests and responsive visual checks when a Flutter validation environment is available.

## Intentional Material controls and glass-layer rules

- Calculator app-bar reset/back controls remain Material controls inside their existing `HibirGlassSurface` app-bar background. A refractive `HibirGlassActionButton` nested inside that surface would create competing optical layers.
- Numeric/text fields, dropdowns, switches and detailed clinical option menus remain Material controls for keyboard, focus, validation, semantics and reliable selection behavior.
- Material segmented/chip controls that represent a compact primary mode or choice are hosted on a glass surface where the layout permits it. This includes the generic toggle, eGFR, vasopressor, MgSO4, SAM, GCS and Rabies PEP selectors.
- Dialog action buttons remain conventional Material buttons inside the reusable glass dialog shell. Date-picker and regimen-selection sheets likewise retain Material controls inside their outer glass surface.
- Result cards, medication/dose values, red flags, contraindications, monitoring, escalation and high-alert/safety panels remain opaque and high contrast.
- No standalone calculator Calculate/Save/Clear action is intentionally left as a conventional Filled/Outlined button in the audited files; the remaining TextButtons are dialog/sheet actions or in-surface retry/selection controls.
