/// Ethiopian STG Clinical Protocols — offline data bundle (Phase 3).
/// Source: Ethiopian STG 4th Edition (2021), FMOH/EPHCG, WHO guidelines.
///
/// Covers 25 high-burden conditions across 5 specialties.
library;

import '../models/protocol_model.dart';

class ProtocolData {
  ProtocolData._();

  static const List<ClinicalProtocol> all = [
    // ─────────────────────────────────────────────────────────────────────────
    // INFECTIOUS DISEASES (7 conditions)
    // ─────────────────────────────────────────────────────────────────────────

    ClinicalProtocol(
      id: 'malaria_uncomplicated',
      title: 'Malaria',
      subtitle: 'Uncomplicated — P. falciparum & P. vivax',
      category: ProtocolCategory.infectious,
      searchTags: ['coartem', 'artemether', 'lumefantrine', 'chloroquine', 'falciparum', 'vivax', 'fever', 'rdt'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Ch. 3',
      presentation: [
        ProtocolBullet('Fever (may be periodic — every 48 h for P. vivax, 72 h for P. falciparum), chills, rigors'),
        ProtocolBullet('Headache, myalgia, arthralgia, malaise, nausea/vomiting'),
        ProtocolBullet('Pallor, mild splenomegaly in endemic areas'),
        ProtocolBullet('⚠️ Red Flags — suspect Severe Malaria if any:', isWarning: true, subBullets: [
          'Altered consciousness / seizure / coma',
          'Severe anaemia (Hgb < 7 g/dL)',
          'Respiratory distress (acidotic breathing)',
          'Haemoglobinuria ("black water fever")',
          'Hypoglycaemia (RBS < 2.5 mmol/L)',
          'Jaundice + other organ dysfunction',
          'Prostration (unable to sit/stand)',
        ]),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Malaria RDT (HRP-2 for P. falciparum; pLDH or Combo for P. vivax)',
          'Thick & thin blood film (species identification, parasite density)',
          'RBS (random blood sugar) — exclude hypoglycaemia',
          'Haemoglobin / haematocrit',
          'Urine dipstick (haematuria in haemoglobinuria)',
        ],
        secondaryLevel: [
          'FBC with differential (anaemia, thrombocytopaenia)',
          'Serum electrolytes, BUN, creatinine (renal function in severe disease)',
          'LFTs (bilirubin elevation, transaminases)',
          'Blood glucose (serial monitoring every 2–4 h in IV therapy)',
          'Chest X-ray (if respiratory distress — exclude pulmonary oedema)',
          'Blood culture (exclude concurrent bacteraemia in children)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('Rest, ensure oral hydration; avoid fasting (risk of hypoglycaemia)'),
        ProtocolBullet('Paracetamol 1 g PO q6h (or 15 mg/kg in children) for fever & pain control'),
        ProtocolBullet('Monitor temperature, urine output, and RBS 4–6 hourly during acute illness'),
        ProtocolBullet('Pregnancy: avoid Artemether-Lumefantrine in 1st trimester if possible — use Quinine + Clindamycin instead', isWarning: true),
        ProtocolBullet('Counsel on mosquito net use and indoor residual spraying (IRS) for prevention'),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'P. falciparum — 1st-line', bullets: [
            ProtocolBullet('Artemether-Lumefantrine (Coartem®) — 6-dose over 3 days:', subBullets: [
              '5–14 kg: 1 tablet per dose',
              '15–24 kg: 2 tablets per dose',
              '25–34 kg: 3 tablets per dose',
              '≥35 kg: 4 tablets per dose',
              'Give at 0 h, 8 h, then 12-hourly for 2 more days (Days 1 & 2)',
              'Take with food or fat-containing drink to improve absorption',
            ]),
            ProtocolBullet('+ Single low-dose Primaquine 0.25 mg/kg PO on Day 1 (gametocytocidal — reduce transmission; NOT in G6PD deficiency or pregnancy)', isHighlight: true),
          ]),
          TreatmentRegimen(label: 'P. vivax — 1st-line', bullets: [
            ProtocolBullet('Artemether-Lumefantrine as above (same dose/duration) OR Chloroquine 25 mg base/kg over 3 days (10 mg/kg Day 1, 10 mg/kg Day 2, 5 mg/kg Day 3)'),
            ProtocolBullet('Primaquine 0.25–0.5 mg/kg/day PO for 14 days — radical cure to prevent relapse', isHighlight: true, subBullets: [
              '⚠️ Test for G6PD deficiency before giving 14-day course where available',
              'Contraindicated in pregnancy; give until delivery then treat postpartum',
            ]),
          ]),
        ],
        notes: [
          'Ensure patient/caregiver understands the full 3-day course must be completed even after fever resolves.',
          'Re-assess at 48–72 hours if no improvement — consider treatment failure or mixed infection.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Any feature of Severe Malaria (see red flags above) → refer IMMEDIATELY', isWarning: true),
        ProtocolBullet('Inability to tolerate oral treatment (vomiting all doses)'),
        ProtocolBullet('Parasitaemia not clearing after 48–72 h of correct treatment'),
        ProtocolBullet('Pregnant woman with P. falciparum — refer to CEmONC/general hospital'),
        ProtocolBullet('Children < 5 kg body weight'),
      ],
    ),

