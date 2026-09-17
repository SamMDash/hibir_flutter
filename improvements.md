# Hibir Medical Improvement Roadmap

## Purpose

This roadmap turns Hibir from an offline reference and calculator app into a safer day-to-day companion for Ethiopian health-science students and health professionals. It is a product plan, not a substitute for local hospital policy, a supervising clinician, or current national guidance.

The present app already provides a useful base: 26 offline clinical protocols, 50 formulary entries, specialty calculators, growth assessment, laboratory tools, Ethiopian/Gregorian calendar conversion, favorites, search, and locally stored history. The next work should connect those references to the tasks that happen during clinical teaching, ward work, referral, and follow-up.

## Local Context Used

- Ethiopia's service delivery model is organized into primary, secondary, and tertiary levels. A primary health-care unit includes health posts, health centres, and primary hospitals; general hospitals are a referral level; specialized hospitals provide tertiary care. Features must therefore distinguish a health-centre workflow from a hospital workflow rather than assume that every investigation, medicine, or service is available everywhere. [FMoH HSTP II](https://govtribe.com/file/government-file/hstp-ii-dot-pdf)
- Ethiopian medical training is competency-oriented and combines biomedical/clinical learning, professional competency development, social and population health, clerkship, internship, primary-care exposure, outpatient work, and inpatient work. The referenced curriculum places the major clerkships in internal medicine, surgery, paediatrics, and obstetrics and gynaecology, with emergency/life-saving skills in later training. [Ethiopian modular medical curriculum](https://www.scribd.com/document/825502609/Modular-Medical-Curriculum)
- Ethiopian primary-health-care accreditation requirements explicitly call for documented shift handover, approved abbreviations, read-back for verbal orders, and safe referral/transfer based on patient needs. [MoH primary-health-care accreditation requirements](https://www.moh.gov.et/sites/default/files/2025-06/Ethiopian%20Healthcare%20Accreditation%20Program-%20EHAP%20Primary%20healthcare%20accreditation%20Requirements..pdf)
- Ethiopian clinical content must be maintained against the current EFDA Essential Medicines List and the applicable Standard Treatment Guidelines (STGs), including the facility level. EFDA lists an October 2024 EML and reported a seventh edition update in 2025. [EFDA drug lists](https://www.efda.gov.et/doc-category/drug-lists/) [EFDA EML update](https://www.efda.gov.et/efda-launches-7th-edition-of-ethiopias-essential-medicines-list/)
- Safety checklists and structured transfer communication are useful only when adapted and approved locally; they must not invent unavailable resources or replace clinical judgement. [WHO Safe Surgery](https://www.who.int/teams/integrated-health-services/safe-surgery) [WHO transfer toolkit](https://www.who.int/teams/integrated-health-services/clinical-services-and-systems/emergency-and-critical-care/prehospital-toolkit)

## Product Rules Before Adding Clinical Features

1. Every clinical recommendation must show its source, edition, publication/effective date, reviewer, last-reviewed date, and facility level.
2. The app must clearly state that local hospital protocols, senior review, and emergency escalation take priority.
3. Do not collect identifiable patient information in the first workflow releases. Use anonymous cases, or keep any future clinical records encrypted, local by default, and governed by a documented privacy policy and retention/deletion rules.
4. Never present a calculator result as a diagnosis, prescription, or disposition. Display input validation, units, uncertainty, contraindications, and escalation triggers next to the output.
5. Clinical content changes require a named clinical review group: at minimum a physician, nurse/midwife where relevant, pharmacist, and an Ethiopian training-site representative.
6. Make all core reference, checklist, and learning features work offline. Updates should be signed/versioned packages that users can inspect before installing.

## Priority Summary

| No. | Improvement | Priority | Primary users | Why now |
|---|---|---:|---|---|
| 1 | Clinical content governance and update centre | P0 | Everyone | Makes existing recommendations auditable and current. |
| 2 | Patient-safety framework for calculators and protocols | P0 | Everyone | Reduces harm from invalid inputs or over-reliance. |
| 3 | Ward-round and handover workspace | P1 | Students, interns, ward teams | Supports the repeated daily ward workflow. |
| 4 | Referral and transfer pack | P1 | Health centres, hospitals, interns | Supports a core Ethiopian service-delivery workflow. |
| 5 | Medication-safety and facility-aware formulary | P1 | Prescribers, pharmacists, students | Extends the current 50-drug formulary safely. |
| 6 | Acute-care bundles and locally approved checklists | P1 | Emergency, surgery, OBGYN, paediatrics | Makes time-critical work usable at the bedside. |
| 7 | Clerkship logbook and competency portfolio | P1 | Medical and health-science students | Matches rotation-based learning and supervision. |
| 8 | Skills, OSCE, and emergency-practice mode | P2 | Students and interns | Bridges reference reading and assessed performance. |
| 9 | Ethiopian case-based learning and question bank | P2 | Students, trainees | Makes study relevant to common local presentations. |
| 10 | Laboratory, imaging, and monitoring workspace | P2 | Ward teams, students | Supports trend recognition and plan-follow-up. |
| 11 | Discharge and patient-education builder | P2 | Clinicians, nurses, students | Improves communication, adherence, and follow-up. |
| 12 | Interprofessional nursing and pharmacy workflows | P2 | Nurses, midwives, pharmacists | Prevents the app becoming doctor-only. |
| 13 | Audit and quality-improvement toolkit | P3 | Departments, educators | Supports teaching hospitals and local improvement projects. |
| 14 | Optional secure integration layer | P3 | Facilities with approved systems | Enables interoperability only after governance is ready. |

## 1. Clinical Content Governance and Update Centre

**Problem:** Protocol and medicine data are currently static Dart data. A source citation is present, but users cannot quickly tell whether a recommendation has been superseded, which facility level it fits, or who approved it.

**Feature:** Add a `Content Centre` that makes every clinical item transparent and maintainable.

**Include:**

- A content metadata model for protocols, drugs, calculators, checklists, and learning cases: `source`, `edition`, `section/page`, `effectiveDate`, `reviewDate`, `reviewers`, `facilityLevels`, `evidenceStatus`, and `contentVersion`.
- A visible `Last reviewed` and `Applies to` line at the top of every clinical screen.
- A source drawer with the official document link, section/page reference, and a plain-language change summary.
- A searchable update screen showing installed content version, new content, changed content, deferred update, and rollback option.
- A clinical-review workflow outside the app: author -> subject reviewer -> pharmacist/nurse review -> final clinical approver -> release notes.
- A content discrepancy button that creates a non-patient-specific report including item ID, concern, optional screenshot, and app/content version.
- A deprecated-content state that preserves historical viewing but blocks it from appearing as current guidance.

**Data and architecture:** Move content from handwritten large Dart lists into versioned JSON/SQLite bundles validated by a schema at build time. Keep an immutable item ID so favorites and links survive updates. Do not download executable code with content updates.

**Definition of done:** Every live clinical item displays the required metadata; an offline update can change one protocol without an app release; a reviewer can identify the exact source section for a displayed dose.

## 2. Patient-Safety Framework for Existing Calculators and Protocols

**Problem:** The app includes high-stakes calculations such as fluid plans, vasopressors, renal dosing, DKA, magnesium sulfate, and emergency triage. A correct formula can still be unsafe when the patient type, unit, clinical context, or local capability is wrong.

**Feature:** Create a reusable `Clinical Safety Shell` around every calculator and action-oriented protocol.

**Include:**

- Unit-safe inputs with explicit labels and conversion confirmation, for example kg versus g, mmol/L versus mg/dL, and gestational age format.
- Age, pregnancy, renal-function, allergy, and route checks where relevant.
- Range validation with an explanation and confirmation when a value is physiologically unusual.
- A result card with `calculated value`, `what it means`, `do not use when`, `monitor`, `red flags`, and `source`.
- Prominent emergency escalation language for unstable patients, while avoiding false reassurance from a low score.
- A `review before use` acknowledgement for high-risk tools, shown once per content version rather than repeatedly.
- Automated tests for formula boundaries, units, paediatric/adult branching, rounding, and contraindication paths.
- A clinical scenario test set approved by reviewers for each high-risk calculator.

**Data and architecture:** Add a shared calculator contract with input schema, output metadata, source metadata, and test vectors. Separate calculation logic from widgets so it is testable without Flutter UI.

**Definition of done:** Each high-risk calculator has reviewer-approved test cases, displays units and safety warnings, and cannot silently calculate from incomplete or incompatible input.

## 3. Ward-Round and Handover Workspace

**Problem:** Students and teams repeatedly collect the same structured information for rounds, progress notes, and end-of-shift handover. Memory aids are useful, but a patient record feature would introduce privacy and governance risk.

**Feature:** A privacy-first `Ward Workspace` for anonymous learning cases and personal task organization. Start without names, medical-record numbers, phone numbers, or free-text identifiers.

**Include:**

- A configurable ward-round template: problem list, current status, vital-sign trend placeholders, key results, assessment, plan, pending actions, and escalation concerns.
- SBAR and I-PASS style handover templates using only locally approved headings and abbreviations.
- A `today` view with tasks such as review result, reassess pain, follow up culture, prepare referral, and discuss with senior.
- A rotation context selector: internal medicine, surgery, paediatrics, OBGYN, emergency, health centre, or custom.
- A one-tap concise handover summary that is intentionally not a legal clinical note and is erased/exported only by the user.
- A local-only case label such as `Bed 3 - pneumonia learning case`; display a warning not to enter identifiers.
- A supervisor-mode sample workflow for teaching ward rounds.

**Privacy and rollout:** Pilot only with fictionalized cases and feedback from a teaching hospital. Do not permit cloud sync or cross-user sharing until an institutional data-protection review, consent model, access controls, audit logs, and host-facility approval exist.

**Definition of done:** A student can prepare a structured anonymous handover in under two minutes, complete tasks, and delete all local data; usability testing confirms that the screen discourages identifiers.

## 4. Referral and Transfer Pack

**Problem:** Referral is central to Ethiopian tiered care. Safe transfer requires a concise reason, current condition, treatment given, response, monitoring needs, and communication with the receiving facility.

**Feature:** A locally configurable, offline `Referral Pack` that guides preparation but does not replace the official referral form or ambulance/transfer policy.

**Include:**

- A facility-level selector: health post, health centre, primary hospital, general hospital, specialized hospital.
- Reason for referral, urgency, red flags, working diagnosis/differential, relevant observations, key investigations, treatment/time/response, allergies, pregnancy status, and required accompaniment/equipment fields.
- A transfer readiness checklist: airway/oxygen, IV access, fluids/medicines, monitoring, records, communication, destination acceptance, accompanying staff, and reassessment before departure.
- A structured verbal handover script plus a printable/shareable non-identifiable learning template.
- Specialty packs for obstetric emergency, paediatric emergency, trauma, sepsis, severe malaria, and neonatal transfer, reviewed locally before release.
- A feedback field for referral outcome in simulated teaching cases.

**Safety:** The app must never claim that a facility has accepted the referral or that an ambulance is available. The user must confirm those operational facts outside the app.

**Definition of done:** A learner can rehearse a complete referral and verbal handover; local reviewers approve the field set against their current referral form and transfer policy.

## 5. Medication-Safety and Facility-Aware Formulary

**Problem:** The existing formulary is a valuable start, but medicines, availability, concentrations, restrictions, and national guidance change. Dose calculation needs context beyond a drug name.

**Feature:** Expand the formulary into a reviewed `Medication Safety Assistant` tied to current Ethiopian EML/STG content and facility level.

**Include:**

- Medicine identity: generic name first, local brand names as optional secondary labels, dosage form, strength, route, indication, and facility availability level.
- Structured dose support: age/weight/BSA only where validated; maximum dose, frequency, duration, renal/hepatic adjustment, dilution/reconstitution, infusion rate, monitoring, and high-alert flag.
- Contraindications, interaction warnings, pregnancy/lactation information with source, allergy prompts, duplicate-class checks, and look-alike/sound-alike caution labels.
- An antibiotic view with locally approved stewardship information, cultures/tests to collect when appropriate, review/stop date prompt, and AWaRe classification where the current official list supports it.
- Stock-aware status only as an optional local facility configuration, never an assumed national availability claim.
- A prescription-writing learning checklist: right patient, medicine, dose, route, time, duration, allergies, indications, monitoring, and counselling.
- A formal reconciliation and review process when EFDA EML or STG versions change.

**Definition of done:** A user can identify whether a medicine is appropriate for the selected facility level and see dose, maximum, key monitoring, and source without relying on a brand name.

## 6. Acute-Care Bundles and Locally Approved Checklists

**Problem:** Emergency decisions are time-sensitive and spread across calculators, protocols, and memory. Checklists can improve consistency only when a local clinical team owns them.

**Feature:** A `First 10 Minutes` area with read-only, role-based action bundles and checklists.

**Include:**

- ABCDE assessment and reassessment sequence, vital signs, glucose, oxygen, IV/IO access, monitoring, and senior-help prompts.
- Locally reviewed bundles for sepsis/shock, severe asthma, anaphylaxis, convulsion/status, DKA, hypertensive emergency/eclampsia, postpartum haemorrhage, neonatal resuscitation, severe dehydration, trauma, and burns.
- A time-stamped learning timeline: `recognition`, `first actions`, `reassessment`, `escalation`, and `handover`.
- A surgery module based on the three phases of the WHO checklist: sign in, time out, sign out. Make it editable only through institutional configuration.
- Medication and equipment sections marked `confirm local availability` rather than assuming supply.
- Simulation mode with fictional cases and debrief prompts; no live patient timer claims or automatic treatment orders.

**Definition of done:** A local emergency/anaesthesia/OBGYN review group approves each bundle; all bundles include escalation thresholds and source/version metadata.

## 7. Clerkship Logbook and Competency Portfolio

**Problem:** Students need evidence of exposure, supervised practice, reflection, and progress across rotations, not just reference material.

**Feature:** An offline `Clerkship Portfolio` aligned with common Ethiopian clerkship domains and customizable by university.

**Include:**

- Rotation dashboard for internal medicine, surgery, paediatrics, OBGYN, emergency, psychiatry, orthopaedics, radiology, primary care, and elective/custom rotations.
- Procedure/encounter log fields: date, setting, broad presentation, learner role (observed/assisted/performed), supervision level, self-rating, feedback, and reflection. No patient identifiers.
- Competency lists for history, examination, clinical reasoning, communication, prescribing, procedures, ethics, infection prevention, referral, and teamwork.
- Supervisor verification through a short-lived QR code or signed local export only after an institution agrees to the model.
- Weekly learning goals, case reflection using a de-identified template, and gaps dashboard.
- Export to a PDF/CSV portfolio controlled by the learner, with a warning to follow the university policy before submission.

**Definition of done:** A student can log an encounter in under one minute, identify unmet competencies by rotation, and export a portfolio without any patient identifiers.

## 8. Skills, OSCE, and Emergency-Practice Mode

**Problem:** Reading a protocol does not demonstrate competence in examination, communication, procedures, or emergency sequence.

**Feature:** A practice-only `Skills Lab` with checklists, timed stations, and feedback prompts.

**Include:**

- OSCE stations for focused history, examination, counselling, fluid prescription, drug calculation, interpretation, referral call, and handover.
- Procedure checklists for universally appropriate foundational skills, then locally validated specialty skills: IV cannulation, aseptic technique, urinary catheterization, nasogastric tube, wound care, newborn assessment, and basic life support.
- A graded sequence: preparation, consent/communication, infection prevention, equipment, technical steps, aftercare, documentation, and escalation.
- Student self-assessment and faculty rubric mode, with institutions able to change checklists and pass criteria.
- Case timers and debriefing notes in simulation mode only.

**Definition of done:** At least ten stations are reviewed by local educators, have explicit learner-level scope, and include a source or faculty approval record.

## 9. Ethiopian Case-Based Learning and Question Bank

**Problem:** Students learn best when they apply knowledge to realistic cases, but a generic question bank may not match local burden of disease, tests, medicines, or referral pathways.

**Feature:** An offline, modular `Cases` area linked to existing protocols and calculators.

**Include:**

- Cases drawn from locally common presentations across outpatient, inpatient, emergency, ANC/postnatal, paediatrics, and primary care.
- Progressive disclosure: presenting complaint -> history/examination -> investigation choices -> interpretation -> plan -> safety/referral decision -> explanation.
- Evidence-linked multiple-choice, short-answer, and sequencing questions.
- Immediate rationale explaining why an answer is preferred and why alternatives are unsafe or unavailable at the selected level of care.
- A difficulty and rotation filter, spaced repetition, bookmarks, performance by topic, and an option to retry missed concepts.
- Educator authoring/review templates and a strict source/expiry requirement.

**Definition of done:** The first release includes a small reviewer-approved pilot set, not a large unreviewed bank; every question links to a current source or stated institutional learning objective.

## 10. Laboratory, Imaging, and Monitoring Workspace

**Problem:** The current lab screen offers reference support, but ward work requires recognizing change over time and connecting a result to the next safe action.

**Feature:** Expand into a `Results and Monitoring` learning workspace using non-identifiable values.

**Include:**

- Unit-aware entry and display for common labs, with adult/paediatric/pregnancy reference-context notes where locally verified.
- Trend cards for temperature, pulse, blood pressure, respiratory rate, oxygen saturation, glucose, urine output, weight, and selected laboratory results.
- Interpretive prompts: possible causes, urgent values, repeat/confirm advice, and which result needs senior review; never diagnose from a result alone.
- Blood-gas, ECG, fluid-balance, and medication-monitoring learning modules after expert review.
- Imaging request/read framework: clinical question, indication, pregnancy/radiation consideration, key findings to look for, and communication of urgent results.
- Link a trend to existing calculators only after verifying units and eligibility.

**Definition of done:** Users can enter fictional case data, see a trend, and access source-linked interpretation without the app storing identifiers or making a definitive diagnosis.

## 11. Discharge, Follow-Up, and Patient-Education Builder

**Problem:** Safe care continues after a ward or outpatient encounter. Students need practice communicating clearly; patients need understandable instructions and realistic follow-up plans.

**Feature:** A `Counselling and Follow-Up` builder for clinician-reviewed, locally adaptable teaching material.

**Include:**

- Diagnosis-agnostic discharge checklist: medicines, warning signs, wound/diet/activity advice, follow-up date, test result follow-up, and referral instructions.
- Plain-language patient education cards in English and Amharic first, with content reviewed by native-speaking clinical educators; add other local languages only with equivalent review.
- Teach-back prompts: what the patient should repeat in their own words.
- Ethiopian and Gregorian follow-up-date calculation, reusing the existing calendar capability.
- Condition-specific packs only after local guideline review, including danger signs and where to seek urgent care.
- Print/share is disabled by default until a facility agrees on privacy and patient-information handling.

**Definition of done:** A learner can practise a complete discharge explanation; language, clinical content, and literacy suitability are tested with intended users.

## 12. Interprofessional Nursing, Midwifery, and Pharmacy Workflows

**Problem:** Patient care is delivered by teams. Designing only for physician workflows excludes essential nursing, midwifery, pharmacy, laboratory, and health-officer work.

**Feature:** Add role-aware entry points and content co-designed with each profession.

**Include:**

- Nursing/midwifery tools: observations, fluid balance, pressure-injury prevention, medication-administration safety, escalation, handover, ANC/postnatal danger signs, and newborn care learning.
- Pharmacy tools: medication reconciliation learning, counselling, adverse drug reaction reporting pathway, storage/expiry checks, high-alert medicines, and antimicrobial stewardship review prompts.
- Health-officer and primary-care tools: triage, IMNCI/IMAI-aligned content where approved, referral readiness, community follow-up education, and facility-level service awareness.
- Shared team templates with a clear owner and read-back prompt for verbal orders.
- Content labels that state the intended professional scope and required supervision.

**Definition of done:** At least one nurse/midwife, pharmacist, and health officer participate in design review; the navigation makes their tools discoverable without hiding physician content.

## 13. Audit and Quality-Improvement Toolkit

**Problem:** Teaching hospitals and departments need simple ways to learn from processes, but patient data collection requires governance.

**Feature:** An optional `QI Toolkit` for aggregate, approved educational or departmental audits.

**Include:**

- Plan-Do-Study-Act project template, aim statement, process/outcome/balancing measures, run-chart data entry, and reflection log.
- Audit templates for locally approved topics such as handover completeness, surgical-checklist completion, antibiotic review documentation, or discharge counselling.
- Aggregate-only data rules and a pre-project approval checklist that links to facility ethics/QI requirements.
- Exportable de-identified reports with no automatic cloud sharing.
- A local administrator configuration for indicators, denominator definitions, and reporting period.

**Definition of done:** The tool cannot collect direct patient identifiers; a pilot department can complete one approved audit and export an aggregate report.

## 14. Optional Secure Integration Layer

**Problem:** Direct integration with eCHIS, HMIS, laboratory, pharmacy, or hospital record systems may be valuable, but is inappropriate until legal, technical, and clinical governance exists.

**Feature:** Build an integration-ready boundary, not an integration by default.

**Include:**

- A separate integration module with disabled-by-default connectors, per-facility configuration, least-privilege access, encrypted transport/storage, access logs, and explicit user role control.
- Open, documented data contracts and mapping reviewed by the receiving system owner.
- Consent, retention, deletion, offline conflict, downtime, and incident-response policies before any patient data flows.
- A staged pilot with one approved use case, such as opening a non-identifying educational link from an approved system, before reading or writing clinical data.
- No screen-scraping, shared credentials, or unofficial API use.

**Definition of done:** An institution's governance, security, and system owners approve a written design before any patient data is processed.

## Suggested Implementation Order

1. Build Improvements 1 and 2 first. They improve every current clinical feature and create the safety/content foundation.
2. Pilot Improvement 7 with students and educators, because it has high educational value with low patient-data risk.
3. Co-design Improvements 3 and 4 with one teaching hospital and one primary-care site using fictional cases.
4. Update the formulary through Improvement 5 before expanding medication count or adding prescribing assistance.
5. Add Improvement 6 one bundle at a time after specialty review and simulation testing.
6. Develop Improvements 8 to 12 in short pilots with the intended professional groups.
7. Consider Improvements 13 and 14 only after the governance, privacy, and content-review process is operating reliably.

## Cross-Cutting Technical Backlog

- Replace static clinical content lists with schema-validated, versioned local bundles.
- Add source/version metadata and update UI to all clinical content.
- Introduce a repository-level clinical-content review checklist and CODEOWNERS-style approval path.
- Add unit tests for all calculation engines and golden/widget tests for safety warnings.
- Add a local encrypted-storage abstraction only when a feature has an approved need for stored sensitive data.
- Build analytics only with opt-in, aggregate, privacy-preserving event data; never transmit clinical inputs by default.
- Add accessibility support: large text, screen-reader labels, contrast testing, offline-first performance budget, and low-end Android device testing.
- Add localization infrastructure before translating clinical content; every translation needs clinical review, not machine translation alone.

## Decisions Needed Before Implementing Any Item

1. Which first audience is the product priority: medical students, interns, nurses/midwives, pharmacists, or mixed ward teams?
2. Which university and clinical site will provide named reviewers and pilot users?
3. Which current national/local documents should be designated as the content source of truth for each specialty?
4. Is Hibir strictly an educational/decision-support app, or will a health facility eventually sponsor a clinical workflow deployment?
5. What languages should the first patient-facing or learner-facing content support?
6. Which of the P1 features should be the first implementation after the safety/content foundation?