    ClinicalProtocol(
      id: 'malaria_severe',
      title: 'Malaria',
      subtitle: 'Severe — P. falciparum (Hospital Protocol)',
      category: ProtocolCategory.infectious,
      searchTags: ['artesunate', 'severe malaria', 'cerebral malaria', 'blackwater', 'hypoglycaemia', 'anaemia'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Ch. 3',
      presentation: [
        ProtocolBullet('Impaired consciousness (GCS < 15) or coma (GCS ≤ 8 → Cerebral Malaria)', isWarning: true),
        ProtocolBullet('Generalised convulsions (≥2 episodes in 24 h)'),
        ProtocolBullet('Severe anaemia: Hgb < 7 g/dL (children < 5 g/dL) with heavy parasitaemia'),
        ProtocolBullet('Respiratory distress — acidotic breathing (deep, laboured)'),
        ProtocolBullet('Haemoglobinuria (red/black urine) — "black water fever"'),
        ProtocolBullet('Hypoglycaemia: RBS < 2.5 mmol/L (45 mg/dL)'),
        ProtocolBullet('Hyperparasitaemia: > 5% of RBCs parasitised'),
        ProtocolBullet('Circulatory collapse / shock (SBP < 70 mmHg in adults)'),
        ProtocolBullet('Acute renal failure: creatinine > 265 µmol/L or urine output < 400 mL/day'),
        ProtocolBullet('Pulmonary oedema (ARDS — SpO₂ < 92% on air)'),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Blood film (thick) — immediate — confirm malaria species & parasite density',
          'RBS — stat (treat hypoglycaemia immediately)',
          'Haemoglobin / haematocrit',
          'Urinalysis (haematuria, protein)',
        ],
        secondaryLevel: [
          'FBC with differential',
          'Blood glucose hourly during IV artesunate therapy',
          'Serum electrolytes + BUN/Creatinine (AKI monitoring)',
          'LFTs + bilirubin (hepatic dysfunction)',
          'Blood culture (exclude concomitant bacteraemia)',
          'LP if GCS < 11 and meningism present (exclude bacterial meningitis)',
          'Chest X-ray (pulmonary oedema)',
          'Coagulation studies if DIC suspected (APTT, PT, fibrinogen)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('Admit to HDU/ICU — senior physician review'),
        ProtocolBullet('Airway: Position unconscious patient semi-prone; intubate if GCS ≤ 8 and no improvement', isHighlight: true),
        ProtocolBullet('Oxygen via face mask to maintain SpO₂ ≥ 94%'),
        ProtocolBullet('IV access — 2 large-bore cannulae; fluid resuscitation with caution (risk of pulmonary oedema)'),
        ProtocolBullet('Hypoglycaemia treatment: 50% Dextrose 1 mL/kg IV stat (or 10% Dextrose 5 mL/kg), then maintain on 10% Dextrose infusion'),
        ProtocolBullet('Seizure management: Diazepam 0.3 mg/kg IV slowly (max 10 mg) or Rectal Diazepam 0.5 mg/kg; Phenobarbital 15 mg/kg IV for refractory seizures', isHighlight: true),
        ProtocolBullet('Anaemia: Packed Red Cells (or whole blood) if Hgb < 5 g/dL or < 7 g/dL with respiratory distress'),
        ProtocolBullet('Strict fluid balance — avoid aggressive IV fluids in adults (risk of cerebral & pulmonary oedema)'),
        ProtocolBullet('Nasogastric tube if unconscious; urinary catheter for strict I&O monitoring'),
        ProtocolBullet('Turning q2h to prevent pressure sores; mouth care', ),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'IV Artesunate — 1st-line (PREFERRED)', bullets: [
            ProtocolBullet('Artesunate IV: 2.4 mg/kg/dose at 0, 12, 24 hours, then ONCE DAILY until patient can take oral therapy (minimum 3 days)', isHighlight: true),
            ProtocolBullet('Reconstitute in 0.9% NaCl or 5% Dextrose; give IV over 1–2 minutes (bolus)'),
            ProtocolBullet('Switch to oral ACT (Coartem × 3 days) as soon as patient is able to swallow'),
          ]),
          TreatmentRegimen(label: 'Quinine — if Artesunate unavailable', bullets: [
            ProtocolBullet('Quinine dihydrochloride: Loading dose 20 mg salt/kg in 250 mL 5% Dextrose IV over 4 hours'),
            ProtocolBullet('Maintenance: 10 mg salt/kg q8h IV over 2–4 hours; switch to oral Quinine 10 mg salt/kg TID when tolerating oral'),
            ProtocolBullet('⚠️ Monitor for hypoglycaemia, QTc prolongation, cinchonism during Quinine infusion', isWarning: true),
            ProtocolBullet('Total Quinine course 7 days; add Doxycycline 100 mg PO BD × 7 days in adults (or Clindamycin in children/pregnant)'),
          ]),
          TreatmentRegimen(label: 'Concurrent Antibiotic Coverage', bullets: [
            ProtocolBullet('If suspected concurrent bacterial infection (bacteraemia / meningitis): add Ceftriaxone 2 g IV q12h (100 mg/kg/day in children, max 4 g/day) pending cultures'),
          ]),
        ],
        notes: [
          'Post-artesunate delayed haemolysis (PADH) can occur 2–4 weeks after IV artesunate in hyperparasitaemic patients — monitor Hgb after discharge.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Patient at Primary Hospital → refer to General/Specialised Hospital immediately if artesunate unavailable or condition not improving at 24 h', isWarning: true),
        ProtocolBullet('Renal failure requiring dialysis'),
        ProtocolBullet('Mechanical ventilation required (ARDS)'),
        ProtocolBullet('Neurosurgical complications (cerebral herniation)',),
      ],
    ),

    ClinicalProtocol(
      id: 'tuberculosis_pulmonary',
      title: 'Tuberculosis',
      subtitle: 'Pulmonary — Category I (New Case)',
      category: ProtocolCategory.infectious,
      searchTags: ['tb', 'rhze', 'rifampicin', 'isoniazid', 'pyrazinamide', 'ethambutol', 'afb', 'genexpert', 'dots', 'cough'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Ch. 5',
      presentation: [
        ProtocolBullet('Chronic cough > 2 weeks (the single most important symptom for TB screening in Ethiopia)'),
        ProtocolBullet('Night sweats, weight loss, loss of appetite — the "classic B symptoms"'),
        ProtocolBullet('Haemoptysis (blood-stained sputum) — especially in cavitary disease'),
        ProtocolBullet('Low-grade fever, malaise, progressive fatigue'),
        ProtocolBullet('Chest examination: may be normal, dull on percussion at apex, crackles or bronchial breath sounds'),
        ProtocolBullet('⚠️ Red Flags — suspect complicated/disseminated TB:', isWarning: true, subBullets: [
          'Severe respiratory distress (SpO₂ < 90%, RR > 30)',
          'Altered consciousness (miliary TB / TB meningitis)',
          'Signs of TB lymphadenitis, pericarditis, or pleural effusion',
          'HIV-positive with CD4 < 200 cells/µL',
        ]),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'GeneXpert MTB/RIF (preferred 1st test — detects MTB and Rifampicin resistance in 2 hours)',
          'Sputum AFB smear microscopy × 2 samples (if GeneXpert unavailable)',
          'Chest X-ray: upper lobe infiltrates, cavities, consolidation, miliary pattern',
          'HIV rapid test — mandatory in all TB suspects (Ethiopia has high HIV-TB co-infection)',
          'RBS, Weight (BMI calculation)',
        ],
        secondaryLevel: [
          'Sputum culture on Lowenstein-Jensen or MGIT (gold standard — sensitivity 80–85%; takes 2–8 weeks)',
          'Drug Susceptibility Testing (DST) if GeneXpert Rif-resistant or treatment failure',
          'FBC, LFTs (baseline before starting ATT — important for hepatotoxicity monitoring)',
          'Serum creatinine (baseline)',
          'CD4 count + HIV viral load (if HIV-positive)',
          'LP + CSF analysis if meningitis suspected',
          'Abdominal ultrasound (abdominal TB)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('Register patient in DOTS (Directly Observed Treatment Short-course) program — treatment is FREE in Ethiopia', isHighlight: true),
        ProtocolBullet('Respiratory isolation (separate room / mask) during intensive phase (first 2 months) until sputum converts to AFB-negative'),
        ProtocolBullet('Nutritional support: high-protein diet, therapeutic feeding for malnourished patients'),
        ProtocolBullet('Pyridoxine (Vitamin B6) 25–50 mg/day with Isoniazid to prevent peripheral neuropathy (especially in malnutrition, HIV, diabetes, pregnancy)'),
        ProtocolBullet('Monitor LFTs monthly (or sooner if symptomatic jaundice — stop ATT immediately)', isWarning: true),
        ProtocolBullet('Contact tracing: screen all household contacts; offer TB Preventive Treatment (TPT) to eligible contacts'),
        ProtocolBullet('If HIV-positive: start ART within 2–8 weeks of TB treatment initiation (CD4-dependent timing)', isHighlight: true),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Category I — New Case (2RHZE / 4RH)', bullets: [
            ProtocolBullet('Intensive Phase (2 months): RHZE Fixed-Dose Combination (FDC) daily', subBullets: [
              '30–39 kg: 2 tablets/day',
              '40–54 kg: 3 tablets/day',
              '55–70 kg: 4 tablets/day',
              '> 70 kg: 5 tablets/day',
              'FDC tab = Rifampicin 150 mg + Isoniazid 75 mg + Pyrazinamide 400 mg + Ethambutol 275 mg',
            ]),
            ProtocolBullet('Continuation Phase (4 months): RH FDC daily', subBullets: [
              '30–39 kg: 2 tabs (RH 150/75 mg)',
              '40–54 kg: 3 tabs',
              '55–70 kg: 4 tabs',
              '> 70 kg: 5 tabs',
            ]),
          ]),
          TreatmentRegimen(label: 'TB Preventive Treatment (TPT) — for contacts', bullets: [
            ProtocolBullet('3HP: Weekly Rifapentine + Isoniazid × 12 doses (3 months) — preferred if available'),
            ProtocolBullet('6H: Daily Isoniazid 5 mg/kg (max 300 mg) + Pyridoxine 25 mg × 6 months — widely used in Ethiopia'),
          ]),
        ],
        notes: [
          'Sputum should be re-tested at end of Month 2 (intensive phase). If still positive → extend intensive phase by 1 month.',
          'RIF-resistant TB (detected by GeneXpert) → refer to MDR-TB treatment centre immediately.',
          'Avoid antacids within 2 hours of ATT (reduces Rifampicin absorption).',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('GeneXpert Rifampicin-resistant result → refer to MDR-TB centre same day', isWarning: true),
        ProtocolBullet('Suspected extrapulmonary TB (meningitis, pericarditis, bone TB) → general/specialised hospital'),
        ProtocolBullet('Treatment failure or relapse after Cat I treatment'),
        ProtocolBullet('Severe drug-induced hepatotoxicity (ALT > 3× ULN with symptoms or > 5× ULN)'),
        ProtocolBullet('HIV-TB co-infection with CD4 < 200 → co-management with HIV clinic'),
      ],
    ),

    ClinicalProtocol(
      id: 'pneumonia_cap',
      title: 'Community-Acquired Pneumonia',
      subtitle: 'Adult — CAP (CURB-65 / CRB-65 based)',
      category: ProtocolCategory.infectious,
      searchTags: ['cap', 'pneumonia', 'cough', 'ceftriaxone', 'amoxicillin', 'azithromycin', 'curb65', 'crb65', 'chest infection'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Ch. 10',
      presentation: [
        ProtocolBullet('Fever (> 38°C), productive cough (purulent / blood-stained sputum), pleuritic chest pain'),
        ProtocolBullet('Dyspnoea, tachypnoea (RR > 20/min), reduced SpO₂'),
        ProtocolBullet('Dullness to percussion, reduced air entry, bronchial breath sounds, crepitations on auscultation'),
        ProtocolBullet('Systemic: tachycardia, hypotension, confusion in severe CAP'),
        ProtocolBullet('⚠️ Severity markers — High risk (CURB-65 ≥ 3):', isWarning: true, subBullets: [
          'Confusion (AMTS ≤ 8)',
          'Urea > 7 mmol/L (BUN > 19 mg/dL)',
          'Respiratory rate ≥ 30/min',
          'Blood pressure < 90/60 mmHg',
          'Age ≥ 65 years',
        ]),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Clinical diagnosis using CRB-65 (no urea needed — for health centres)',
          'Chest X-ray: consolidation, infiltrates (PA & lateral views)',
          'SpO₂ (pulse oximetry)',
          'RBS (steroid hyperglycaemia risk, diabetic patients)',
          'Sputum AFB/GeneXpert (if productive cough > 2 weeks — exclude TB coinfection)',
          'HIV rapid test',
        ],
        secondaryLevel: [
          'CURB-65 scoring with serum BUN/Urea',
          'FBC (leukocytosis, left shift), CRP',
          'Blood cultures × 2 sets (before antibiotics in moderate-severe CAP)',
          'Sputum Gram stain + culture (if purulent sputum)',
          'Serum electrolytes, creatinine',
          'ABG (if SpO₂ < 92% or RR > 30)',
          'Urine Legionella antigen (severe CAP)',
          'Procalcitonin (guides antibiotic stewardship)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('Sit upright (45°) — improves diaphragmatic excursion and reduces aspiration risk'),
        ProtocolBullet('Oxygen: target SpO₂ 94–98% (88–92% in known COPD) via nasal prongs or mask'),
        ProtocolBullet('IV access + fluid replacement if tachycardia / hypotension (250–500 mL NS bolus)'),
        ProtocolBullet('Antipyretics: Paracetamol 1 g PO/IV q6h; adequate analgesia for pleuritic pain'),
        ProtocolBullet('Encourage oral fluids; IV maintenance if unable to take oral'),
        ProtocolBullet('Chest physiotherapy in patients with mucus plugging/lobar collapse'),
        ProtocolBullet('Monitor: vitals q4h, SpO₂ continuous in severe CAP, urine output'),
        ProtocolBullet('⚠️ Do NOT routinely use corticosteroids in CAP unless severe septic shock or COPD exacerbation', isWarning: true),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Low Risk — CRB-65 Score 0 (Outpatient)', bullets: [
            ProtocolBullet('Amoxicillin 500 mg–1 g PO TID × 5–7 days', isHighlight: true),
            ProtocolBullet('Alternative (atypical coverage): Azithromycin 500 mg PO OD × 5 days OR Clarithromycin 500 mg PO BD × 7 days'),
            ProtocolBullet('Penicillin allergy: Levofloxacin 750 mg PO OD × 5 days (if available)'),
          ]),
          TreatmentRegimen(label: 'Moderate Risk — CRB-65 Score 1–2 (Inpatient)', bullets: [
            ProtocolBullet('Amoxicillin-Clavulanic acid 1.2 g IV q8h (or 875/125 mg PO BD) + Azithromycin 500 mg PO/IV OD', isHighlight: true),
            ProtocolBullet('Alternative: Ceftriaxone 1–2 g IV OD + Azithromycin 500 mg PO/IV OD'),
            ProtocolBullet('Step-down to oral when clinically improving (temp < 37.8°C, HR < 100, RR < 24, SpO₂ > 94% on air)'),
          ]),
          TreatmentRegimen(label: 'Severe CAP — CRB-65 Score 3–4 (ICU/HDU)', bullets: [
            ProtocolBullet('Ceftriaxone 2 g IV q12h + Azithromycin 500 mg IV OD × 5–7 days', isHighlight: true),
            ProtocolBullet('If Pseudomonas risk (bronchiectasis, recent antibiotic use): add Piperacillin-Tazobactam 4.5 g IV q6h'),
            ProtocolBullet('If influenza confirmed/suspected: add Oseltamivir 75 mg PO BD × 5 days'),
          ]),
        ],
        notes: [
          'Total treatment duration: 5 days for low risk, 7–10 days for moderate/severe CAP.',
          'Always exclude TB before starting antibiotics if cough > 2 weeks.',
          'If no clinical improvement after 48–72 h of antibiotics: re-assess for resistance, atypicals, empyema, or wrong diagnosis.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('CURB-65/CRB-65 score ≥ 3 or SpO₂ < 90% on supplemental oxygen → HDU/ICU', isWarning: true),
        ProtocolBullet('Septic shock (MAP < 65 mmHg despite fluid resuscitation)'),
        ProtocolBullet('Need for mechanical ventilation (ARDS)'),
        ProtocolBullet('Empyema or parapneumonic effusion requiring thoracocentesis'),
        ProtocolBullet('Failure to respond to 72 h appropriate antibiotics'),
      ],
    ),

    ClinicalProtocol(
      id: 'typhoid_fever',
      title: 'Typhoid Fever',
      subtitle: 'Enteric Fever — Salmonella typhi',
      category: ProtocolCategory.infectious,
      searchTags: ['typhoid', 'salmonella', 'enteric fever', 'widal', 'ceftriaxone', 'ciprofloxacin', 'rose spots', 'splenomegaly'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Ch. 4',
      presentation: [
        ProtocolBullet('Stepwise progressive fever (rising daily) for 1–3 weeks, often > 39–40°C'),
        ProtocolBullet('Relative bradycardia (pulse-temperature dissociation) — pulse does not rise proportionally with fever'),
        ProtocolBullet('Headache, malaise, anorexia, constipation (early) then diarrhoea (late)'),
        ProtocolBullet('"Rose spots" — faint salmon-coloured macules on trunk (10–20% of cases)'),
        ProtocolBullet('Splenomegaly, mild hepatomegaly, coated tongue'),
        ProtocolBullet('⚠️ Complications (Week 3+) — life-threatening:', isWarning: true, subBullets: [
          'Intestinal perforation — sudden severe peritonism, rigid abdomen, air under diaphragm on X-ray',
          'Gastrointestinal haemorrhage — melaena, haematochezia, haemodynamic instability',
          'Encephalopathy — confusion, delirium, coma ("typhoid state")',
          'Myocarditis, hepatitis, DIC',
        ]),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Widal test (Salmonella O & H titres) — ≥ 1:160 suggestive in non-endemic area; interpret carefully in endemic Ethiopia (frequent false-positives)',
          'Malaria RDT (exclude co-infection in endemic areas)',
          'FBC: leukopenia with relative lymphocytosis (classic), anaemia in prolonged disease',
          'Urine dipstick',
          'Chest X-ray PA if abdominal perforation suspected (free air under diaphragm)',
        ],
        secondaryLevel: [
          'Blood culture × 2–3 sets (BEFORE antibiotics — gold standard; 80–90% positive in Week 1)',
          'Stool culture (Week 2–3)',
          'Urine culture (Week 3)',
          'Bone marrow culture (highest sensitivity ~95% even after antibiotics started)',
          'Serum electrolytes, LFTs, creatinine',
          'LFTs (hepatitis — ALT/AST often mildly elevated)',
          'Prothrombin time / INR (if DIC or severe hepatitis)',
          'Abdominal X-ray / Erect CXR (perforation: free air under diaphragm)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('Bed rest — minimize risk of perforation from vigorous activity'),
        ProtocolBullet('Soft diet during acute illness; advance to normal diet as tolerated'),
        ProtocolBullet('Oral rehydration; IV fluids if dehydrated or vomiting (Ringer\'s Lactate or Normal Saline)'),
        ProtocolBullet('Antipyretics: Paracetamol only — avoid Aspirin (risk of haemorrhage) and Ibuprofen', isWarning: true),
        ProtocolBullet('Monitor stool frequency, abdominal girth, and for signs of perforation q4–6h'),
        ProtocolBullet('Enteric precautions: dedicated toilet/bedpan, strict hand hygiene, liquid stools disposed carefully'),
        ProtocolBullet('⚠️ Dexamethasone 3 mg/kg IV then 1 mg/kg q6h × 8 doses for typhoid encephalopathy (ONLY with culture-confirmed disease at specialised centre)', isHighlight: true),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: '1st-line — Uncomplicated', bullets: [
            ProtocolBullet('Ciprofloxacin 500 mg PO BD × 7–14 days (use only if local susceptibility pattern permits — check for quinolone resistance)', isHighlight: true),
            ProtocolBullet('Alternative: Azithromycin 1 g PO loading dose, then 500 mg OD × 6 days (good for MDR strains)'),
          ]),
          TreatmentRegimen(label: '1st-line — Severe / Complicated', bullets: [
            ProtocolBullet('Ceftriaxone 2–4 g IV OD × 10–14 days (drug of choice for severe typhoid in Ethiopia)', isHighlight: true),
            ProtocolBullet('Oral step-down to Azithromycin when clinically stable'),
          ]),
          TreatmentRegimen(label: 'Intestinal Perforation — Surgical Emergency', bullets: [
            ProtocolBullet('Emergency surgical consultation — laparotomy + primary repair or resection', isWarning: true),
            ProtocolBullet('Pre-op: IV fluids, NG tube, urinary catheter, blood cross-match'),
            ProtocolBullet('Broad-spectrum IV antibiotics: Ceftriaxone + Metronidazole 500 mg IV q8h'),
          ]),
        ],
        notes: [
          'Treatment duration: 7 days for uncomplicated (Ciprofloxacin), 10–14 days for severe/complicated disease.',
          'Chronic carrier state (> 3 months): Ciprofloxacin 750 mg BD × 4 weeks (if no gallstones) — report to infection control.',
          'Vaccination with Typhoid Vi polysaccharide vaccine for close contacts and travellers.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Intestinal perforation — EMERGENCY surgical referral', isWarning: true),
        ProtocolBullet('Gastrointestinal haemorrhage requiring transfusion or endoscopy'),
        ProtocolBullet('Typhoid encephalopathy (confusion, coma)'),
        ProtocolBullet('Failure to improve after 5 days of appropriate antibiotics'),
        ProtocolBullet('Myocarditis, hepatitis, or DIC'),
      ],
    ),

    ClinicalProtocol(
      id: 'bacterial_meningitis',
      title: 'Acute Bacterial Meningitis',
      subtitle: 'Adults & Children > 3 months',
      category: ProtocolCategory.infectious,
      searchTags: ['meningitis', 'ceftriaxone', 'dexamethasone', 'csf', 'lumbar puncture', 'kernig', 'brudzinski', 'photophobia', 'neck stiffness'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Ch. 12',
      presentation: [
        ProtocolBullet('Classic triad: Headache + Fever + Neck stiffness (present in < 50% — absence does NOT exclude meningitis)'),
        ProtocolBullet('Photophobia, phonophobia, vomiting'),
        ProtocolBullet('Kernig\'s sign (pain on knee extension with hip flexed) and Brudzinski\'s sign (involuntary knee flexion on neck flexion)'),
        ProtocolBullet('Altered consciousness (GCS < 15), confusion, irritability'),
        ProtocolBullet('Petechial / purpuric rash → Meningococcal septicaemia (treat as emergency)', isWarning: true),
        ProtocolBullet('⚠️ Do NOT delay antibiotics for CT or LP if clinical diagnosis is clear', isWarning: true),
        ProtocolBullet('In infants < 3 months: bulging fontanelle, high-pitched cry, seizures, poor feeding — fever may be absent'),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Clinical diagnosis — start antibiotics IMMEDIATELY if meningitis suspected and LP delayed',
          'Malaria RDT / blood film (exclude cerebral malaria)',
          'RBS (meningitis hypoglycaemia vs hypoglycaemic coma)',
          'Blood culture × 2 (before antibiotics if can do within 5 min)',
        ],
        secondaryLevel: [
          'CT head (BEFORE LP ONLY if: papilloedema, focal neurological deficit, GCS < 10, immunocompromised, or seizure within 1 week)',
          'LP: opening pressure, appearance, cell count (WBC), differential, protein, glucose, Gram stain, culture & sensitivity',
          'CSF Interpretation (classic bacterial): WBC > 1000 (PMN predominance), protein > 1 g/L, glucose < 2.2 mmol/L or CSF:serum glucose < 0.4',
          'FBC (leukocytosis), CRP, serum electrolytes',
          'HIV rapid test',
          'Serum procalcitonin (if available)',
          'CXR (pneumococcal pneumonia source)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('⚠️ TIME CRITICAL — Antibiotics within 30 minutes of clinical diagnosis, do NOT wait for LP', isWarning: true, isHighlight: true),
        ProtocolBullet('Elevate head of bed to 30° to reduce ICP; avoid hip flexion'),
        ProtocolBullet('Oxygen via mask (target SpO₂ ≥ 94%)'),
        ProtocolBullet('IV access; fluid management: euvolaemia (avoid overhydration causing cerebral oedema; avoid SIADH hyponatraemia)'),
        ProtocolBullet('Seizure control: Diazepam 0.3 mg/kg IV (max 10 mg); Phenobarbital 15–20 mg/kg IV for status epilepticus'),
        ProtocolBullet('ICP management: Mannitol 0.5–1 g/kg IV over 20 min (if signs of herniation — pupillary asymmetry, Cushing triad)'),
        ProtocolBullet('Monitor GCS hourly; CT if neurological deterioration'),
        ProtocolBullet('Strict I&O; correct hyponatraemia cautiously (max 10 mmol/L/day correction)'),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: '1st-line — Empirical (Adult)', bullets: [
            ProtocolBullet('Ceftriaxone 2 g IV q12h × 10–14 days', isHighlight: true),
            ProtocolBullet('Dexamethasone 0.4 mg/kg IV q12h × 4 days (give FIRST DOSE before or with first antibiotic dose to reduce inflammation and hearing loss)', isHighlight: true),
            ProtocolBullet('If Listeria suspected (age > 50, immunocompromised, pregnant): add Ampicillin 2 g IV q4h'),
          ]),
          TreatmentRegimen(label: '1st-line — Children (> 3 months)', bullets: [
            ProtocolBullet('Ceftriaxone 100 mg/kg/day IV in 2 divided doses (max 4 g/day) × 10–14 days', isHighlight: true),
            ProtocolBullet('Dexamethasone 0.15 mg/kg IV q6h × 4 days (before/with first antibiotic dose)'),
          ]),
          TreatmentRegimen(label: 'Penicillin allergy', bullets: [
            ProtocolBullet('Chloramphenicol 25 mg/kg IV q6h (max 4 g/day) — available in Ethiopia; bactericidal for pneumococcus/meningococcus'),
            ProtocolBullet('Or Meropenem 2 g IV q8h (if available and severe penicillin allergy)'),
          ]),
        ],
        notes: [
          'Pneumococcal meningitis (S. pneumoniae): 10–14 days; Meningococcal: 7 days; Listeria: 21 days.',
          'Contact prophylaxis for Meningococcal: Ciprofloxacin 500 mg PO single dose (adults) or Rifampicin 10 mg/kg BD × 2 days for close household contacts.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Give FIRST DOSE of antibiotics then refer from primary to general/specialised hospital', isWarning: true, isHighlight: true),
        ProtocolBullet('GCS ≤ 8 or rapidly deteriorating — ICU admission'),
        ProtocolBullet('Signs of raised ICP (Cushing reflex: hypertension + bradycardia + irregular breathing)'),
        ProtocolBullet('Failure to improve at 48 h — repeat LP, consider resistant organisms'),
      ],
    ),

    ClinicalProtocol(
      id: 'sepsis_shock',
      title: 'Sepsis & Septic Shock',
      subtitle: 'Adult — Sepsis-3 Criteria',
      category: ProtocolCategory.infectious,
      searchTags: ['sepsis', 'shock', 'sofa', 'qsofa', 'vasopressor', 'norepinephrine', 'broad spectrum antibiotics', 'septic shock', 'organ failure'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Ch. 1 (Emergency)',
      presentation: [
        ProtocolBullet('Sepsis (Sepsis-3): Suspected infection + acute organ dysfunction (SOFA score increase ≥ 2)'),
        ProtocolBullet('qSOFA screening (bedside — 2 of 3 = high risk): RR ≥ 22, Altered mentation (GCS < 15), SBP ≤ 100 mmHg'),
        ProtocolBullet('Fever (> 38.3°C) OR hypothermia (< 36°C), tachycardia (HR > 90), tachypnoea (RR > 20)'),
        ProtocolBullet('Septic Shock (highest mortality): Sepsis + vasopressor requirement to maintain MAP ≥ 65 mmHg + serum lactate > 2 mmol/L despite adequate fluid resuscitation', isWarning: true),
        ProtocolBullet('Common sources in Ethiopia:', subBullets: [
          'Urinary tract (pyelonephritis, obstructive uropathy)',
          'Lung (pneumonia, TB-IRIS)',
          'Abdomen (typhoid perforation, puerperal sepsis, biliary sepsis)',
          'Skin/soft tissue (tropical ulcers, diabetic foot)',
          'CNS (bacterial meningitis)',
          'Malaria (cerebral malaria → do not miss co-infection)',
        ]),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'RBS (exclude hypoglycaemia), temperature, HR, RR, BP, GCS',
          'Malaria RDT (must exclude in malaria-endemic Ethiopia)',
          'Urinalysis / dipstick (UTI source)',
          'SpO₂',
        ],
        secondaryLevel: [
          'Blood cultures × 2 sets (within 1 hour; draw BEFORE antibiotics if < 45 min delay)',
          'Serum lactate (> 2 mmol/L = early shock; > 4 = severe shock)',
          'FBC (leukocytosis, left shift, thrombocytopaenia)',
          'Serum creatinine, BUN (AKI)',
          'LFTs (hepatic dysfunction)',
          'Serum bilirubin (jaundice in sepsis)',
          'PT/INR, APTT, fibrinogen, D-dimer (DIC screen)',
          'CXR (pneumonia source)',
          'Urine culture, wound swab, CSF as clinically indicated',
          'Procalcitonin + CRP (if available — guides antibiotic stewardship)',
          'ABG (metabolic acidosis — pH < 7.35, lactate)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('⚠️ "SOFA Bundle" — complete all within 1 hour of diagnosis (Hour-1 Bundle)', isWarning: true, isHighlight: true, subBullets: [
          '1. Blood cultures before antibiotics',
          '2. Broad-spectrum antibiotics',
          '3. 30 mL/kg IV crystalloid (NS or RL) if hypotensive or lactate ≥ 4 mmol/L',
          '4. Vasopressors if MAP < 65 mmHg after 1 L fluids',
          '5. Measure lactate — remeasure if initial > 2 mmol/L',
        ]),
        ProtocolBullet('Fluid resuscitation: 250–500 mL boluses of NS or RL; reassess after each bolus (JVP, crackles, S3); target MAP ≥ 65 mmHg, UO ≥ 0.5 mL/kg/h, lactate clearance'),
        ProtocolBullet('Vasopressors (if MAP < 65 despite ≥ 30 mL/kg fluid): Norepinephrine 0.01–3 mcg/kg/min (1st choice); add Vasopressin 0.03 units/min if high-dose NE required', isHighlight: true),
        ProtocolBullet('Oxygen: nasal prongs → mask → HFNO/NIV → intubation as required; target SpO₂ 94–98%'),
        ProtocolBullet('Source control: drain abscess, remove infected catheter/device, surgical debridement as needed within 6–12 h'),
        ProtocolBullet('Glucose control: target 7.8–10 mmol/L (140–180 mg/dL) with insulin infusion if > 10; avoid hypoglycaemia'),
        ProtocolBullet('Stress ulcer prophylaxis: Pantoprazole 40 mg IV OD (if on ventilator or coagulopathy)'),
        ProtocolBullet('DVT prophylaxis: Enoxaparin 40 mg SC OD (once bleeding risk acceptable)'),
        ProtocolBullet('Hydrocortisone 200 mg/day IV (as 50 mg q6h or infusion) in refractory vasopressor-dependent septic shock', isHighlight: true),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Empirical Broad-Spectrum (adjust after cultures)', bullets: [
            ProtocolBullet('Community-acquired sepsis, unknown source: Ceftriaxone 2 g IV q12h + Metronidazole 500 mg IV q8h (for abdominal/pelvic source)', isHighlight: true),
            ProtocolBullet('If healthcare-associated / ICU: Piperacillin-Tazobactam 4.5 g IV q6h + Gentamicin 5–7 mg/kg IV OD (monitor levels and renal function)'),
            ProtocolBullet('If meningitis not excluded: add Ceftriaxone as above; consider Dexamethasone'),
            ProtocolBullet('If Staph aureus/MRSA risk: add Vancomycin (if available)'),
          ]),
          TreatmentRegimen(label: 'Puerperal Sepsis', bullets: [
            ProtocolBullet('Ampicillin 2 g IV q6h + Gentamicin 5 mg/kg IV OD + Metronidazole 500 mg IV q8h', isHighlight: true),
          ]),
        ],
        notes: [
          'De-escalate antibiotics at 48–72 h based on culture results and clinical response.',
          'Total antibiotic duration: 7–10 days for most sources (shorter for UTI, longer for endocarditis/osteomyelitis).',
          'Procalcitonin-guided de-escalation: stop when < 0.25–0.5 mcg/L if clinically improving.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Vasopressor requirement → immediate ICU/HDU admission', isWarning: true),
        ProtocolBullet('Mechanical ventilation needed (ARDS, refractory hypoxaemia)'),
        ProtocolBullet('Renal replacement therapy (AKI with fluid overload, severe uraemia, hyperkalaemia)'),
        ProtocolBullet('Surgical source requiring OT (perforation, abscess, necrotising fasciitis)'),
      ],
    ),

    // ─────────────────────────────────────────────────────────────────────────
    // OBSTETRICS & GYNECOLOGY (5 conditions)
    // ─────────────────────────────────────────────────────────────────────────

    ClinicalProtocol(
      id: 'preeclampsia_eclampsia',
      title: 'Pre-eclampsia & Eclampsia',
      subtitle: 'Severe Pre-eclampsia / Eclampsia Management',
      category: ProtocolCategory.obgyn,
      searchTags: ['preeclampsia', 'eclampsia', 'mgso4', 'magnesium', 'pritchard', 'zuspan', 'hydralazine', 'labetalol', 'nifedipine', 'seizure pregnancy', 'hypertension pregnancy'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — ObGyn Ch. 2',
      presentation: [
        ProtocolBullet('Pre-eclampsia: New-onset hypertension (SBP ≥ 140 OR DBP ≥ 90 mmHg) at ≥ 20 weeks gestation + proteinuria (≥ 1+ on dipstick or ≥ 300 mg/24h)'),
        ProtocolBullet('Severe Pre-eclampsia — any of:', isWarning: true, subBullets: [
          'SBP ≥ 160 OR DBP ≥ 110 mmHg (on 2 readings ≥ 6 hours apart)',
          'Proteinuria > 2+ (severe) or oliguria (< 400 mL/24h)',
          'Severe headache / visual disturbance (blurring, flashes)',
          'Epigastric / right upper quadrant pain (hepatic involvement)',
          'Pulmonary oedema (PO₂ < 90%)',
          'Thrombocytopenia (platelets < 100,000)',
          'HELLP syndrome: Haemolysis + Elevated Liver enzymes + Low Platelets',
        ]),
        ProtocolBullet('Eclampsia: Generalised tonic-clonic convulsion in a pre-eclamptic woman (may occur antenatally, intrapartum, or postpartum ≤ 7 days)'),
        ProtocolBullet('HELLP Syndrome: RUQ pain, nausea/vomiting, haematuria/haemoglobinuria, jaundice, rapidly deteriorating platelets', isWarning: true),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'BP measurement (correct technique — seated, arm at heart level, appropriate cuff size) × 2 readings',
          'Urine dipstick for protein (≥ 1+ triggers further workup)',
          'Urinary catheter + strict hourly urine output monitoring',
          'FHR assessment (CTG if available or Doppler)',
          'Fetal presentation and position',
        ],
        secondaryLevel: [
          'FBC (thrombocytopenia — hallmark of HELLP)',
          'LFTs: ALT, AST, LDH (elevated in HELLP), bilirubin',
          'Serum creatinine, BUN (renal function)',
          'Serum uric acid (elevated in pre-eclampsia)',
          'Coagulation studies: PT, APTT, fibrinogen (DIC in HELLP)',
          '24-hour urine protein (or spot protein:creatinine ratio)',
          'Obstetric ultrasound (fetal biometry, placenta, liquor volume — IUGR assessment)',
          'CTG (continuous fetal heart rate monitoring)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('⚠️ DEFINITIVE TREATMENT = DELIVERY — expedite delivery once mother is stabilised', isWarning: true, isHighlight: true),
        ProtocolBullet('Left lateral position (reduces aortocaval compression; improves uteroplacental perfusion)'),
        ProtocolBullet('Oxygen via mask (target SpO₂ ≥ 95%) in eclampsia or severe pulmonary oedema'),
        ProtocolBullet('IV access (2 lines) + urinary catheter; strict hourly fluid balance'),
        ProtocolBullet('Fluid restriction: 80–100 mL/h (avoid overhydration — risk of pulmonary oedema in pre-eclampsia)', isWarning: true),
        ProtocolBullet('NPO if delivery anticipated or eclampsia (aspiration risk)'),
        ProtocolBullet('Airway management during seizure: lateral position, suction, oxygen, protect from injury'),
        ProtocolBullet('Monitor: BP q15min during acute treatment, hourly UO, patellar reflexes before each MgSO₄ dose', isHighlight: true),
        ProtocolBullet('Betamethasone 12 mg IM q24h × 2 doses if < 34 weeks and delivery expected within 7 days (fetal lung maturity)'),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'MgSO₄ — Seizure Prevention & Treatment', bullets: [
            ProtocolBullet('Pritchard Regimen (preferred in resource-limited settings):', isHighlight: true, subBullets: [
              'Loading: 4 g IV (20% soln) over 5–10 min PLUS 10 g IM (50% soln, 5 g in each buttock with 1 mL 2% Lignocaine)',
              'Maintenance: 5 g IM q4h into alternating buttocks',
              'Continue for 24 h after delivery or last seizure (whichever is later)',
            ]),
            ProtocolBullet('Zuspan Regimen (requires IV pump/infusion):', subBullets: [
              'Loading: 4 g IV over 10–15 min',
              'Maintenance: 1 g/h continuous IV infusion',
            ]),
            ProtocolBullet('⚠️ Safety checks BEFORE EACH maintenance dose:', isWarning: true, subBullets: [
              '✅ Patellar knee-jerk reflex present',
              '✅ Respiratory rate ≥ 16/min',
              '✅ Urine output ≥ 30 mL/h (≥ 100 mL/4h)',
            ]),
            ProtocolBullet('MgSO₄ Toxicity Antidote: Calcium Gluconate 10% — 10 mL IV slowly over 10 min + stop MgSO₄ + give O₂', isWarning: true),
          ]),
          TreatmentRegimen(label: 'Antihypertensives — for SBP ≥ 160 or DBP ≥ 110 mmHg', bullets: [
            ProtocolBullet('Hydralazine 5 mg IV slowly over 5 min; repeat q20min to max 20 mg (1st choice IV in Ethiopia)', isHighlight: true),
            ProtocolBullet('Labetalol 20 mg IV bolus, then 40 mg after 10 min, then 80 mg q10min to max 300 mg total'),
            ProtocolBullet('Nifedipine 10–20 mg PO/sublingual; can repeat 20 mg PO after 30 min if needed (for oral route)'),
            ProtocolBullet('Target BP: 140–150 / 90–100 mmHg (do NOT lower too rapidly — risks placental insufficiency)', isWarning: true),
          ]),
        ],
        notes: [
          'Recurrent eclamptic seizure on MgSO₄: give additional 2 g IV MgSO₄ over 5 min.',
          'Postpartum pre-eclampsia: continue antihypertensives for ≥ 6 weeks; avoid NSAIDs (worsen BP).',
          'HELLP syndrome: delivery is definitive; consider Dexamethasone 10 mg IV q12h to accelerate platelet recovery.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Any woman with severe pre-eclampsia / eclampsia — give pre-referral loading dose of MgSO₄ + antihypertensive, then TRANSFER immediately', isWarning: true, isHighlight: true),
        ProtocolBullet('HELLP syndrome — requires general/specialised hospital with blood bank (FFP, platelets)'),
        ProtocolBullet('Gestational age < 34 weeks (Betamethasone + referral for specialist care)'),
        ProtocolBullet('Fetal distress requiring emergency Caesarean section'),
        ProtocolBullet('Pulmonary oedema, AKI, liver rupture'),
      ],
    ),

    ClinicalProtocol(
      id: 'pph',
      title: 'Postpartum Haemorrhage (PPH)',
      subtitle: 'Primary PPH — Active Management',
      category: ProtocolCategory.obgyn,
      searchTags: ['pph', 'postpartum haemorrhage', 'oxytocin', 'misoprostol', 'ergometrine', 'tranexamic acid', 'uterine atony', 'bimanual compression', 'retained placenta'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — ObGyn Ch. 4',
      presentation: [
        ProtocolBullet('Primary PPH: Blood loss ≥ 500 mL within 24 h of vaginal delivery (≥ 1000 mL after Caesarean section)'),
        ProtocolBullet('"4Ts" — causes of PPH:', subBullets: [
          '🔴 Tone (Uterine Atony) — most common, 75–80% of cases: soft/boggy uterus, no fundal tone',
          '🔴 Tissue (Retained Placenta/Clots) — incomplete placenta, succenturiate lobe',
          '🔴 Trauma (Lacerations) — vaginal, cervical, or uterine tears',
          '🔴 Thrombin (Coagulopathy) — DIC, HELLP, pre-existing coagulopathy',
        ]),
        ProtocolBullet('Signs of haemodynamic compromise: tachycardia (HR > 100), hypotension (SBP < 90 mmHg), pallor, cold extremities, oliguria', isWarning: true),
        ProtocolBullet('Estimated blood loss: call for help when EBL ≥ 500 mL postpartum or patient shows signs of shock', isWarning: true),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Clinical assessment: uterine tone (fundal massage), inspection of placenta (completeness), vaginal/perineal examination (tears)',
          'BP, HR, RR — haemodynamic status',
          'Urinary catheter — monitor hourly output',
          'Blood group and crossmatch (2–4 units packed red cells)',
        ],
        secondaryLevel: [
          'FBC (Hgb, haematocrit, platelet count)',
          'Coagulation screen: PT, APTT, fibrinogen, D-dimer (DIC)',
          'Blood cultures if puerperal sepsis suspected',
          'Kleihauer-Betke test (Rh-negative mother with suspected feto-maternal haemorrhage)',
          'Ultrasound (retained products of conception)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('⚠️ CALL FOR HELP IMMEDIATELY — PPH requires team response', isWarning: true, isHighlight: true),
        ProtocolBullet('Two large-bore IV cannulae (16G or larger) + blood samples + start IV fluids'),
        ProtocolBullet('IV crystalloid: 1–2 L Ringer\'s Lactate rapidly to restore circulation (avoid over-diluting clotting factors)'),
        ProtocolBullet('Uterine massage: bimanual fundal massage — sustained pressure until uterus contracts'),
        ProtocolBullet('Bladder catheterisation (distended bladder prevents uterine contraction)'),
        ProtocolBullet('Oxygen 10–15 L/min via non-rebreather mask'),
        ProtocolBullet('Blood transfusion: packed red cells when Hgb < 8 g/dL or ongoing haemodynamic instability; FFP for coagulopathy', isHighlight: true),
        ProtocolBullet('Manual removal of placenta if retained (under IV analgesia/anaesthesia at operating theatre)'),
        ProtocolBullet('Repair all lacerations under adequate anaesthesia'),
        ProtocolBullet('Uterine tamponade (condom catheter): insert condom-tipped Foley, inflate with 250–500 mL NS — highly effective in atony', isHighlight: true),
        ProtocolBullet('Surgical options (in escalating order): B-Lynch suture, bilateral uterine artery ligation, internal iliac artery ligation, hysterectomy (last resort)', isWarning: true),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Prevention — AMTSL (Active Management of Third Stage)', bullets: [
            ProtocolBullet('Oxytocin 10 IU IM within 1 minute of delivery of baby (1st choice — does not cause hypertension)', isHighlight: true),
            ProtocolBullet('Controlled cord traction + uterine massage after delivery of placenta'),
          ]),
          TreatmentRegimen(label: 'Treatment — Uterotonic Escalation', bullets: [
            ProtocolBullet('Step 1 — Oxytocin 20–40 IU in 1000 mL NS/RL at 60 drops/min IV infusion', isHighlight: true),
            ProtocolBullet('Step 2 — Ergometrine (Methylergometrine) 0.2 mg IM (contraindicated in hypertension, pre-eclampsia, cardiac disease)', isWarning: true),
            ProtocolBullet('Step 3 — Misoprostol 800 mcg sublingual or rectal (if no other uterotonic available or as adjunct)'),
            ProtocolBullet('Step 4 — Tranexamic Acid (TXA) 1 g IV over 10 min (within 3 hours of delivery)', isHighlight: true, subBullets: [
              'Repeat 1 g IV if bleeding continues after 30 min OR restarts within 24 h',
              'Reduces PPH mortality by ~30% (WOMAN Trial)',
            ]),
            ProtocolBullet('Step 5 — Carboprost (PGF2α) 0.25 mg IM q15min × max 8 doses (if available)'),
          ]),
        ],
        notes: [
          'Do NOT use Ergometrine if BP ≥ 140/90 or cardiac disease.',
          'Document all blood products given (consent, cross-match, volume, adverse reactions).',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('PPH not responding to uterotonic therapy at primary hospital → URGENT referral with active resuscitation en route', isWarning: true),
        ProtocolBullet('Suspected uterine rupture (sudden cessation of contractions, fetal parts palpable in abdomen)'),
        ProtocolBullet('DIC requiring FFP, cryoprecipitate, or platelets'),
        ProtocolBullet('Need for surgical haemostasis (B-Lynch, hysterectomy) — general/specialised hospital with OT and blood bank'),
      ],
    ),

    ClinicalProtocol(
      id: 'puerperal_sepsis',
      title: 'Puerperal Sepsis',
      subtitle: 'Postpartum Infection — Endometritis & Sepsis',
      category: ProtocolCategory.obgyn,
      searchTags: ['puerperal sepsis', 'endometritis', 'postpartum infection', 'ampicillin', 'gentamicin', 'metronidazole', 'uterine tenderness', 'postpartum fever'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — ObGyn Ch. 5',
      presentation: [
        ProtocolBullet('Fever ≥ 38.5°C OR two readings ≥ 38°C more than 4 hours apart within the first 10 days postpartum (Day 1 excluded)'),
        ProtocolBullet('Uterine tenderness on palpation, subinvolution (large/soft uterus)'),
        ProtocolBullet('Offensive/foul-smelling lochia'),
        ProtocolBullet('Lower abdominal pain, suprapubic tenderness'),
        ProtocolBullet('⚠️ Signs of severe sepsis/septic shock: HR > 100, RR > 20, BP < 90/60, altered consciousness, cold extremities', isWarning: true),
        ProtocolBullet('Other causes to exclude: wound infection (Caesarean/perineal), UTI, mastitis, breast abscess, DVT/pulmonary embolism'),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Temperature, HR, RR, BP — vital signs',
          'Urine dipstick + midstream urine culture',
          'Wound inspection (CS wound, perineal sutures)',
          'Breast examination (mastitis)',
        ],
        secondaryLevel: [
          'FBC (leukocytosis with left shift)',
          'Blood cultures × 2 (before antibiotics)',
          'Endocervical / high vaginal swab for Gram stain and culture',
          'Pelvic ultrasound (retained products, pelvic abscess)',
          'CRP, procalcitonin',
          'Serum lactate (if septic shock suspected)',
          'Coagulation screen (DIC in severe sepsis)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('Hospital admission — IV antibiotics immediately after cultures drawn'),
        ProtocolBullet('IV access + fluid resuscitation if haemodynamically unstable (see Sepsis protocol)'),
        ProtocolBullet('Urinary catheter + strict hourly urine output'),
        ProtocolBullet('Drainage: evacuate retained products of conception (surgical curettage) under ultrasound guidance if present', isHighlight: true),
        ProtocolBullet('Wound care: open and drain infected wound if CS wound dehiscence'),
        ProtocolBullet('Encourage breastfeeding to continue (unless mastitis with abscess)'),
        ProtocolBullet('Monitor: vitals q4h, uterine involution daily, lochia character'),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: '1st-line — IV Triple Therapy', bullets: [
            ProtocolBullet('Ampicillin 2 g IV q6h + Gentamicin 5 mg/kg IV OD + Metronidazole 500 mg IV q8h', isHighlight: true),
            ProtocolBullet('Continue IV until patient is afebrile for 48 h, then switch to oral Amoxicillin + Metronidazole to complete 7–14 days'),
          ]),
          TreatmentRegimen(label: 'Alternative (Clindamycin-based)', bullets: [
            ProtocolBullet('Clindamycin 900 mg IV q8h + Gentamicin 5 mg/kg IV OD (particularly effective against anaerobes including Group B Strep)'),
          ]),
          TreatmentRegimen(label: 'Severe Septic Shock', bullets: [
            ProtocolBullet('Piperacillin-Tazobactam 4.5 g IV q6h + Gentamicin (if no renal failure)'),
            ProtocolBullet('Add vasopressors (Norepinephrine) if MAP < 65 mmHg after fluid resuscitation'),
          ]),
        ],
        notes: [
          'Group A Streptococcus (GAS) puerperal sepsis is highly lethal — suspect if rapid deterioration, shock despite antibiotics.',
          'If GAS suspected: add Clindamycin (to suppress toxin production) to beta-lactam therapy.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Septic shock (vasopressor requirement) — immediate ICU', isWarning: true),
        ProtocolBullet('Pelvic abscess requiring surgical drainage'),
        ProtocolBullet('Failure to improve after 48–72 h of IV antibiotics'),
        ProtocolBullet('Suspected pelvic thrombophlebitis (septic pelvic vein thrombosis — requires anticoagulation)'),
      ],
    ),

    ClinicalProtocol(
      id: 'prom',
      title: 'Premature Rupture of Membranes',
      subtitle: 'PROM / PPROM — > 18 hours before labour',
      category: ProtocolCategory.obgyn,
      searchTags: ['prom', 'pprom', 'ruptured membranes', 'chorioamnionitis', 'ampicillin', 'erythromycin', 'betamethasone', 'preterm', 'amniotic fluid leak'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — ObGyn Ch. 7',
      presentation: [
        ProtocolBullet('Sudden gush or steady leaking of clear fluid per vagina (may be confused with urinary incontinence)'),
        ProtocolBullet('Wet perineum, pooling of fluid in posterior vaginal vault on speculum examination'),
        ProtocolBullet('Reduced amniotic fluid on ultrasound (oligohydramnios — AFI < 5 cm)'),
        ProtocolBullet('⚠️ Signs of Chorioamnionitis (infection) — immediate delivery indicated:', isWarning: true, subBullets: [
          'Maternal fever ≥ 38°C',
          'Uterine tenderness',
          'Foul-smelling / purulent amniotic fluid',
          'Fetal tachycardia (FHR > 160 bpm)',
          'Maternal tachycardia',
          'Leukocytosis (WBC > 15,000)',
        ]),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Sterile speculum examination (pooling, ferning, positive nitrazine/litmus test: turns blue = alkaline amniotic fluid)',
          'Fetal heart rate assessment (Doppler/CTG)',
          'Gestational age determination (Ethiopian calendar-based LNMP or ultrasound biometry)',
          'High vaginal swab for culture (GBS, other organisms)',
          'Urinalysis (exclude UTI)',
        ],
        secondaryLevel: [
          'FBC (WBC for chorioamnionitis)',
          'CRP (elevated in chorioamnionitis)',
          'Blood cultures (if fever present)',
          'Fetal biometry ultrasound (gestational age, estimated fetal weight, AFI)',
          'CTG (continuous fetal monitoring)',
          'Amniotest (bedside pH test strip)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('PPROM (< 37 weeks): conservative management with close monitoring if no signs of chorioamnionitis or fetal distress', isHighlight: true),
        ProtocolBullet('PROM ≥ 37 weeks: induce labour within 12–24 h (risk of chorioamnionitis increases with time)'),
        ProtocolBullet('Monitor: temperature q4h, FHR q4h, uterine tenderness, amniotic fluid character'),
        ProtocolBullet('Maintain personal hygiene; avoid vaginal examinations unless in active labour (risk of ascending infection)'),
        ProtocolBullet('Corticosteroids: Betamethasone 12 mg IM q24h × 2 doses if 24–34 weeks gestation (fetal lung maturity)', isHighlight: true),
        ProtocolBullet('Tocolysis: generally AVOID in PPROM (increases risk of ascending infection); may use briefly (24–48 h) for corticosteroid administration in selected cases'),
        ProtocolBullet('Neonatology team alert if delivery anticipated preterm < 34 weeks'),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Antibiotic Prophylaxis — PPROM', bullets: [
            ProtocolBullet('Ampicillin 2 g IV q6h + Erythromycin 250 mg IV q6h × 48 h, THEN Amoxicillin 250 mg PO q8h + Erythromycin 333 mg PO q8h × 5 days', isHighlight: true),
            ProtocolBullet('Alternative (if Ampicillin unavailable): Clindamycin 300 mg PO q8h × 7 days'),
            ProtocolBullet('GBS prophylaxis at delivery (if GBS positive or unknown): Penicillin G 5 million IU IV then 2.5 million IU q4h until delivery'),
          ]),
          TreatmentRegimen(label: 'Chorioamnionitis — Deliver Immediately', bullets: [
            ProtocolBullet('⚠️ Deliver regardless of gestational age', isWarning: true),
            ProtocolBullet('Ampicillin 2 g IV q6h + Gentamicin 5 mg/kg IV OD + Metronidazole 500 mg IV q8h (broad-spectrum coverage)'),
            ProtocolBullet('Continue antibiotics for 48 h after delivery (or until afebrile × 48 h)'),
          ]),
        ],
        notes: [
          'Avoid amoxicillin-clavulanic acid in PPROM (associated with increased risk of necrotising enterocolitis in neonates).',
          'Magnesium sulfate for neuroprotection at < 32 weeks if delivery imminent.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('PPROM < 34 weeks — refer to CEmONC/specialised centre for NICU support', isWarning: true),
        ProtocolBullet('Chorioamnionitis — delivery must occur within 2–4 hours; refer if Caesarean needed and OT unavailable'),
        ProtocolBullet('Fetal malpresentation at term with PROM (needs obstetric/surgical care)'),
        ProtocolBullet('Cord prolapse — immediate emergency transfer with patient in knee-chest position and gloved hand maintaining fetal head off cord', isWarning: true),
      ],
    ),

    ClinicalProtocol(
      id: 'pelvic_inflammatory_disease',
      title: 'Pelvic Inflammatory Disease (PID)',
      subtitle: 'Acute Salpingitis, Endometritis & Tubo-Ovarian Abscess',
      category: ProtocolCategory.obgyn,
      searchTags: ['pid', 'salpingitis', 'cervicitis', 'ceftriaxone', 'doxycycline', 'metronidazole', 'tubo-ovarian abscess', 'pelvic pain', 'cervical motion tenderness', 'sti'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — ObGyn Ch. 9',
      presentation: [
        ProtocolBullet('Bilateral lower abdominal or pelvic pain (dull or aching, worse with motion/intercourse)'),
        ProtocolBullet('Abnormal vaginal or cervical discharge (purulent, foul-smelling)'),
        ProtocolBullet('Deep dyspareunia, dysuria, abnormal uterine bleeding (post-coital or intermenstrual)'),
        ProtocolBullet('Cervical motion tenderness ("Chandelier sign") and uterine/adnexal tenderness on bimanual exam', isHighlight: true),
        ProtocolBullet('Fever (> 38°C) in moderate to severe PID'),
        ProtocolBullet('⚠️ Red Flags / Complications:', isWarning: true, subBullets: [
          'Signs of generalized peritonitis (guarding, rebound tenderness, rigid abdomen)',
          'Palpable adnexal mass (Tubo-Ovarian Abscess — TOA)',
          'High fever (> 38.5°C), nausea, vomiting, hemodynamic instability (sepsis/shock)',
          'PID in pregnancy (extremely rare; suspect septic abortion or ectopic pregnancy)',
        ]),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Urine pregnancy test (mandatory — rule out ectopic pregnancy)',
          'Speculum exam: inspect cervical os, purulent discharge, friability',
          'Bimanual examination: cervical motion tenderness, adnexal masses',
          'Urine dipstick / microscopy (exclude UTI / cystitis)',
          'Syphilis RDT and HIV rapid test (syndromic STI screening)',
        ],
        secondaryLevel: [
          'FBC with differential (leukocytosis with left shift)',
          'ESR and CRP (elevated inflammatory markers support diagnosis)',
          'Pelvic ultrasound (thickened fluid-filled fallopian tubes, cogwheel sign, TOA, free fluid in pouch of Douglas)',
          'Endocervical swab for Gram stain (intracellular gram-negative diplococci = N. gonorrhoeae)',
          'Blood cultures (if high fever or sepsis suspected)',
          'Culdocentesis or diagnostic laparoscopy (in diagnostic uncertainty)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('Rest, pelvic rest (abstain from sexual intercourse until treatment completed and partner treated)'),
        ProtocolBullet('Treat all sexual partners from preceding 60 days (syndromic STI management — mandatory to prevent reinfection)', isHighlight: true),
        ProtocolBullet('Analgesia: Ibuprofen 400 mg PO TID or Paracetamol 1 g PO q6h'),
        ProtocolBullet('Remove IUD if present ONLY AFTER starting antibiotic coverage (2–3 days of antibiotics first)'),
        ProtocolBullet('Inpatient admission criteria:', isWarning: true, subBullets: [
          'Surgical emergencies (appendicitis, ectopic pregnancy) cannot be excluded',
          'Tubo-ovarian abscess suspected or confirmed',
          'Pregnancy',
          'Severe illness, high fever, nausea/vomiting preventing oral intake',
          'Lack of clinical response to oral antibiotics after 72 hours',
          'Inability to follow or tolerate outpatient oral regimen',
        ]),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Outpatient Regimen — Mild to Moderate PID', bullets: [
            ProtocolBullet('Ceftriaxone 500 mg IM single dose (covers N. gonorrhoeae)', isHighlight: true),
            ProtocolBullet('PLUS Doxycycline 100 mg PO BD × 14 days (covers C. trachomatis)', isHighlight: true),
            ProtocolBullet('PLUS Metronidazole 500 mg PO BD × 14 days (covers anaerobes and B. fragilis)', isHighlight: true),
            ProtocolBullet('Review at 72 hours — if no improvement, admit for parenteral therapy', isWarning: true),
          ]),
          TreatmentRegimen(label: 'Inpatient Regimen — Severe PID / TOA', bullets: [
            ProtocolBullet('Ceftriaxone 1–2 g IV OD (or q12h) + Doxycycline 100 mg PO/IV q12h + Metronidazole 500 mg IV q8h', isHighlight: true),
            ProtocolBullet('Alternative: Ampicillin 2 g IV q6h + Gentamicin 5 mg/kg IV OD + Metronidazole 500 mg IV q8h'),
            ProtocolBullet('Continue IV antibiotics until 24–48 hours after clinical improvement (afebrile, reduced tenderness), then switch to oral Doxycycline + Metronidazole to complete 14 days'),
          ]),
        ],
        notes: [
          'Doxycycline is contraindicated in pregnancy and nursing mothers — substitute with Erythromycin 500 mg PO QID or Azithromycin 1 g PO single dose weekly × 2 weeks.',
          'Long-term sequelae: chronic pelvic pain (30%), ectopic pregnancy risk (increased 6–10 fold), tubal factor infertility (20% after 1st episode, 50% after 3rd episode).',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Suspected tubo-ovarian abscess not resolving with IV antibiotics (requires ultrasound-guided or surgical drainage)', isWarning: true),
        ProtocolBullet('Generalized peritonitis or acute abdomen requiring exploratory laparotomy'),
        ProtocolBullet('Diagnostic dilemma with ectopic pregnancy or complicated appendicitis'),
        ProtocolBullet('Failure of 72 hours of inpatient parenteral antibiotics'),
      ],
    ),

    // ─────────────────────────────────────────────────────────────────────────
    // PEDIATRICS (5 conditions)
    // ─────────────────────────────────────────────────────────────────────────

    ClinicalProtocol(
      id: 'neonatal_sepsis',
      title: 'Neonatal Sepsis',
      subtitle: 'Early-Onset (0–72 h) & Late-Onset (> 72 h)',
      category: ProtocolCategory.pediatrics,
      searchTags: ['neonatal sepsis', 'ampicillin', 'gentamicin', 'newborn infection', 'neonate', 'early onset', 'late onset', 'group b strep', 'gbs', 'hypothermia neonate'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Pediatrics Ch. 1',
      presentation: [
        ProtocolBullet('⚠️ Neonatal sepsis is SILENT — diagnosis is clinical; maintain high index of suspicion', isWarning: true),
        ProtocolBullet('Non-specific danger signs (any one warrants evaluation):', subBullets: [
          'Hypothermia (temp < 36.5°C) OR fever (> 38°C) — hypothermia is more common in Ethiopian neonates',
          'Feeding poorly / not suckling at all',
          'Lethargy / reduced activity / hypotonia',
          'Grunting, tachypnoea (RR > 60), subcostal retractions, nasal flaring, apnoea',
          'Jaundice in first 24 h (pathological) or rapidly rising bilirubin',
          'Abdominal distension, vomiting (necrotising enterocolitis)',
          'Bulging fontanelle (meningitis)',
          'Skin: petechiae, pustules, omphalitis (umbilical redness/discharge > 2 cm)',
        ]),
        ProtocolBullet('Risk factors for early-onset (< 72 h):', subBullets: [
          'PROM > 18 h',
          'Maternal fever in labour',
          'GBS colonisation',
          'Preterm delivery (< 37 weeks)',
          'Foul-smelling amniotic fluid (chorioamnionitis)',
        ]),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Temperature, HR, RR, blood glucose (RBS) — essential bedside assessment',
          'Clinical assessment of perfusion (capillary refill time, colour)',
          'Umbilical inspection (omphalitis)',
        ],
        secondaryLevel: [
          'FBC with differential (WBC < 5,000 or > 25,000; neutrophil:lymphocyte ratio, toxic granulation)',
          'Blood culture × 1 (minimum 1 mL blood in paediatric culture bottle) — BEFORE antibiotics',
          'CRP (if > 10 mg/L at 12–24 h of illness: sensitivity 80%; serial measurements)',
          'Blood glucose (hypoglycaemia in sepsis)',
          'Serum bilirubin (if jaundiced)',
          'LP (CSF) — if meningitis suspected (bulging fontanelle, seizures, abnormal neurological signs)',
          'Urine culture (catheter specimen in late-onset sepsis)',
          'Chest X-ray (if respiratory signs — pneumonia, RDS, TTN)',
          'Serum electrolytes, creatinine',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('Warmth: skin-to-skin (Kangaroo Mother Care) or radiant warmer — maintain temp 36.5–37.5°C axillary', isHighlight: true),
        ProtocolBullet('Airway: position, suction if secretions; jaw thrust if floppy'),
        ProtocolBullet('Oxygen: nasal prongs (0.5–1 L/min) or mask; target SpO₂ 90–95% (95–100% in term neonate)'),
        ProtocolBullet('IV access (peripheral or umbilical venous catheter if peripheral fails) — start D10% 60–80 mL/kg/day'),
        ProtocolBullet('Hypoglycaemia (RBS < 2.5 mmol/L): D10% 2 mL/kg IV bolus stat, then continuous D10% infusion', isHighlight: true),
        ProtocolBullet('Feeds: express breast milk via NG tube if not suckling; suspend feeds if abdominal distension/NEC suspected'),
        ProtocolBullet('Seizure: Phenobarbital 20 mg/kg IV loading dose (slow push over 10 min)'),
        ProtocolBullet('Monitor: vital signs q1h (q15min if unstable), blood glucose q2–4h, bilirubin daily if jaundiced'),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Early-Onset Sepsis (< 72 h) — 1st-line', bullets: [
            ProtocolBullet('Ampicillin 50 mg/kg/dose IV q12h (< 7 days) or q8h (> 7 days) + Gentamicin 5 mg/kg IV OD × 7–10 days', isHighlight: true),
            ProtocolBullet('For meningitis: Ampicillin 100 mg/kg/dose IV q8h + Gentamicin (monitor levels)'),
          ]),
          TreatmentRegimen(label: 'Late-Onset Sepsis (> 72 h) — 1st-line', bullets: [
            ProtocolBullet('Cloxacillin 50 mg/kg/dose IV q6h + Gentamicin 5 mg/kg IV OD (covers Staph aureus — common in late-onset)', isHighlight: true),
            ProtocolBullet('Alternative: Ceftriaxone 50 mg/kg IV OD (avoid in jaundiced neonate — displaces bilirubin from albumin)', isWarning: true),
          ]),
          TreatmentRegimen(label: 'Suspected Meningitis', bullets: [
            ProtocolBullet('Ampicillin + Gentamicin (as above) OR Cefotaxime 50 mg/kg IV q8h (safe in jaundice; preferred if CSF pleocytosis confirmed)'),
            ProtocolBullet('Duration: 14–21 days for confirmed bacterial meningitis'),
          ]),
        ],
        notes: [
          'Gentamicin: measure levels if > 5 days — trough < 2 mcg/mL; peak 5–10 mcg/mL.',
          'Duration: 7 days for bacteraemia without focus; 10–14 days for pneumonia; 14–21 days for meningitis.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Any neonate with signs of sepsis at health centre → give 1st dose of antibiotics (IM/IV) then refer to hospital immediately', isWarning: true, isHighlight: true),
        ProtocolBullet('Respiratory failure (apnoea, grunting, SpO₂ < 88% despite O₂)'),
        ProtocolBullet('Seizures not controlled with Phenobarbital'),
        ProtocolBullet('Suspected meningitis (requires LP and longer-duration antibiotics)'),
        ProtocolBullet('Birth weight < 1.5 kg (very preterm) — NICU level care'),
      ],
    ),

    ClinicalProtocol(
      id: 'sam_inpatient',
      title: 'Severe Acute Malnutrition (SAM)',
      subtitle: 'Inpatient Stabilisation & OTP Management',
      category: ProtocolCategory.pediatrics,
      searchTags: ['sam', 'severe acute malnutrition', 'kwashiorkor', 'marasmus', 'f75', 'f100', 'rutf', 'resomal', 'muac', 'edema', 'otp', 'plumpy nut'],
      stgReference: 'Ethiopian FMOH SAM Guidelines / WHO 2013',
      presentation: [
        ProtocolBullet('MUAC < 11.5 cm (children 6–59 months) = severe wasting'),
        ProtocolBullet('Weight-for-Height Z-score (WHZ) < -3 (if measurable)'),
        ProtocolBullet('Oedema: bilateral pitting oedema (even if MUAC/WHZ borderline) → SAM/Kwashiorkor', isHighlight: true),
        ProtocolBullet('Marasmus: severe wasting, "old man face", prominent bones, no subcutaneous fat, wrinkled skin'),
        ProtocolBullet('Kwashiorkor: oedema (feet → face → body), sparse depigmented hair, dermatosis, hepatomegaly'),
        ProtocolBullet('⚠️ Danger signs requiring inpatient care (fail the appetite test / medical complications):', isWarning: true, subBullets: [
          'Anorexia (fails appetite test — unable to eat ≥ 92 g RUTF or equivalent)',
          'Medical complications: severe oedema (+++), infection, dehydration, severe anaemia (Hgb < 4 g/dL), hypoglycaemia, hypothermia',
          'Recent convulsions or LOC',
          'Age < 6 months',
        ]),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'MUAC measurement (tape), weight, height, oedema grading (+, ++, +++)',
          'Appetite test (offer RUTF/Plumpy\'nut, observe willingness to eat)',
          'Temperature, HR, RR, capillary refill time',
          'RBS (exclude hypoglycaemia — treat immediately if < 3 mmol/L = 54 mg/dL)',
        ],
        secondaryLevel: [
          'FBC (anaemia — Hgb < 4 g/dL requires emergency transfusion)',
          'Malaria RDT (common co-infection)',
          'Blood culture (sepsis)',
          'HIV rapid test',
          'TB screening (sputum AFB / GeneXpert)',
          'Stool microscopy (parasitic infections)',
          'Urine dipstick',
          'Electrolytes (hypokalaemia, hyponatraemia — critical in oedematous SAM)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('⚠️ NEVER use standard WHO ORS in SAM dehydration — causes fatal sodium overload. Use ReSoMal only.', isWarning: true, isHighlight: true),
        ProtocolBullet('10 Steps of SAM Management (FMOH):', subBullets: [
          '1. Treat / prevent hypoglycaemia (RBS < 3 mmol/L: give 50 mL D10% or glucose water PO/NG, then start F-75)',
          '2. Treat / prevent hypothermia (skin-to-skin, blanket, warm room, check temp q30min)',
          '3. Treat / prevent dehydration (ReSoMal, NOT standard ORS)',
          '4. Correct electrolyte imbalance (Potassium + Magnesium in F-75/ReSoMal)',
          '5. Treat / prevent infection (Ampicillin + Gentamicin ± Metronidazole)',
          '6. Correct micronutrient deficiencies',
          '7. Start cautious feeding (F-75)',
          '8. Achieve catch-up growth (F-100 / RUTF)',
          '9. Provide sensory stimulation & emotional support',
          '10. Prepare for follow-up (OTP)',
        ]),
        ProtocolBullet('ReSoMal rehydration: 5 mL/kg q30min for 2 h (orally/NG), then 5–10 mL/kg/h alternating with F-75 for next 4–10 h'),
        ProtocolBullet('Vitamin A: single high-dose (100,000–200,000 IU) on admission (unless oedematous SAM → give after oedema resolves)'),
        ProtocolBullet('Folic acid: 5 mg on Day 1, then 1 mg/day'),
        ProtocolBullet('Zinc, Magnesium supplements as part of combined micronutrient supplement'),
        ProtocolBullet('Therapeutic feeding schedule: F-75 formula 130 mL/kg/day ÷ 8 feeds (every 3 h) or 12 feeds (every 2 h for severely ill)'),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Inpatient — Antibiotics (Stabilisation Phase)', bullets: [
            ProtocolBullet('ALL inpatient SAM children receive empiric antibiotics:', isHighlight: true),
            ProtocolBullet('Ampicillin 50 mg/kg IM/IV q6h + Gentamicin 7.5 mg/kg IM/IV OD × 7 days'),
            ProtocolBullet('If no improvement at 48 h or sepsis signs: add Metronidazole 7.5 mg/kg PO/NG q8h'),
            ProtocolBullet('Oral Amoxicillin 40–45 mg/kg/day ÷ BD × 5 days (after IV course, or for OTP)'),
          ]),
          TreatmentRegimen(label: 'Outpatient Therapeutic Programme (OTP)', bullets: [
            ProtocolBullet('RUTF (Ready-to-Use Therapeutic Food / Plumpy\'nut) — daily sachet requirement:', subBullets: [
              '< 5 kg: 1 sachet/day',
              '5–6.9 kg: 1.5 sachets/day',
              '7–9.9 kg: 2 sachets/day',
              '10–14.9 kg: 3 sachets/day',
              '≥ 15 kg: 4 sachets/day',
            ], isHighlight: true),
            ProtocolBullet('Weekly/bi-weekly follow-up: weight monitoring, MUAC, oedema, appetite test'),
            ProtocolBullet('Discharge criteria from OTP: MUAC ≥ 12.5 cm × 2 consecutive visits OR WHZ ≥ -2 × 2 consecutive visits, no oedema, good appetite, no medical complications'),
          ]),
        ],
        notes: [
          'Anaemia: transfuse PRBC 10 mL/kg slowly over 3–4 h ONLY if Hgb < 4 g/dL or Hgb 4–6 g/dL with respiratory distress. Do NOT transfuse with oedema/heart failure risk.',
          'Transition from F-75 to F-100 when: oedema reducing, returning appetite, clinically stable (usually Stabilisation Days 5–7).',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Failed appetite test at OTP → admit to inpatient', isWarning: true),
        ProtocolBullet('Severe oedema (+++) / oedema worsening despite treatment → specialised hospital'),
        ProtocolBullet('Severe anaemia (Hgb < 4 g/dL) requiring transfusion'),
        ProtocolBullet('Refractory hypoglycaemia or hypothermia'),
        ProtocolBullet('Age < 6 months — requires inpatient care with breastfeeding support'),
      ],
    ),

    ClinicalProtocol(
      id: 'pediatric_asthma',
      title: 'Pediatric Asthma',
      subtitle: 'Acute Exacerbation — Classification & Management',
      category: ProtocolCategory.pediatrics,
      searchTags: ['asthma', 'wheeze', 'salbutamol', 'nebuliser', 'prednisolone', 'ipratropium', 'hydrocortisone', 'inhaler', 'child wheeze', 'respiratory distress child'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Pediatrics Ch. 8',
      presentation: [
        ProtocolBullet('Episodic wheezing, cough (worse at night/early morning), shortness of breath, chest tightness'),
        ProtocolBullet('Bilateral polyphonic wheeze on auscultation; prolonged expiratory phase'),
        ProtocolBullet('Severity classification:', subBullets: [
          '🟢 Mild: talking in full sentences, SpO₂ ≥ 95%, HR < 100, using accessory muscles slightly',
          '🟡 Moderate: speaking in phrases, SpO₂ 91–94%, HR 100–120, visible subcostal/intercostal retractions',
          '🔴 Severe: speaking in words only, SpO₂ < 91%, HR > 120, severe retractions, paradoxical breathing',
          '🔴🔴 Life-threatening: silent chest, cyanosis, exhaustion, bradycardia, confusion, SpO₂ < 88%',
        ]),
        ProtocolBullet('⚠️ Life-threatening features → immediate resuscitation + IV Salbutamol/Magnesium', isWarning: true),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Pulse oximetry (continuous monitoring) — SpO₂ is key severity marker',
          'Peak Expiratory Flow Rate (PEFR) if child > 5 years (< 50% predicted = severe)',
          'Temperature (exclude infectious trigger)',
          'Clinical examination (wheeze, air entry, retractions, accessory muscle use)',
        ],
        secondaryLevel: [
          'Chest X-ray (moderate-severe: exclude pneumothorax, consolidation, foreign body)',
          'ABG (SpO₂ < 92% despite O₂, or worsening)',
          'Serum electrolytes (Salbutamol causes hypokalaemia)',
          'FBC (leukocytosis if infective exacerbation)',
          'Blood culture (if pneumonia suspected)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('Upright position (sitting up / tripod position) — do not lay child flat', isHighlight: true),
        ProtocolBullet('Oxygen: target SpO₂ ≥ 94%; via nasal prongs (0.5–2 L/min) or mask'),
        ProtocolBullet('Avoid sedatives, antihistamines, and mucolytics in acute asthma', isWarning: true),
        ProtocolBullet('Remove triggers: allergens, smoke, cold air'),
        ProtocolBullet('Monitor: SpO₂, HR, RR, PEFR q15–30min during acute attack'),
        ProtocolBullet('IV access in moderate-severe asthma (for IV bronchodilators and hydration)'),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Mild — Outpatient / Emergency', bullets: [
            ProtocolBullet('Salbutamol (Ventolin) MDI 2.5 mg nebulised (or 4–6 puffs via spacer) q20min × 3 doses in first hour', isHighlight: true),
            ProtocolBullet('If good response: discharge with Salbutamol MDI + spacer (2–4 puffs q4–6h) + Prednisolone 1–2 mg/kg/day PO × 3–5 days'),
          ]),
          TreatmentRegimen(label: 'Moderate — Inpatient', bullets: [
            ProtocolBullet('Salbutamol 2.5 mg nebulised q20min × 3, then q1–4h based on response', isHighlight: true),
            ProtocolBullet('Ipratropium bromide (Atrovent) 0.25 mg nebulised combined with Salbutamol for first 3 doses', isHighlight: true),
            ProtocolBullet('Prednisolone 1–2 mg/kg/day PO (max 40 mg) × 5 days (or Hydrocortisone 5 mg/kg IV q6h if unable to take oral)'),
            ProtocolBullet('Oxygen to maintain SpO₂ ≥ 94%'),
          ]),
          TreatmentRegimen(label: 'Severe / Life-Threatening — ICU/HDU', bullets: [
            ProtocolBullet('Continuous Salbutamol nebulisation or IV Salbutamol 5–15 mcg/kg/min infusion', isWarning: true),
            ProtocolBullet('Hydrocortisone 5 mg/kg IV q6h'),
            ProtocolBullet('IV Magnesium Sulphate 25–40 mg/kg (max 2 g) in 20 mL NS over 20 min — single dose bronchodilator', isHighlight: true),
            ProtocolBullet('Intubation and ventilation as last resort (high risk — use minimal PEEP; consult senior)'),
          ]),
        ],
        notes: [
          'Antibiotics are NOT routinely indicated in asthma exacerbation unless clear evidence of bacterial pneumonia.',
          'Discharge criteria: SpO₂ ≥ 95% on air, PEFR > 75% predicted, able to use inhaler, Salbutamol need < q4h.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Life-threatening attack (silent chest, cyanosis, exhaustion) → immediate ICU', isWarning: true),
        ProtocolBullet('No response to 3 doses of Salbutamol at health centre → refer to hospital with IV bronchodilators'),
        ProtocolBullet('SpO₂ < 92% despite maximum nebulised therapy'),
        ProtocolBullet('First severe attack in child < 2 years (may be bronchiolitis/foreign body)'),
      ],
    ),

    ClinicalProtocol(
      id: 'febrile_seizures',
      title: 'Febrile Seizures',
      subtitle: 'Simple vs Complex — Diagnosis & Management',
      category: ProtocolCategory.pediatrics,
      searchTags: ['febrile seizure', 'convulsion fever', 'diazepam', 'phenobarbital', 'meningitis exclude', 'fever seizure child'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Pediatrics Ch. 13',
      presentation: [
        ProtocolBullet('Febrile seizure: seizure in child aged 6 months–5 years associated with fever (≥ 38°C), with no CNS infection or metabolic cause'),
        ProtocolBullet('Simple (80%): generalised tonic-clonic, < 15 min, single episode in 24 h, full recovery'),
        ProtocolBullet('Complex (20%): focal onset, duration > 15 min (status epilepticus), > 1 episode in 24 h, or post-ictal focal deficit (Todd\'s paralysis)', isWarning: true),
        ProtocolBullet('⚠️ ALWAYS exclude bacterial meningitis (neck stiffness, bulging fontanelle, petechiae, prolonged altered consciousness)', isWarning: true),
        ProtocolBullet('Most common trigger: rapid rise in temperature from URTI, otitis media, UTI, malaria, pneumonia'),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Temperature, HR, RR, SpO₂, blood glucose (RBS)',
          'Malaria RDT (mandatory in Ethiopia)',
          'Urine dipstick (UTI)',
          'Clinical neurological examination (meningism, fontanelle, consciousness level)',
        ],
        secondaryLevel: [
          'LP (CSF): indicated if: age < 12 months (signs of meningitis subtle), complex seizure, prolonged/recurrent seizures, not fully alert after 1 h post-ictally',
          'FBC, CRP',
          'Blood culture (if fever source unclear)',
          'Serum electrolytes, calcium, magnesium, glucose (exclude metabolic causes)',
          'EEG (not in acute management; for recurrent complex seizures)',
          'Head CT/MRI (focal seizure, abnormal neuro exam, persistent altered consciousness)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('During seizure: lateral position, protect from injury, do NOT restrain, do NOT insert objects in mouth', isHighlight: true),
        ProtocolBullet('Airway: suction secretions; jaw thrust if obstructed; oxygen via mask'),
        ProtocolBullet('Time the seizure — if > 5 min, treat as convulsive status epilepticus'),
        ProtocolBullet('Antipyretics: Paracetamol 15 mg/kg PO/rectal (NOT Aspirin); tepid sponging for fever control'),
        ProtocolBullet('Treat underlying cause (malaria, UTI, otitis media, pneumonia)'),
        ProtocolBullet('Reassure parents: febrile seizures are generally benign; risk of recurrence 30–50%; very low risk of epilepsy development'),
        ProtocolBullet('Discharge education: recognise and manage seizure at home; when to return', isHighlight: true),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Acute Seizure — Stop the Seizure', bullets: [
            ProtocolBullet('Rectal/IV Diazepam: 0.5 mg/kg rectal (max 10 mg) OR 0.3 mg/kg IV over 2 min (max 10 mg)', isHighlight: true),
            ProtocolBullet('If no IV access: Midazolam 0.2 mg/kg intranasal/buccal (highly effective)'),
            ProtocolBullet('If seizure persists at 5 min: repeat Diazepam dose once'),
            ProtocolBullet('If seizure continues at 10 min: Phenobarbital 15–20 mg/kg IV over 15 min (status epilepticus protocol)'),
          ]),
          TreatmentRegimen(label: 'Prophylaxis — Simple Febrile Seizure', bullets: [
            ProtocolBullet('Routine long-term prophylaxis is NOT recommended for simple febrile seizures', isWarning: true),
            ProtocolBullet('Intermittent Diazepam (0.3 mg/kg PO q8h at onset of fever) may be considered for frequent recurrences (discuss with parents — balances sedation risk vs seizure anxiety)'),
          ]),
        ],
        notes: [
          'Identify and aggressively treat the fever source — this is the primary intervention.',
          'Referral EEG/neurology: complex febrile seizures or recurrent > 3 episodes in same illness.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Complex febrile seizure (focal, prolonged > 15 min, or repeated in 24 h) → hospital admission', isWarning: true),
        ProtocolBullet('Status epilepticus (> 30 min seizure activity) → emergency referral for IV therapy + ICU',),
        ProtocolBullet('Meningitis cannot be excluded clinically → LP + IV antibiotics + refer'),
        ProtocolBullet('Post-ictal focal deficit (Todd\'s paralysis) → neuroimaging needed'),
        ProtocolBullet('Age < 6 months or > 5 years with "febrile seizure" — this is NOT the typical age; investigate thoroughly'),
      ],
    ),

    // ─────────────────────────────────────────────────────────────────────────
    // INTERNAL MEDICINE (5 conditions)
    // ─────────────────────────────────────────────────────────────────────────

    ClinicalProtocol(
      id: 'dka',
      title: 'Diabetic Ketoacidosis (DKA)',
      subtitle: 'Adult & Pediatric Management Protocol',
      category: ProtocolCategory.medicine,
      searchTags: ['dka', 'diabetic ketoacidosis', 'insulin', 'hyperglycaemia', 'ketones', 'potassium', 'bicarbonate', 'kussmaul', 'fruity breath', 'diabetes emergency'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Internal Medicine Ch. 6',
      presentation: [
        ProtocolBullet('Hyperglycaemia (BGL > 11 mmol/L [200 mg/dL]), ketonaemia/ketonuria, metabolic acidosis (pH < 7.3, bicarbonate < 18 mEq/L)'),
        ProtocolBullet('Kussmaul breathing (deep, sighing respiration — compensatory respiratory alkalosis)'),
        ProtocolBullet('Fruity/acetone breath odour (ketones)'),
        ProtocolBullet('Polyuria, polydipsia, polyphagia (preceding days/weeks)'),
        ProtocolBullet('Nausea, vomiting, abdominal pain (mimics acute abdomen — resolves with DKA treatment)'),
        ProtocolBullet('Dehydration: dry mucous membranes, reduced skin turgor, sunken eyes, tachycardia, hypotension'),
        ProtocolBullet('Altered consciousness in severe DKA (effective osmolality > 320 mOsm/kg)', isWarning: true),
        ProtocolBullet('Precipitants in Ethiopia:', subBullets: [
          'Infection (most common — TB, pneumonia, UTI, malaria)',
          'Omission/unavailability of insulin',
          'New-onset Type 1 DM',
          'Acute pancreatitis, MI (rare)',
        ]),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Blood glucose (point-of-care glucometer)',
          'Urine dipstick (ketonuria ++ or +++, glycosuria, proteinuria for infection)',
          'Temperature, HR, RR, BP, GCS',
          'Malaria RDT (exclude malaria precipitant in endemic Ethiopia)',
          'Urine dipstick / midstream culture (UTI precipitant)',
        ],
        secondaryLevel: [
          'Blood ketones (β-hydroxybutyrate > 3 mmol/L confirms DKA)',
          'Venous/arterial blood gas (pH, bicarbonate, pCO₂, lactate)',
          'Serum electrolytes (Na, K — potassium monitoring is CRITICAL)',
          'Serum creatinine, BUN (AKI in dehydration)',
          'FBC (leukocytosis in DKA even without infection)',
          'Blood cultures (if fever/infection suspected)',
          'CXR (pneumonia precipitant)',
          'ECG (hypokalaemia → flat T waves, U waves; hyperkalaemia → peaked T waves; MI)',
          'Serum/urine ketones',
          'HbA1c (establish chronicity)',
          'LFTs (fatty liver in diabetics)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('⚠️ Potassium monitoring and replacement is the most critical element of DKA management', isWarning: true, isHighlight: true),
        ProtocolBullet('Two IV lines: 1 for fluids + insulin, 1 for potassium replacement'),
        ProtocolBullet('Urinary catheter if unconscious or anuric — monitor hourly output'),
        ProtocolBullet('Nasogastric tube if vomiting or unconscious (aspiration risk)'),
        ProtocolBullet('Hourly monitoring: BGL, vital signs, urine output; electrolytes q2–4h'),
        ProtocolBullet('ECG monitoring (hypokalaemia is lethal)'),
        ProtocolBullet('Identify and treat precipitating cause aggressively'),
        ProtocolBullet('⚠️ Do NOT give Sodium Bicarbonate routinely (increases risk of cerebral oedema, hypokalaemia, paradoxical CSF acidosis) — only if pH < 6.9', isWarning: true),
        ProtocolBullet('Anticoagulation: Enoxaparin 40 mg SC OD (high thrombosis risk in DKA)'),
        ProtocolBullet('Resolution criteria: BGL < 11 mmol/L, pH > 7.3, bicarbonate > 18, patient tolerating oral, ketones clearing'),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Fluid Resuscitation', bullets: [
            ProtocolBullet('0.9% Normal Saline: 10–20 mL/kg IV over 1–2 h (Mild/Moderate DKA), then 250–500 mL/h for 4–6 h', isHighlight: true),
            ProtocolBullet('Switch to 0.45% NaCl when corrected Na normalises; change to 5% Dextrose in 0.45% NaCl when BGL < 14 mmol/L (250 mg/dL)'),
            ProtocolBullet('Total fluid deficit typically 5–10% body weight; replace over 24–48 h'),
            ProtocolBullet('Children: 10 mL/kg bolus NS for shock, then SLOW replacement over 48 h (rapid correction → cerebral oedema)', isWarning: true),
          ]),
          TreatmentRegimen(label: 'Insulin Therapy', bullets: [
            ProtocolBullet('Start insulin ONLY after confirming K+ > 3.3 mEq/L (otherwise replace K first, then start insulin)', isWarning: true, isHighlight: true),
            ProtocolBullet('IV Infusion (preferred): Regular insulin 0.1 U/kg/h continuous IV infusion; reduce to 0.05 U/kg/h when BGL < 14 mmol/L'),
            ProtocolBullet('IM/SC protocol (if no infusion pump — resource-limited Ethiopian hospital):', subBullets: [
              'Loading: Regular Insulin 0.1 U/kg IM/SC stat',
              'Maintenance: 0.1 U/kg IM/SC hourly',
              'When BGL < 14 mmol/L: reduce to 0.05 U/kg q1h IM/SC + start Dextrose drip',
            ]),
          ]),
          TreatmentRegimen(label: 'Potassium Replacement — Critical', bullets: [
            ProtocolBullet('K+ < 3.3 mEq/L: Hold insulin; give KCl 20–40 mEq/h IV until K+ ≥ 3.3, then start insulin', isWarning: true, isHighlight: true),
            ProtocolBullet('K+ 3.3–5.2 mEq/L: Add KCl 20–30 mEq/L to each litre of IV fluid (maintain K+ 4–5 mEq/L)'),
            ProtocolBullet('K+ > 5.2 mEq/L: Hold potassium; monitor q2h'),
          ]),
        ],
        notes: [
          'Transition to subcutaneous insulin: when patient can eat, give first SC dose, wait 2 h then stop IV insulin.',
          'Cerebral oedema (rare, mostly children): headache, altered consciousness despite improving biochemistry → stop fluids/insulin, give Mannitol 0.5–1 g/kg IV or 3% NaCl 2.5–5 mL/kg → transfer to ICU.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('GCS < 12 or signs of cerebral oedema → ICU', isWarning: true),
        ProtocolBullet('pH < 7.0 (severe acidosis) — requires ICU monitoring'),
        ProtocolBullet('Refractory hypokalaemia or cardiac arrhythmia'),
        ProtocolBullet('Children with DKA — cerebral oedema risk; consider referral to NICU/PICU'),
      ],
    ),

    ClinicalProtocol(
      id: 'hypertensive_emergency',
      title: 'Hypertensive Emergencies',
      subtitle: 'Urgency vs Emergency — End-Organ Damage',
      category: ProtocolCategory.medicine,
      searchTags: ['hypertensive emergency', 'hypertensive urgency', 'bp crisis', 'nifedipine', 'hydralazine', 'labetalol', 'amlodipine', 'stroke hypertension', 'encephalopathy hypertension'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Internal Medicine Ch. 4',
      presentation: [
        ProtocolBullet('Hypertensive Urgency: SBP ≥ 180 OR DBP ≥ 120 mmHg WITHOUT acute end-organ damage — headache, epistaxis, anxiety'),
        ProtocolBullet('Hypertensive Emergency: same BP threshold WITH end-organ damage:', isWarning: true, subBullets: [
          'Hypertensive Encephalopathy: severe headache, confusion, seizure, papilloedema',
          'Acute Coronary Syndrome (STEMI/NSTEMI): chest pain, ECG changes',
          'Acute Heart Failure / Pulmonary Oedema: dyspnoea, orthopnoea, crackles',
          'Haemorrhagic or Ischaemic Stroke: focal neurological deficit',
          'Acute Aortic Dissection: tearing chest/back pain, BP differential between arms',
          'Acute Kidney Injury (rapidly rising creatinine)',
          'Eclampsia (in pregnancy)',
        ]),
        ProtocolBullet('Assess for secondary hypertension causes: renal artery stenosis, phaeochromocytoma, hyperaldosteronism, medication non-compliance'),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'BP bilateral arms (aortic dissection: ≥ 20 mmHg difference)',
          'HR, RR, SpO₂, temperature, GCS',
          'Urine dipstick (haematuria/proteinuria → hypertensive nephropathy)',
          'RBS (stroke/encephalopathy mimics)',
          'ECG (LVH, ST changes for ACS, AF)',
        ],
        secondaryLevel: [
          'FBC, serum creatinine, BUN (AKI)',
          'Serum electrolytes (hypokalaemia → hyperaldosteronism)',
          'LFTs',
          'Urinalysis + microscopy (RBC casts in hypertensive nephropathy)',
          'Serum troponin, CK-MB (ACS)',
          'Chest X-ray (pulmonary oedema, aortic knuckle widening in dissection)',
          'Fundoscopy (papilloedema, flame haemorrhages, AV nipping)',
          'CT head (haemorrhagic stroke vs ischaemic; exclude before thrombolysis)',
          'Echocardiogram (if LVF/ACS)',
          'CT aortogram (dissection)',
          '24-h urine VMA/metanephrines (phaeochromocytoma)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('⚠️ Hypertensive Emergency: controlled gradual BP reduction — do NOT drop BP rapidly (risk of organ ischaemia from autoregulation loss)', isWarning: true, isHighlight: true),
        ProtocolBullet('Target: reduce MAP by no more than 20–25% in first hour; then to 160/100 over next 2–6 h'),
        ProtocolBullet('Exception — Aortic Dissection: target SBP ≤ 120 mmHg within 20 min (requires IV Labetalol or Esmolol + IV Nitroprusside in ICU)', isWarning: true),
        ProtocolBullet('Exception — Ischaemic Stroke: do NOT lower BP unless SBP > 220 or thrombolysis planned (SBP must be < 185)', isWarning: true),
        ProtocolBullet('Bed rest, quiet environment, anxiolysis (avoid sedatives in encephalopathy)'),
        ProtocolBullet('IV access, continuous BP monitoring (q5–15 min)'),
        ProtocolBullet('Urine output monitoring (AKI assessment)'),
        ProtocolBullet('O₂ supplementation if SpO₂ < 94%'),
        ProtocolBullet('Hypertensive Urgency: oral agents only (NOT IV); allow gradual reduction over 24–48 h'),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Hypertensive Urgency — Oral', bullets: [
            ProtocolBullet('Amlodipine 5–10 mg PO OD + Captopril 25 mg PO BID OR Enalapril 5–20 mg PO OD', isHighlight: true),
            ProtocolBullet('Optimise existing antihypertensives if non-compliant'),
            ProtocolBullet('Follow-up in 24–72 h for BP recheck'),
          ]),
          TreatmentRegimen(label: 'Hypertensive Emergency — IV (General)', bullets: [
            ProtocolBullet('Labetalol 20 mg IV slow bolus over 2 min; repeat 40–80 mg q10min to max 300 mg, then infusion 0.5–2 mg/min', isHighlight: true),
            ProtocolBullet('Hydralazine 5–10 mg IV q20–30min (widely available in Ethiopia)', isHighlight: true),
            ProtocolBullet('Nifedipine SL (10 mg) — use with CAUTION (uncontrolled BP drop); prefer oral modified-release form'),
          ]),
          TreatmentRegimen(label: 'Hypertensive Emergency with Pulmonary Oedema', bullets: [
            ProtocolBullet('Furosemide 40–80 mg IV + IV GTN (Glyceryl Trinitrate) 10–200 mcg/min infusion (if available)'),
            ProtocolBullet('Morphine 2–4 mg IV (anxiolysis, preload reduction) — use cautiously; monitor RR'),
          ]),
        ],
        notes: [
          'Resume oral antihypertensives (combination therapy) once BP stabilised — typically 2–3 drugs needed.',
          'Lifestyle counselling: low-sodium diet (< 5 g NaCl/day), weight reduction, aerobic exercise, tobacco/alcohol cessation.',
          'Ethiopian context: Enap (Enalapril), Aten (Atenolol), Adalat (Nifedipine) are commonly available brands.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Hypertensive encephalopathy, stroke, ACS, acute aortic dissection → ICU/specialised centre', isWarning: true),
        ProtocolBullet('Refractory hypertension not responding to IV therapy at district hospital'),
        ProtocolBullet('AKI with rapidly rising creatinine (possible renal artery stenosis)'),
        ProtocolBullet('Suspected phaeochromocytoma (paroxysmal hypertension, sweating, palpitations, headache triad)'),
      ],
    ),

    ClinicalProtocol(
      id: 'heart_failure',
      title: 'Acute Decompensated Heart Failure',
      subtitle: 'ADHF — Cardiogenic Pulmonary Oedema',
      category: ProtocolCategory.medicine,
      searchTags: ['heart failure', 'cardiac failure', 'pulmonary oedema', 'furosemide', 'enalapril', 'spironolactone', 'digoxin', 'dyspnoea orthopnoea pnd', 'ejection fraction'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Internal Medicine Ch. 4',
      presentation: [
        ProtocolBullet('Dyspnoea (rest or exertion), orthopnoea (sleeping with multiple pillows), paroxysmal nocturnal dyspnoea (PND)'),
        ProtocolBullet('Bilateral basal crackles (pulmonary oedema), wheeze ("cardiac asthma")'),
        ProtocolBullet('Elevated JVP, pedal/sacral oedema, hepatomegaly, ascites (right heart failure)'),
        ProtocolBullet('S3 gallop, displaced apex beat (cardiomegaly), murmurs (valvular disease — rheumatic heart disease is the leading cause in Ethiopia)', isHighlight: true),
        ProtocolBullet('⚠️ Features of cardiogenic shock: SBP < 90 mmHg, cold clammy peripheries, oliguria, confusion', isWarning: true),
        ProtocolBullet('Ethiopian context — commonest causes:', subBullets: [
          'Rheumatic Heart Disease (RHD) — mitral stenosis, mitral regurgitation, AF',
          'Peripartum Cardiomyopathy (PPCM)',
          'Hypertensive Heart Disease',
          'HIV-associated cardiomyopathy',
          'Cor pulmonale (TB, COPD)',
          'Dilated Cardiomyopathy',
        ]),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Clinical examination: JVP, apex beat, auscultation (S3, murmurs, crackles), oedema',
          'SpO₂ (pulse oximetry)',
          'ECG (AF, LVH, ischaemia, bundle branch block)',
          'CXR (cardiomegaly, pulmonary oedema — bat-wing pattern, Kerley B lines, pleural effusion)',
          'RBS (cardiomyopathy + diabetes is common in Ethiopia)',
        ],
        secondaryLevel: [
          'FBC (anaemia worsens heart failure)',
          'Serum electrolytes (hyponatraemia = poor prognosis; hypokalaemia with diuretics)',
          'Creatinine, BUN (cardiorenal syndrome)',
          'BNP or NT-proBNP (diagnostic and prognostic biomarker)',
          'Serum troponin (ACS as precipitant)',
          'LFTs (hepatic congestion)',
          'TSH (thyroid disease as precipitant)',
          'Echocardiography (ESSENTIAL — EF, valvular lesions, pericardial effusion, wall motion)',
          'HIV serology (HIV cardiomyopathy)',
          'Rheumatic fever screen (ASO titre, throat swab) for RHD',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('Sit upright — head of bed 45–60° or dangle legs over bed edge (reduces preload)', isHighlight: true),
        ProtocolBullet('Oxygen: mask O₂ (target SpO₂ 94–98%); HFNO/BiPAP if refractory hypoxia (SpO₂ < 90% despite 10 L O₂)'),
        ProtocolBullet('IV access — do NOT give large fluid boluses in heart failure (worsens pulmonary oedema)', isWarning: true),
        ProtocolBullet('Daily weight monitoring (fluid balance); fluid restriction to 1–1.5 L/day in severe ADHF'),
        ProtocolBullet('Low-sodium diet (< 2 g Na/day = no added salt)'),
        ProtocolBullet('Continuous ECG monitoring (AF is common precipitant — rate control essential)'),
        ProtocolBullet('Identify and treat precipitant: infection (pneumonia, endocarditis), AF with rapid ventricular rate, medication non-compliance, MI, anaemia, thyrotoxicosis'),
        ProtocolBullet('DVT prophylaxis: Enoxaparin 40 mg SC OD (if not on anticoagulation for AF)'),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Acute Decongestion — IV Phase', bullets: [
            ProtocolBullet('Furosemide 40–80 mg IV (higher dose if on chronic oral Furosemide) — aim for urine output ≥ 200 mL/h', isHighlight: true),
            ProtocolBullet('Morphine 2–4 mg IV (anxiolysis, venodilation, dyspnoea relief) — use cautiously; monitor RR and CO₂'),
            ProtocolBullet('GTN IV infusion (if available) 10–200 mcg/min — potent vasodilator (avoid if SBP < 100 mmHg)'),
          ]),
          TreatmentRegimen(label: 'Oral Maintenance Therapy (Chronic HF)', bullets: [
            ProtocolBullet('ACE Inhibitor: Enalapril 5–20 mg PO BD or Lisinopril 5–40 mg OD (start low, titrate; contraindicated in pregnancy/AKI/hyperkalaemia)', isHighlight: true),
            ProtocolBullet('Beta-Blocker: Carvedilol 3.125–25 mg PO BD or Bisoprolol 1.25–10 mg OD (start after decongestion; NOT in acute decompensation)', isWarning: true),
            ProtocolBullet('Spironolactone 25–50 mg OD (for HFrEF EF < 40%; monitor K+)'),
            ProtocolBullet('Furosemide 40–160 mg OD (adjust to maintain euvolaemia)'),
            ProtocolBullet('Digoxin 0.0625–0.125 mg OD (for AF rate control OR refractory HFrEF in sinus rhythm — check levels)'),
          ]),
          TreatmentRegimen(label: 'Cardiogenic Shock', bullets: [
            ProtocolBullet('Do NOT give IV fluids/diuretics in shock without vasopressor support', isWarning: true),
            ProtocolBullet('Norepinephrine 0.1–3 mcg/kg/min IV (vasopressor of choice)'),
            ProtocolBullet('Dobutamine 2.5–20 mcg/kg/min IV (inotropic support — adds to Norepinephrine; increases O₂ demand)'),
            ProtocolBullet('Urgent cardiology consultation + transfer to cardiac ICU'),
          ]),
        ],
        notes: [
          'RHD + AF: anticoagulate with Warfarin (target INR 2–3) — reduces stroke risk by 65%.',
          'PPCM: bromocriptine 2.5 mg BD for 2 weeks (inhibits prolactin — improves LV recovery); ACE-I (post-delivery).',
          'Avoid NSAIDs, calcium channel blockers (verapamil/diltiazem), TZDs — worsen heart failure.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Cardiogenic shock (SBP < 90, end-organ dysfunction) → ICU', isWarning: true),
        ProtocolBullet('SpO₂ < 90% despite maximum O₂ — intubation/HFNO needed'),
        ProtocolBullet('New murmur + acute decompensation (valve rupture, endocarditis)'),
        ProtocolBullet('Echocardiography needed for diagnosis/management planning (primary hospital → general hospital)'),
        ProtocolBullet('Surgical referral: severe rheumatic valvular disease (mitral stenosis balloon valvulotomy, valve replacement)'),
      ],
    ),

    ClinicalProtocol(
      id: 'peptic_ulcer',
      title: 'Peptic Ulcer Disease & H. pylori',
      subtitle: 'Diagnosis, Treatment & Upper GI Bleed',
      category: ProtocolCategory.medicine,
      searchTags: ['peptic ulcer', 'helicobacter pylori', 'hp', 'pud', 'omeprazole', 'triple therapy', 'upper gi bleed', 'haematemesis', 'melaena', 'gastric ulcer', 'duodenal ulcer'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Internal Medicine Ch. 9',
      presentation: [
        ProtocolBullet('Epigastric pain/burning — classically post-prandial (gastric ulcer) or relieved by food (duodenal ulcer)'),
        ProtocolBullet('Nausea, bloating, early satiety, belching'),
        ProtocolBullet('H. pylori infection is the most common cause (> 70% in Ethiopian adults)', isHighlight: true),
        ProtocolBullet('NSAIDs (Diclofenac, Ibuprofen, Aspirin) — 2nd most common cause; potentiates H. pylori'),
        ProtocolBullet('⚠️ Upper GI Bleeding — Haematemesis / Melaena:', isWarning: true, subBullets: [
          'Haematemesis: vomiting of bright red blood or "coffee-ground" material',
          'Melaena: black, tarry, foul-smelling stool (blood digested in upper GI)',
          'Haemodynamic instability: tachycardia (HR > 100), hypotension (SBP < 90), syncope, pallor',
          'Rockford/Glasgow-Blatchford Score ≥ 6 → need endoscopic therapy',
        ]),
        ProtocolBullet('Alarm features (require urgent endoscopy/surgical consultation):', isWarning: true, subBullets: [
          'Unintentional weight loss',
          'Dysphagia / odynophagia',
          'Iron-deficiency anaemia',
          'Persistent vomiting',
          'Age > 45 with new-onset symptoms',
          'Family history of gastric cancer',
        ]),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'H. pylori urea breath test (preferred non-invasive) — 4 weeks after PPI if recently on PPI',
          'H. pylori stool antigen test (alternative non-invasive; widely available)',
          'H. pylori serology (less accurate after treatment)',
          'FBC (iron-deficiency anaemia from chronic GI blood loss)',
          'Stool occult blood (faecal occult blood — FOB)',
        ],
        secondaryLevel: [
          'Upper GI Endoscopy (OGD): definitive diagnosis; visualise ulcer, biopsy for H. pylori (rapid urease test/histology), assess stigmata of haemorrhage',
          'Blood group and crossmatch (GI bleed — urgent)',
          'Serum electrolytes, creatinine (pre-endoscopy/surgery)',
          'PT/INR (coagulopathy)',
          'Serum iron, ferritin (iron-deficiency anaemia)',
          'Serum gastrin level (Zollinger-Ellison syndrome if recurrent/refractory ulcers)',
          'CXR erect (exclude perforation — free air under diaphragm)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('Stop NSAIDs / Aspirin (if possible); change to Paracetamol for analgesia'),
        ProtocolBullet('Avoid alcohol, tobacco, spicy foods, coffee during active ulcer'),
        ProtocolBullet('Eat smaller, more frequent meals; avoid eating 2–3 h before bed'),
        ProtocolBullet('Reduce stress, improve sleep'),
        ProtocolBullet('Upper GI Bleed (Active):', isWarning: true, subBullets: [
          'Keep patient NPO',
          '2 large-bore IV cannulae (16G); aggressive IV crystalloid resuscitation',
          'Cross-match and transfuse packed red cells (Hgb < 7 g/dL; or < 9 g/dL in ischaemic heart disease)',
          'IV PPI infusion: Omeprazole 80 mg IV bolus then 8 mg/h infusion × 72 h',
          'Urgent OGD within 24 h (< 12 h in haemodynamic instability)',
        ]),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'H. pylori Eradication — 1st-line Triple Therapy (14 days)', bullets: [
            ProtocolBullet('Omeprazole 20 mg PO BD + Amoxicillin 1 g PO BD + Clarithromycin 500 mg PO BD × 14 days', isHighlight: true),
            ProtocolBullet('Alternative (Penicillin allergy): Omeprazole 20 mg BD + Metronidazole 500 mg BD + Clarithromycin 500 mg BD × 14 days'),
            ProtocolBullet('Confirm eradication with urea breath test or stool antigen ≥ 4 weeks after completing therapy'),
          ]),
          TreatmentRegimen(label: 'Bismuth-based Quadruple Therapy (if clarithromycin resistance, 2nd-line)', bullets: [
            ProtocolBullet('Omeprazole 20 mg BD + Bismuth Subsalicylate 2 tabs QID + Metronidazole 500 mg TID + Tetracycline 500 mg QID × 10–14 days'),
          ]),
          TreatmentRegimen(label: 'PPI Maintenance (H. pylori Negative or Ongoing NSAID)', bullets: [
            ProtocolBullet('Omeprazole 20 mg PO OD × 4–8 weeks (gastric ulcer); 2–4 weeks (duodenal ulcer)', isHighlight: true),
            ProtocolBullet('If must continue NSAIDs: add Misoprostol 200 mcg QID or PPI indefinitely'),
          ]),
        ],
        notes: [
          'In Ethiopia, clarithromycin resistance is rising — bismuth quadruple therapy may be preferred first-line in refractory areas.',
          'Surgical referral for: massive GI bleeding uncontrolled endoscopically, perforation (peritonitis), gastric outlet obstruction, or suspected malignancy.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Haemodynamic instability (GI bleed) → emergency referral for OGD + endoscopic haemostasis', isWarning: true),
        ProtocolBullet('Suspected perforation (acute abdomen, erect CXR free air) → emergency surgical laparotomy'),
        ProtocolBullet('Persistent vomiting with succussion splash (pyloric stenosis / GOO)'),
        ProtocolBullet('Suspected malignancy (alarm features above) → OGD + biopsy'),
        ProtocolBullet('Failed 2 courses of H. pylori eradication (requires culture + sensitivity testing)'),
      ],
    ),

    ClinicalProtocol(
      id: 'acute_coronary_syndrome',
      title: 'Acute Coronary Syndrome (ACS)',
      subtitle: 'STEMI, NSTEMI & Unstable Angina Management',
      category: ProtocolCategory.medicine,
      searchTags: ['acs', 'stemi', 'nstemi', 'myocardial infarction', 'heart attack', 'chest pain', 'troponin', 'aspirin', 'clopidogrel', 'heparin', 'streptokinase'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Internal Medicine Ch. 4',
      presentation: [
        ProtocolBullet('Substernal chest pressure, heaviness, squeezing, crushing, or burning pain lasting > 20 minutes'),
        ProtocolBullet('Radiation to left arm, shoulder, neck, jaw, interscapular region, or epigastrium'),
        ProtocolBullet('Associated symptoms: diaphoresis, dyspnea, nausea, vomiting, presyncope, anxiety ("sense of impending doom")'),
        ProtocolBullet('⚠️ Atypical presentations in diabetics, elderly, and women: painless or presenting solely with dyspnea, fatigue, syncope, or delirium', isHighlight: true),
        ProtocolBullet('⚠️ Red Flags / Hemodynamic Instability:', isWarning: true, subBullets: [
          'Cardiogenic shock: SBP < 90 mmHg, cold clammy extremities, oliguria, confusion',
          'Acute pulmonary edema: bilateral crackles, severe dyspnea, pink frothy sputum',
          'Malignant ventricular arrhythmias: sustained VT, ventricular fibrillation, cardiac arrest',
          'High-degree AV block (especially in inferior STEMI — RCA occlusion)',
        ]),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          '12-lead ECG STAT (within 10 minutes of presentation) — repeat q15–30min if initial is non-diagnostic and symptoms persist',
          'ECG criteria: STEMI = new ST elevation at J point in ≥ 2 contiguous leads (≥ 2.5 mm in men < 40, ≥ 2 mm in men ≥ 40, ≥ 1.5 mm in women in V2-V3; ≥ 1 mm in other leads) or new LBBB',
          'Continuous pulse oximetry, blood pressure, cardiac monitor',
          'Random blood sugar (RBS) — exclude hypoglycemia; detect stress hyperglycemia',
        ],
        secondaryLevel: [
          'Cardiac biomarkers: Troponin I or T (preferred — serial at 0, 3, and 6 hours) or CK-MB if troponin unavailable',
          'FBC, serum electrolytes (potassium and magnesium optimization prevents arrhythmias)',
          'Serum creatinine and BUN (baseline before contrast / medications)',
          'Lipid profile and HbA1c (secondary risk factor evaluation)',
          'Chest X-ray (exclude aortic dissection, pneumonia, pneumothorax; evaluate pulmonary edema)',
          'Echocardiography (wall motion abnormalities, LV ejection fraction, mechanical complications)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('⚠️ TIME IS MUSCLE — Rapid triage and initiation of MONA protocol within minutes of arrival', isWarning: true, isHighlight: true),
        ProtocolBullet('Strict bed rest, continuous ECG and oxygen saturation monitoring; keep defibrillator at bedside'),
        ProtocolBullet('Oxygen: give ONLY if SpO₂ < 90% or respiratory distress (hyperoxia causes paradoxical coronary vasoconstriction)', isWarning: true),
        ProtocolBullet('Two large-bore IV lines; avoid unnecessary intramuscular injections (causes CK-MB elevation, hematomas after thrombolysis)'),
        ProtocolBullet('Pain relief: Morphine 2–4 mg IV slow push q5–15min PRN (dilates venous capacitance vessels, reduces preload and myocardial O₂ demand)'),
        ProtocolBullet('Sublingual Nitroglycerin (NTG) 0.4 mg SL q5min up to 3 doses (contraindicated if SBP < 90 mmHg, HR < 50 or > 100 bpm, or RV infarction)', isWarning: true),
        ProtocolBullet('High-dose statin: Atorvastatin 80 mg PO stat regardless of baseline cholesterol (pleiotropic plaque stabilization)', isHighlight: true),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Dual Antiplatelet Therapy (DAPT) — Immediate', bullets: [
            ProtocolBullet('Aspirin: 300 mg PO chewed or crushed immediately (non-enteric coated), then 75–100 mg PO daily indefinitely', isHighlight: true),
            ProtocolBullet('PLUS Clopidogrel loading dose: 300 mg PO (or 600 mg if primary PCI is planned); 75 mg PO if age > 75 receiving fibrinolysis; then 75 mg PO daily for 12 months', isHighlight: true),
          ]),
          TreatmentRegimen(label: 'Anticoagulation', bullets: [
            ProtocolBullet('Enoxaparin (LMWH): 30 mg IV bolus, followed by 1 mg/kg SC q12h (in patients < 75 yrs and normal renal function)', isHighlight: true),
            ProtocolBullet('Alternative: Unfractionated Heparin (UFH) 60 IU/kg IV bolus (max 4000 IU), then infusion 12 IU/kg/h (target aPTT 50–70s)'),
          ]),
          TreatmentRegimen(label: 'Reperfusion Strategy — STEMI', bullets: [
            ProtocolBullet('Primary PCI: Preferred if patient can reach cardiac cath lab and balloon inflation within 120 minutes of first medical contact', isHighlight: true),
            ProtocolBullet('Fibrinolysis (District / General Hospital where PCI unavailable): Give if symptom onset < 12 hours and no contraindications:', subBullets: [
              'Streptokinase 1.5 million units in 100 mL 0.9% NaCl IV over 60 minutes (widely available in Ethiopian tertiary/general hospitals)',
              '⚠️ Screen for absolute contraindications: prior intracranial hemorrhage, known cerebrovascular malformation, ischemic stroke within 3 months, active bleeding, severe closed-head trauma within 3 months',
            ], isWarning: true),
          ]),
          TreatmentRegimen(label: 'Long-term Secondary Prevention', bullets: [
            ProtocolBullet('Beta-blocker: Metoprolol 25–50 mg PO BD or Carvedilol 6.25–25 mg PO BD (initiate within 24 hours if no signs of heart failure or cardiogenic shock)'),
            ProtocolBullet('ACE Inhibitor: Enalapril 2.5–10 mg PO BD or Lisinopril 5–20 mg PO OD (especially for anterior MI, EF < 40%, or diabetes)'),
            ProtocolBullet('High-intensity Statin: Atorvastatin 40–80 mg PO OD indefinitely'),
          ]),
        ],
        notes: [
          'Right Ventricular (RV) Infarction: Suspect in inferior STEMI (leads II, III, aVF) with hypotension and clear lung fields. Confirm with right-sided leads (V4R). Treatment: IV fluid boluses; STRICTLY AVOID nitrates and diuretics.',
          'Post-fibrinolysis monitoring: Watch for reperfusion signs (resolution of chest pain, > 50% ST elevation recovery at 90 min, reperfusion arrhythmias).',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('STEMI presenting within window when Primary PCI capability is accessible within 120 min', isHighlight: true),
        ProtocolBullet('Cardiogenic shock or severe acute pulmonary edema refractory to medical therapy', isWarning: true),
        ProtocolBullet('Failed fibrinolysis (persistent ST elevation and chest pain at 90 minutes) → urgent rescue PCI'),
        ProtocolBullet('Mechanical complications of MI: acute mitral regurgitation (papillary muscle rupture), ventricular septal defect (VSD), free wall rupture'),
        ProtocolBullet('High-risk NSTEMI / Unstable Angina with persistent dynamic ECG changes or hemodynamic instability'),
      ],
    ),

    // ─────────────────────────────────────────────────────────────────────────
    // SURGERY & TRAUMA (5 conditions)
    // ─────────────────────────────────────────────────────────────────────────

    ClinicalProtocol(
      id: 'acute_appendicitis',
      title: 'Acute Appendicitis',
      subtitle: 'Alvarado Score & Surgical Management',
      category: ProtocolCategory.surgery,
      searchTags: ['appendicitis', 'alvarado', 'mcburney', 'rebound tenderness', 'rlq pain', 'appendectomy', 'rovsing', 'psoas sign', 'peritonitis', 'acute abdomen'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Surgery Ch. 3',
      presentation: [
        ProtocolBullet('Classic: Periumbilical pain migrating to RLQ (McBurney\'s point) over 12–24 h'),
        ProtocolBullet('Anorexia, nausea, vomiting (typically after pain onset)'),
        ProtocolBullet('Low-grade fever (37.8–38.3°C — high fever suggests perforation/peritonitis)'),
        ProtocolBullet('RLQ tenderness; guarding, rigidity (peritoneal signs)'),
        ProtocolBullet('Rovsing\'s sign (RLQ pain on palpating LIF), Psoas sign (pain on hip extension), Obturator sign (pain on internal hip rotation for pelvic appendix)'),
        ProtocolBullet('Alvarado Score (MANTRELS) — each criterion scores 1 point except marked (*) = 2 pts:', subBullets: [
          'Migration of pain to RLQ',
          'Anorexia',
          'Nausea/Vomiting',
          'RLQ tenderness * (2 pts)',
          'Rebound tenderness',
          'Elevated temperature (> 37.3°C)',
          'Leukocytosis (WBC > 10,000) * (2 pts)',
          'Shift to left (neutrophilia)',
          'Score ≥ 7 → high risk, surgical consultation; 4–6 → intermediate; < 4 → low risk',
        ], isHighlight: true),
        ProtocolBullet('⚠️ Perforated appendicitis: generalised peritonism (rigid abdomen, guarding throughout), high fever, septic shock', isWarning: true),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'FBC (leukocytosis — WBC > 10,000; left shift)',
          'CRP (elevated > 10 mg/L)',
          'Urine dipstick (exclude UTI/urolithiasis)',
          'Urine pregnancy test (females of childbearing age — exclude ectopic pregnancy)',
          'Erect CXR (exclude visceral perforation — free air)',
        ],
        secondaryLevel: [
          'Abdominal ultrasound (appendix diameter > 6 mm, non-compressible, periappendiceal fluid — sensitivity 75–90%)',
          'CT abdomen/pelvis (gold standard — sensitivity > 95%; reserved for diagnostic uncertainty)',
          'Serum electrolytes, creatinine (pre-operative)',
          'Blood group and crossmatch',
          'Blood culture (if septic/peritonitis)',
          'Diagnostic laparoscopy (if imaging inconclusive and clinical suspicion persists)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('NPO (nothing by mouth) immediately'),
        ProtocolBullet('IV access + IV crystalloid fluid resuscitation'),
        ProtocolBullet('Analgesia: Morphine 0.1 mg/kg IV q4h (adequate pain relief does NOT mask peritoneal signs)', isHighlight: true),
        ProtocolBullet('Pre-operative antibiotic prophylaxis within 60 min of incision', isHighlight: true),
        ProtocolBullet('Surgical consent and pre-operative checklist'),
        ProtocolBullet('Monitoring: vitals q1h, urine output (catheterise for peritonitis)'),
        ProtocolBullet('Do NOT give laxatives, enemas, or heat to abdomen', isWarning: true),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Simple (Uncomplicated) Appendicitis', bullets: [
            ProtocolBullet('Emergency appendectomy (open or laparoscopic) — within 24 h of diagnosis', isHighlight: true),
            ProtocolBullet('Pre-op prophylaxis: Ceftriaxone 1–2 g IV + Metronidazole 500 mg IV (single dose, 30–60 min before incision)'),
            ProtocolBullet('Post-op antibiotics NOT required for uncomplicated appendicitis'),
          ]),
          TreatmentRegimen(label: 'Perforated / Complicated Appendicitis', bullets: [
            ProtocolBullet('Emergency appendectomy (within 6 h — peritonitis is a surgical emergency)', isWarning: true),
            ProtocolBullet('Pre-op: aggressive fluid resuscitation (1–2 L NS), blood cultures, broad-spectrum antibiotics'),
            ProtocolBullet('Intra-operative: peritoneal lavage, drain placement'),
            ProtocolBullet('Post-op antibiotics: Ceftriaxone 1–2 g IV OD + Metronidazole 500 mg IV q8h × 3–5 days (until afebrile 48 h and WBC normalised)'),
          ]),
          TreatmentRegimen(label: 'Appendiceal Mass (Late Presentation > 5 days)', bullets: [
            ProtocolBullet('Conservative management: IV antibiotics + IV fluids; interval appendectomy at 6–8 weeks if mass resolves'),
            ProtocolBullet('Emergency surgery if patient deteriorates (rupture, septic shock)'),
          ]),
        ],
        notes: [
          'Negative appendectomy rate should be < 20% — diagnostic imaging reduces unnecessary operations.',
          'In Ethiopia, late presentation with peritonitis/mass is common due to access delays — maintain high surgical expertise in perforated cases.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('All cases with Alvarado ≥ 7 or peritonitis → surgical unit immediately', isWarning: true),
        ProtocolBullet('Perforated appendix with generalised peritonitis → OT emergency'),
        ProtocolBullet('Septic shock — resuscitate and transfer simultaneously'),
        ProtocolBullet('No OT/surgeon at health centre/primary hospital → pre-refer with IV antibiotics + fluids + analgesia'),
      ],
    ),

    ClinicalProtocol(
      id: 'traumatic_brain_injury',
      title: 'Traumatic Brain Injury (TBI)',
      subtitle: 'GCS Classification & Initial Management',
      category: ProtocolCategory.surgery,
      searchTags: ['tbi', 'traumatic brain injury', 'gcs', 'glasgow coma scale', 'head injury', 'intracranial', 'neurosurgery', 'mannitol', 'ct head', 'burr hole'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Surgery Ch. 1 (Emergency)',
      presentation: [
        ProtocolBullet('History of head trauma (road traffic accident, fall, assault)'),
        ProtocolBullet('Glasgow Coma Scale (GCS) Classification:', isHighlight: true, subBullets: [
          'Mild TBI (GCS 13–15): brief loss of consciousness, amnesia for event, headache, dizziness, no focal deficit',
          'Moderate TBI (GCS 9–12): prolonged LOC, focal neurological signs, confusion',
          'Severe TBI (GCS ≤ 8): prolonged coma, requires definitive airway management',
        ]),
        ProtocolBullet('⚠️ Danger signs — urgent neurosurgical evaluation:', isWarning: true, subBullets: [
          'Deteriorating GCS (drop ≥ 2 points)',
          'Unequal pupils or fixed dilated pupils (transtentorial herniation)',
          'Cushing Reflex: hypertension + bradycardia + irregular breathing (late sign of raised ICP)',
          'Battle\'s sign (retroauricular bruising), raccoon eyes, haemotympanum (base of skull fracture)',
          'CSF rhinorrhoea or otorrhoea',
          'Penetrating head injury',
        ]),
        ProtocolBullet('Scalp lacerations: profuse bleeding possible (scalp is highly vascular); may cause significant haemorrhagic shock'),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'GCS assessment (E+V+M) — score all 3 components; document time',
          'Pupils: size, symmetry, reactivity to light',
          'Vital signs: BP, HR, RR, SpO₂, Temperature',
          'Blood glucose (hypoglycaemia mimics TBI)',
          'Cervical spine immobilisation (all unconscious trauma patients)',
          'Skull X-ray (if CT unavailable — detects fracture, midline shift in pneumocephalus)',
        ],
        secondaryLevel: [
          'CT head (WITHOUT contrast) — URGENT if: GCS < 15 at 2 h after injury, skull fracture suspected, vomiting ≥ 2 episodes, age ≥ 65, coagulopathy, dangerous mechanism',
          'C-spine CT (if clinical suspicion of cervical injury)',
          'FBC, coagulation (PT, APTT) — anticoagulation status; thrombocytopenia',
          'Blood group and crossmatch',
          'Serum electrolytes (SIADH, DI in severe TBI)',
          'Blood culture + urine culture (infection in prolonged coma)',
          'ABG (ventilated patients)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('⚠️ ABCDE first — resuscitate, then assess neurology', isWarning: true, isHighlight: true),
        ProtocolBullet('Airway: Jaw thrust (avoid neck flexion), suction, OPA/NPA; RSI intubation if GCS ≤ 8', isHighlight: true),
        ProtocolBullet('Cervical spine: immobilise with hard collar + spinal board until C-spine injury excluded'),
        ProtocolBullet('Breathing: O₂ 10–15 L/min; target SpO₂ ≥ 94%; avoid hyperventilation (causes cerebral vasoconstriction)', isWarning: true),
        ProtocolBullet('Circulation: IV access × 2; resuscitate with NS or RL to MAP ≥ 80 mmHg (cerebral perfusion pressure); avoid hypotension (SBP < 90 mmHg doubles mortality)'),
        ProtocolBullet('Head position: 30° head elevation; neutral neck position; avoid tight cervical collar'),
        ProtocolBullet('ICP management: Mannitol 0.5–1 g/kg IV over 20 min (repeat q4–6h if needed; maintain serum osmolality < 320 mOsm)', isHighlight: true),
        ProtocolBullet('3% NaCl (hypertonic saline) as alternative to Mannitol: 2 mL/kg IV bolus for acute herniation'),
        ProtocolBullet('Seizure prophylaxis: Phenytoin 15–20 mg/kg IV loading (or Levetiracetam if available) × 7 days for severe TBI'),
        ProtocolBullet('Glucose control: target 7.8–10 mmol/L; avoid hypoglycaemia AND aggressive hyperglycaemia'),
        ProtocolBullet('Temperature control: treat fever aggressively (fever worsens TBI outcomes) — Paracetamol 1 g q6h; cooling blanket if available'),
        ProtocolBullet('Prophylactic antibiotics: NOT for closed TBI; for open/penetrating injuries: Ceftriaxone 2 g IV BD + Metronidazole 500 mg q8h'),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Mild TBI (GCS 13–15) — Observation', bullets: [
            ProtocolBullet('Observe in hospital × 12–24 h (GCS 13–14) or home (GCS 15 with safety netting) — return if headache worsening, vomiting, confusion, seizure'),
            ProtocolBullet('Analgesia: Paracetamol 1 g q6h (avoid NSAIDs — increased bleeding risk)', isHighlight: true),
            ProtocolBullet('CT head if any NICE head injury criteria met (see investigations above)'),
          ]),
          TreatmentRegimen(label: 'Moderate/Severe TBI — ICU Protocol', bullets: [
            ProtocolBullet('Intubation + mechanical ventilation (GCS ≤ 8; target PaCO₂ 35–40 mmHg — normocapnia)'),
            ProtocolBullet('ICP monitoring (if available): maintain ICP < 20 mmHg, CPP > 60 mmHg'),
            ProtocolBullet('Neurosurgery: Emergency burr hole / craniotomy for expanding extradural haematoma (lucid interval → rapid deterioration)', isWarning: true),
          ]),
        ],
        notes: [
          'Extradural Haematoma (EDH): arterial bleed; "lucid interval" then rapid deterioration — neurosurgical emergency.',
          'Subdural Haematoma (SDH): venous bleed; no lucid interval; poor prognosis; decompressive craniotomy.',
          'Diffuse Axonal Injury (DAI): no specific surgical treatment; ICU supportive care, rehabilitation.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('GCS ≤ 8 or deteriorating GCS → immediate neurosurgical referral', isWarning: true, isHighlight: true),
        ProtocolBullet('CT showing haematoma (EDH, SDH, ICH) → emergency craniotomy/burr hole if available'),
        ProtocolBullet('Give: Mannitol + intubate → refer immediately; do NOT delay for CT if patient deteriorating'),
        ProtocolBullet('Open skull fracture / depressed fracture → OT + IV antibiotics'),
        ProtocolBullet('Penetrating head injury → neurosurgical emergency'),
      ],
    ),

    ClinicalProtocol(
      id: 'burn_management',
      title: 'Burn Management',
      subtitle: 'Assessment, Fluid Resuscitation & Wound Care',
      category: ProtocolCategory.surgery,
      searchTags: ['burn', 'parkland', 'rule of nines', 'tbsa', 'escharotomy', 'silvadene', 'silver sulfadiazine', 'smoke inhalation', 'fluid resuscitation burn', 'second degree', 'third degree'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Surgery Ch. 7',
      presentation: [
        ProtocolBullet('History: mechanism (flame, scald, chemical, electrical, contact), time of burn'),
        ProtocolBullet('Burn depth classification:', subBullets: [
          '1st degree (Superficial): erythema only, no blistering, blanches with pressure (e.g., sunburn)',
          '2nd degree/Partial thickness: blistering, moist, painful, blanches with pressure',
          '3rd degree/Full thickness: leathery, waxy/charred, painless (nerves destroyed), does NOT blanche',
          '4th degree: extends to muscle/bone — requires extensive surgical debridement',
        ]),
        ProtocolBullet('TBSA calculation — Rule of Nines (adults):', isHighlight: true, subBullets: [
          'Head & neck: 9%',
          'Each arm: 9% (total 18%)',
          'Chest (front): 18%',
          'Back: 18%',
          'Each thigh: 9%; each lower leg: 9% (each leg = 18%; total 36%)',
          'Perineum: 1%',
          'Palm of patient\'s hand = ~1% TBSA (useful for irregular burns)',
        ]),
        ProtocolBullet('⚠️ Inhalation injury: singed nasal hairs, hoarse voice, stridor, soot in sputum, carbonaceous sputum — early intubation before airway swelling', isWarning: true),
        ProtocolBullet('Major burns (adult): TBSA ≥ 15% (≥ 10% in children); all full-thickness burns ≥ 5%; facial/perineal/hand/circumferential burns'),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Estimate TBSA (Rule of Nines or Lund-Browder)',
          'Burn depth assessment (clinical)',
          'Airway assessment (inhalation injury)',
          'BP, HR, RR, SpO₂, urine output (hourly catheterisation for major burns)',
          'Body weight (essential for Parkland fluid calculation)',
        ],
        secondaryLevel: [
          'FBC, serum electrolytes, BUN/creatinine (renal function)',
          'Blood glucose',
          'ABG + carboxyhaemoglobin (COHb) — carbon monoxide poisoning (SpO₂ falsely normal)',
          'Blood culture (sepsis workup)',
          'Wound swab culture (infection monitoring)',
          'Chest X-ray (inhalation injury, pneumonia)',
          'ECG (electrical burns — arrhythmias)',
          'Urine myoglobin (electrical burns — rhabdomyolysis → AKI)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('STOP THE BURN: remove burning agent (clothing, jewellery, chemicals); cool with running water 15–20°C for 10–20 min', isHighlight: true),
        ProtocolBullet('Do NOT use ice, butter, toothpaste, or traditional remedies — worsen injury', isWarning: true),
        ProtocolBullet('Airway first: 100% O₂ via non-rebreather mask (CO poisoning); intubate early for inhalation injury (stridor, progressive hoarseness)', isHighlight: true),
        ProtocolBullet('Wrap patient in clean dry dressing/sheet (hypothermia prevention); do NOT break blisters intentionally'),
        ProtocolBullet('Urinary catheter for major burns — target UO 0.5–1 mL/kg/h (adults); 1–1.5 mL/kg/h (children)', isHighlight: true),
        ProtocolBullet('Nasogastric tube for burns > 20% TBSA — early enteral nutrition prevents ileus and Curling\'s ulcer'),
        ProtocolBullet('Wound care: Silver Sulfadiazine (SSD) 1% cream or Mepitel dressing to partial-thickness burns; full-thickness burns need OT debridement + grafting'),
        ProtocolBullet('Tetanus prophylaxis: Tetanus Toxoid if not up-to-date; Tetanus Immunoglobulin if heavily contaminated burn + unknown vaccination'),
        ProtocolBullet('Escharotomy: for circumferential full-thickness burns causing compartment syndrome (loss of distal pulses, paraesthesia, pain on passive stretch)', isHighlight: true),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Fluid Resuscitation — Parkland Formula', bullets: [
            ProtocolBullet('Parkland Formula: 4 mL × Weight (kg) × %TBSA of 2nd and 3rd degree burns (do NOT include 1st degree)', isHighlight: true),
            ProtocolBullet('Fluid: Ringer\'s Lactate (preferred) or Normal Saline'),
            ProtocolBullet('Administration:', subBullets: [
              '50% of total in first 8 hours FROM BURN TIME (NOT from admission time)',
              '50% of total in next 16 hours',
            ]),
            ProtocolBullet('Adjust rate according to urine output — increase if UO < 0.5 mL/kg/h; decrease if > 1 mL/kg/h'),
            ProtocolBullet('Add D5% (5% Dextrose) for children (to prevent hypoglycaemia) — 5% Dextrose in Lactated Ringer\'s at maintenance rate'),
          ]),
          TreatmentRegimen(label: 'Analgesia', bullets: [
            ProtocolBullet('Morphine 0.1 mg/kg IV q4h (titrate to pain) — do NOT withhold adequate analgesia for burns', isHighlight: true),
            ProtocolBullet('Ketamine 0.5–1 mg/kg IV for dressing changes (procedural sedation analgesia)'),
            ProtocolBullet('Regular Paracetamol 1 g q6h as background analgesic'),
          ]),
          TreatmentRegimen(label: 'Prophylactic Antibiotics', bullets: [
            ProtocolBullet('Do NOT use prophylactic systemic antibiotics routinely (promotes resistance)', isWarning: true),
            ProtocolBullet('Antibiotics ONLY for confirmed infection: wound swab + culture, fever, rising WBC, wound changes'),
          ]),
        ],
        notes: [
          'Nutritional support: Burns are hypermetabolic — enteral nutrition 25–35 kcal/kg/day starting within 6 h if possible.',
          'DVT prophylaxis: Enoxaparin 40 mg SC OD once haemostasis achieved.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Major burns > 15% TBSA adult (> 10% in children, elderly, or immunocompromised) → burns unit / tertiary centre', isWarning: true),
        ProtocolBullet('Inhalation injury → intubate and refer with secure airway'),
        ProtocolBullet('Facial, perineal, hand, foot, or circumferential burns → specialised burns centre'),
        ProtocolBullet('Electrical burns (internal injury extent unpredictable; cardiac arrhythmia risk)'),
        ProtocolBullet('Chemical burns (ongoing damage until decontaminated)'),
      ],
    ),

    ClinicalProtocol(
      id: 'snakebite',
      title: 'Snakebite Envenomation',
      subtitle: '20WBCT Test & Antivenom Protocol — Ethiopian Context',
      category: ProtocolCategory.surgery,
      searchTags: ['snakebite', 'antivenom', '20wbct', 'whole blood clotting', 'viper', 'cobra', 'polyvalent', 'envenomation', 'fang marks', 'haemotoxic', 'neurotoxic'],
      stgReference: 'EPHI Snakebite Protocol / Ethiopian STG 4th Ed. 2021',
      presentation: [
        ProtocolBullet('History: snake appearance (colour, pattern, head shape — triangular = viper), time and site of bite, first aid applied'),
        ProtocolBullet('Local envenomation (Viper/cytotoxic): pain, swelling, bruising, blistering, tissue necrosis at bite site'),
        ProtocolBullet('Systemic envenomation — Haemotoxic (Viper) signs:', isWarning: true, subBullets: [
          '20WBCT: Blood fails to clot in 20 min (DIC/venom coagulopathy)',
          'Haematemesis, haematuria (haemoglobinuria), gingival bleeding, epistaxis',
          'Petechiae, ecchymoses',
          'Hypotension, shock',
        ]),
        ProtocolBullet('Systemic envenomation — Neurotoxic (Cobra/Mamba) signs:', isWarning: true, subBullets: [
          'Ptosis (drooping eyelids — earliest sign), diplopia',
          'Dysarthria, dysphagia',
          'Descending paralysis → respiratory failure (commonest cause of death)',
        ]),
        ProtocolBullet('⚠️ 20-Minute Whole Blood Clotting Test (20WBCT): Place 2 mL venous blood in glass tube; if NOT clotted at 20 min → venom coagulopathy confirmed', isHighlight: true),
        ProtocolBullet('Dry bite (no envenomation) occurs in ~20% of all bites — observe for 6–12 h before discharge'),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          '20-Minute Whole Blood Clotting Test (20WBCT) — the most important bedside test for viper bites in Ethiopia',
          'Neurological examination: ptosis, eye movements, gag reflex, respiratory effort',
          'Local wound examination: fang marks, swelling measurement, blistering',
          'Vital signs: BP, HR, RR, SpO₂',
          'Urine dipstick (haematuria, haemoglobinuria)',
        ],
        secondaryLevel: [
          'FBC (thrombocytopenia, haemolysis)',
          'PT/APTT/fibrinogen/D-dimer (coagulopathy profile)',
          'Serum creatinine, BUN (AKI from haemoglobinuria)',
          'Blood film (microangiopathic haemolytic anaemia)',
          'ECG (venom cardiotoxicity)',
          'Serum electrolytes',
          'Blood culture (wound infection)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('First aid DO\'s: Immobilise limb (splint below heart level), keep patient calm and still, mark swelling margin with pen q15min to monitor progression', isHighlight: true),
        ProtocolBullet('⚠️ NEVER: tourniquet, incision and suction, ice, electrotherapy, traditional herbal application to wound — all worsen outcomes', isWarning: true),
        ProtocolBullet('Wash wound gently with soap and water'),
        ProtocolBullet('Airway: monitor respiratory effort q15min for neurotoxic bites; have BVM and intubation equipment ready; intubate early if ptosis + respiratory compromise'),
        ProtocolBullet('IV access × 2 (large bore); IV crystalloid resuscitation for shock'),
        ProtocolBullet('Urinary catheter (strict hourly output — AKI monitoring from haemoglobinuria)'),
        ProtocolBullet('Wound care: tetanus prophylaxis; keep wound clean; antibiotics only if infected'),
        ProtocolBullet('Repeat 20WBCT at 6 h after antivenom — if still non-clotting → repeat antivenom dose'),
        ProtocolBullet('Limb elevation once antivenom administered (if no coagulopathy)'),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Antivenom Indications', bullets: [
            ProtocolBullet('⚠️ Antivenom is indicated for ANY systemic envenomation sign (coagulopathy, neurotoxicity, haemodynamic instability) or rapid/extensive local swelling', isWarning: true, isHighlight: true),
            ProtocolBullet('Do NOT give antivenom for dry bites or local swelling alone without systemic signs'),
          ]),
          TreatmentRegimen(label: 'Polyvalent Antivenom Administration', bullets: [
            ProtocolBullet('Reconstitute antivenom; dilute in 100–500 mL NS; infuse IV over 30–60 min (or slow IV push if critical)', isHighlight: true),
            ProtocolBullet('Premedication to reduce anaphylaxis risk: Epinephrine 0.25 mg SC (adult) + Chlorphenamine 10 mg IV + Hydrocortisone 100 mg IV — 15 min before antivenom', isHighlight: true),
            ProtocolBullet('Dosing: 2–5 vials initially (Ethiopian Polyvalent Snake Antivenom available at zonal hospitals); repeat 2–4 vials if systemic signs persist at 6 h'),
            ProtocolBullet('Repeat 20WBCT 6 h post-antivenom; if still non-clotting → give 2 more vials'),
            ProtocolBullet('⚠️ Anaphylaxis management: stop antivenom immediately; Epinephrine 0.5 mg IM lateral thigh + IV fluids + Hydrocortisone 100 mg IV', isWarning: true),
          ]),
          TreatmentRegimen(label: 'Neurotoxic Envenomation (Cobra)', bullets: [
            ProtocolBullet('Neostigmine 0.5–2.5 mg IV/IM + Atropine 0.5–1 mg IM/IV (anticholinesterase — reverses post-synaptic neuromuscular blockade caused by cobra venom)', isHighlight: true),
            ProtocolBullet('Administer antivenom + Neostigmine; monitor for improvement in ptosis/respiration within 1 h'),
            ProtocolBullet('Intubation and mechanical ventilation if respiratory failure develops'),
          ]),
        ],
        notes: [
          'Antivenom is available at zonal hospitals in Ethiopia — refer early from health centres.',
          'Haemodialysis for AKI from haemoglobinuria if urine output does not respond to IV fluids.',
          'Fasciotomy: indicated for compartment syndrome (tensely swollen, cyanotic, pulseless limb) — consult surgeon.',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Any systemic envenomation → refer to zonal/general hospital with antivenom', isWarning: true, isHighlight: true),
        ProtocolBullet('Respiratory failure (neurotoxic) → intubate before transfer'),
        ProtocolBullet('Positive 20WBCT → antivenom needed — refer if unavailable at current facility'),
        ProtocolBullet('AKI with oliguria not responding to IV fluids → dialysis centre'),
        ProtocolBullet('Compartment syndrome (rapidly expanding limb) → OT for fasciotomy'),
      ],
    ),

    ClinicalProtocol(
      id: 'tetanus',
      title: 'Tetanus',
      subtitle: 'Prophylaxis Decision & Active Disease Management',
      category: ProtocolCategory.surgery,
      searchTags: ['tetanus', 'lockjaw', 'trismus', 'tig', 'tetanus immunoglobulin', 'tetanus toxoid', 'metronidazole', 'diazepam', 'muscle spasm', 'opisthotonos', 'wound prophylaxis'],
      stgReference: 'Ethiopian STG 4th Ed. 2021 — Surgery Ch. 6',
      presentation: [
        ProtocolBullet('Incubation period: 3–21 days (shorter incubation = worse prognosis)'),
        ProtocolBullet('Trismus ("lockjaw") — inability to open mouth; first sign in generalised tetanus', isHighlight: true),
        ProtocolBullet('Risus sardonicus — characteristic facial spasm ("sardonic grin")'),
        ProtocolBullet('Opisthotonos — hyperextension of head and back (arching) with board-like rigidity'),
        ProtocolBullet('Generalised muscle spasms triggered by light, sound, or touch — each spasm can cause laryngospasm/asphyxia'),
        ProtocolBullet('Autonomic dysfunction (late, severe): hypertension, tachycardia alternating with hypotension, arrhythmias (profound diaphoresis)'),
        ProtocolBullet('Neonatal tetanus (umbilical stump): poor feeding, opisthotonos, spasms — in unvaccinated mothers'),
        ProtocolBullet('Grading (Phillips Scale / Ablett Classification):', subBullets: [
          'Grade I (Mild): trismus and rigidity only',
          'Grade II (Moderate): trismus, rigidity, spasms but no respiratory compromise',
          'Grade III (Severe): generalised spasms, respiratory compromise, autonomic dysfunction',
          'Grade IV (Very Severe): Grade III + life-threatening autonomic instability',
        ]),
      ],
      investigations: InvestigationsSection(
        primaryLevel: [
          'Clinical diagnosis — Tetanus is a CLINICAL diagnosis; no confirmatory test is available or needed',
          'Wound inspection and wound care (source control)',
          'Spatula test: touch posterior pharynx with spatula — tetanus causes involuntary jaw closure (positive)',
        ],
        secondaryLevel: [
          'FBC, serum electrolytes (electrolyte imbalance from sweating and spasms)',
          'Blood cultures (exclude concurrent bacteraemia from wound infection)',
          'Wound culture and Gram stain (wound of entry)',
          'CXR (aspiration pneumonia, respiratory complications)',
          'ECG monitoring (autonomic dysfunction — arrhythmias)',
          'Serum lactate, ABG (hypoxia from spasms)',
        ],
      ),
      management: ManagementSection(bullets: [
        ProtocolBullet('⚠️ QUIET, DARK room — minimise auditory and visual stimuli that trigger spasms; pad bed rails', isWarning: true, isHighlight: true),
        ProtocolBullet('Airway management: early tracheostomy in Grade II–IV tetanus (nasopharyngeal suctioning; laryngospasm risk)', isHighlight: true),
        ProtocolBullet('Mechanical ventilation if respiratory compromise or severe spasms (GCS ≤ 12, SpO₂ < 90%)'),
        ProtocolBullet('IV access + urinary catheter (fluid balance, avoid bladder distension triggering spasms)'),
        ProtocolBullet('Wound care: debridement under IV Diazepam sedation — clean wound, remove devitalised tissue and foreign bodies'),
        ProtocolBullet('NG tube (enteral nutrition — early feeding critical for recovery from hypermetabolic state)'),
        ProtocolBullet('DVT prophylaxis: Enoxaparin 40 mg SC OD'),
        ProtocolBullet('Monitoring: continuous ECG, vitals q1h, SpO₂, respiratory rate'),
      ]),
      treatment: TreatmentSection(
        regimens: [
          TreatmentRegimen(label: 'Neutralise Toxin — Immunotherapy', bullets: [
            ProtocolBullet('Human Tetanus Immunoglobulin (TIG) 500–3000 IU IM (1500 IU standard adult dose) — single dose; infiltrate portion into wound if accessible', isHighlight: true),
            ProtocolBullet('If TIG unavailable: Equine Antitetanus Serum (ATS) 10,000 IU IM (after sensitivity testing) — widely available in Ethiopia'),
            ProtocolBullet('Tetanus Toxoid (TT) 0.5 mL IM — at a DIFFERENT site from TIG (initiates active immunity)'),
          ]),
          TreatmentRegimen(label: 'Antibiotic Therapy — Source Control', bullets: [
            ProtocolBullet('Metronidazole 500 mg IV/PO q8h × 7–10 days (preferred — kills C. tetani without increasing toxin release)', isHighlight: true),
            ProtocolBullet('Alternative: Penicillin G 4 million IU IV q4–6h (older recommendation; avoid in high-dose — may potentiate spasms by antagonising GABA)'),
          ]),
          TreatmentRegimen(label: 'Spasm Control', bullets: [
            ProtocolBullet('Diazepam: Grade I–II: 5–10 mg IV q2–4h PRN (titrate to effect); Grade III–IV: continuous IV infusion 100–300 mg/24h (large doses may be needed)', isHighlight: true),
            ProtocolBullet('If Diazepam insufficient: add Baclofen (intrathecal or oral) or Midazolam infusion 0.1–0.3 mg/kg/h'),
            ProtocolBullet('Magnesium Sulphate: for autonomic dysfunction — 2 g IV loading, then 1–3 g/h infusion (reduces catecholamine release)'),
            ProtocolBullet('Vecuronium/Pancuronium (neuromuscular blockade): for Grade III–IV tetanus requiring ventilation — complete paralysis + mandatory ventilation'),
          ]),
          TreatmentRegimen(label: 'Tetanus Prophylaxis — Wound Decision Table', bullets: [
            ProtocolBullet('Clean wound + fully vaccinated (≥ 3 doses, last < 5 yrs): No treatment needed', isHighlight: true),
            ProtocolBullet('Clean wound + last vaccination 5–10 yrs ago: TT booster only'),
            ProtocolBullet('Clean wound + last vaccination > 10 yrs or unknown: TT booster'),
            ProtocolBullet('Dirty/tetanus-prone wound + fully vaccinated (< 5 yrs): TIG alone'),
            ProtocolBullet('Dirty/tetanus-prone wound + incomplete/unknown vaccination: TT + TIG (at different sites)'),
            ProtocolBullet('⚠️ Tetanus-prone wounds: deep/puncture, contaminated with soil/faeces/saliva, devitalised tissue, animal bites, burns, frostbite', isWarning: true),
          ]),
        ],
        notes: [
          'Neonatal tetanus: TIG 500 IU IM; Metronidazole 7.5 mg/kg PO q8h × 7 days; Diazepam 0.1–0.3 mg/kg q2–4h IV/rectal; supportive ICU care.',
          'Tetanus is preventable — vaccination campaign priority in Ethiopia: 3-dose primary series (TT) in pregnant women (ANC visits) and children (EPI programme).',
        ],
      ),
      referralCriteria: [
        ProtocolBullet('Grade II or above tetanus → refer to hospital with ICU/HDU capability (mechanical ventilation required in Grade III–IV)', isWarning: true),
        ProtocolBullet('Neonatal tetanus → NICU referral immediately'),
        ProtocolBullet('Respiratory failure (laryngospasm, desaturation) → intubate + refer simultaneously'),
        ProtocolBullet('All primary health centres to give first dose of TIG + Metronidazole + Diazepam before transfer', isHighlight: true),
      ],
    ),
  ];
}

