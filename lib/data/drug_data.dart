import '../models/drug_model.dart';

/// Comprehensive National Essential Medicines List (EFDA / Ethiopian STG 2021-2024).
/// Provides an offline-first, high-precision drug database for Ethiopian healthcare.
class DrugData {
  DrugData._();

  static const List<Drug> all = [
    // ═══════════════════════════════════════════════════════════════════════════
    // ANTIMICROBIALS & ANTI-INFECTIVES
    // ═══════════════════════════════════════════════════════════════════════════
    Drug(
      id: 'amoxicillin',
      name: 'Amoxicillin',
      genericName: 'Amoxicillin trihydrate',
      category: 'Antimicrobial',
      brandNames: ['Amoxil', 'Novamox', 'Hiconcil', 'Moxacin', 'E-Mox'],
      facilityLevels: [
        FacilityLevel.healthPost,
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Penicillins', 'Beta-lactam antibiotics', 'Aminopenicillins'],
      allergyClasses: ['Penicillins', 'Beta-lactams'],
      isHighAlert: false,
      isAntibiotic: true,
      lookAlikeSoundAlike: ['Amoxicillin vs Ampicillin (confirm indication & route)'],
      interactions: [
        DrugInteraction(
          agent: 'Allopurinol',
          effect: 'Increased risk of non-allergic erythematous rash.',
          severity: 'Moderate',
          management: 'Monitor closely; discontinue if rash develops.',
        ),
        DrugInteraction(
          agent: 'Methotrexate',
          effect: 'Decreased renal clearance of methotrexate, increasing toxicity risk.',
          severity: 'High',
          management: 'Avoid combination where possible; monitor serial FBC and MTX levels.',
        ),
      ],
      antibioticInfo: AntibioticStewardshipInfo(
        awareCategory: AWaReCategory.access,
        culturesToCollect: ['Blood culture (if severe/septic)', 'Sputum C&S', 'Throat swab'],
        defaultReviewStopDays: '48–72 hours review; typical duration 5–7 days.',
        spectrumOfActivity: [
          'Streptococcus pneumoniae, S. pyogenes, Enterococcus faecalis',
          'Haemophilus influenzae, E. coli (non-beta-lactamase producing)',
          'Not effective against beta-lactamase producers or MRSA',
        ],
        stewardshipNotes:
            'Preferred narrow-spectrum empiric agent for non-severe CAP and acute otitis media in Ethiopian STG.',
      ),
      dosageForms: [
        DosageForm(
          form: 'Capsule / Tablet',
          strengths: ['250 mg', '500 mg', '1000 mg'],
          routes: [AdministrationRoute.oral],
          indications: ['Community-Acquired Pneumonia (CAP)', 'Acute Otitis Media', 'Streptococcal Pharyngitis', 'Uncomplicated UTI'],
          adultDosing: DosingInfo(dose: '500 mg to 1000 mg PO q8h', frequency: 'Three times daily (q8h)', duration: '5–7 days'),
          pediatricDosing: DosingInfo(
            dose: '40–90 mg/kg/day divided q8h or q12h (High dose: 80–90 mg/kg/day for severe otitis/pneumonia)',
            dosePerKg: '40–90 mg/kg/day',
            useWeightBased: true,
            frequency: 'q8h or q12h',
          ),
          renalDosing: RenalDosing(
            crclOver50: 'Standard dosing (no adjustment needed)',
            crcl10to50: '500 mg PO q12h',
            crclUnder10: '500 mg PO q24h',
            dialysisNotes: 'Dose after hemodialysis session',
          ),
          pregnancyInfo: PregnancyInfo(
            category: 'B',
            summary: 'Safe across all trimesters when indicated.',
            lactation: 'Compatible with breastfeeding.',
          ),
          contraindications: ['Documented anaphylaxis or severe beta-lactam hypersensitivity'],
          adverseEffects: ['Diarrhea', 'Nausea/vomiting', 'Morbilliform rash', 'Candidiasis superinfection'],
          clinicalPearls: [
            'Can be taken without regard to meals.',
            'High dose (80-90 mg/kg/day) overcomes penicillin-intermediate S. pneumoniae.',
          ],
        ),
        DosageForm(
          form: 'Oral Suspension',
          strengths: ['125 mg/5 mL', '250 mg/5 mL'],
          routes: [AdministrationRoute.oral],
          indications: ['Pediatric Community-Acquired Pneumonia', 'Acute Otitis Media in Children'],
          adultDosing: DosingInfo(dose: '500 mg PO q8h (use capsules if available)'),
          pediatricDosing: DosingInfo(
            dose: '45–90 mg/kg/day PO divided BID or TID × 5 days',
            dosePerKg: '45–90 mg/kg/day',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(
            crclOver50: '100% standard dose',
            crcl10to50: 'Extend dosing interval to q12h',
            crclUnder10: 'Extend interval to q24h',
          ),
          pregnancyInfo: PregnancyInfo(category: 'B', summary: 'Safe in pregnancy', lactation: 'Compatible'),
          contraindications: ['Penicillin allergy'],
          adverseEffects: ['Loose stools', 'Diaper rash'],
          clinicalPearls: ['Shake suspension well before measuring with syringe or dosing cup.'],
        ),
      ],
      localStockNote: 'Extensively available in Health Posts and Health Centres under EPSA basic kit.',
    ),

    Drug(
      id: 'amoxicillin_clavulanate',
      name: 'Amoxicillin-Clavulanic Acid',
      genericName: 'Co-amoxiclav',
      category: 'Antimicrobial',
      brandNames: ['Augmentin', 'Clavulin', 'Curam', 'Amoclan', 'Klamentin'],
      facilityLevels: [
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Aminopenicillin with Beta-lactamase inhibitor'],
      allergyClasses: ['Penicillins'],
      isHighAlert: false,
      isAntibiotic: true,
      interactions: [
        DrugInteraction(
          agent: 'Warfarin',
          effect: 'Prolongation of prothrombin time / INR elevation.',
          severity: 'Moderate',
          management: 'Monitor INR and signs of bleeding.',
        ),
      ],
      antibioticInfo: AntibioticStewardshipInfo(
        awareCategory: AWaReCategory.watch,
        culturesToCollect: ['Pus swab', 'Sputum C&S', 'Blood culture'],
        defaultReviewStopDays: '48–72 hours review; de-escalate to plain amoxicillin if sensitive.',
        spectrumOfActivity: [
          'Beta-lactamase-producing H. influenzae, Moraxella, S. aureus (MSSA)',
          'Gram-negative bacilli (Klebsiella, Proteus, E. coli)',
          'Oral anaerobes and Bacteroides fragilis',
        ],
        stewardshipNotes:
            'Reserve for suspected or proven beta-lactamase producers or human/animal bites. Avoid indiscriminate use for viral URTI.',
      ),
      dosageForms: [
        DosageForm(
          form: 'Oral Tablet',
          strengths: ['625 mg (500/125)', '1000 mg (875/125)'],
          routes: [AdministrationRoute.oral],
          indications: ['Animal or Human Bites', 'Severe Sinusitis', 'Aspiration Pneumonia (step-down)', 'Complicated UTI'],
          adultDosing: DosingInfo(dose: '625 mg PO q8h or 1000 mg (875/125) PO q12h', frequency: 'q8h or q12h', duration: '7–10 days'),
          pediatricDosing: DosingInfo(
            dose: '25–45 mg/kg/day (amoxicillin component) divided q12h; high-dose: 90 mg/kg/day',
            dosePerKg: '25–45 mg/kg/day',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(
            crclOver50: 'No dose adjustment',
            crcl10to50: '625 mg PO q12h (do not use 1000 mg tablet)',
            crclUnder10: '625 mg PO q24h',
          ),
          pregnancyInfo: PregnancyInfo(
            category: 'B',
            summary: 'Avoid in PPROM due to increased risk of neonatal necrotizing enterocolitis (NEC).',
            lactation: 'Compatible',
          ),
          contraindications: ['History of amoxicillin-clavulanate-associated jaundice or hepatic dysfunction'],
          adverseEffects: ['Diarrhea (clavulanate-mediated)', 'Nausea', 'Cholestatic jaundice (rare, delayed)'],
          clinicalPearls: [
            'Take with meals to minimise gastrointestinal intolerance and clavulanate nausea.',
            'CONTRAINDICATED in Preterm Premature Rupture of Membranes (PPROM) per Ethiopian STG.',
          ],
        ),
        DosageForm(
          form: 'Injection (IV)',
          strengths: ['1.2 g (1000/200 mg) vial'],
          routes: [AdministrationRoute.intravenous],
          indications: ['Severe Intra-abdominal Infection', 'Diabetic Foot Ulcer', 'Severe Aspiration Pneumonia'],
          adultDosing: DosingInfo(dose: '1.2 g IV q8h slowly over 3–4 minutes or infusion over 30 min'),
          pediatricDosing: DosingInfo(dose: '30 mg/kg IV q8h', dosePerKg: '30 mg/kg/dose', useWeightBased: true),
          renalDosing: RenalDosing(
            crclOver50: '1.2 g IV q8h',
            crcl10to50: '1.2 g initial then 600 mg IV q12h',
            crclUnder10: '1.2 g initial then 600 mg IV q24h',
          ),
          pregnancyInfo: PregnancyInfo(category: 'B', summary: 'Caution in PPROM', lactation: 'Compatible'),
          contraindications: ['Penicillin allergy', 'Previous co-amoxiclav jaundice'],
          adverseEffects: ['Phlebitis at injection site', 'Diarrhea', 'Anaphylaxis'],
          clinicalPearls: ['Reconstitute immediately before injection; solutions develop pink coloration if standing.'],
        ),
      ],
      localStockNote: 'Available in Primary Hospitals and above. Often stocked in health centre pharmacy store.',
    ),

    Drug(
      id: 'ceftriaxone',
      name: 'Ceftriaxone',
      genericName: 'Ceftriaxone sodium',
      category: 'Antimicrobial',
      brandNames: ['Rocephin', 'Ceftriax', 'Oframax', 'Triaxone', 'Mesporin'],
      facilityLevels: [
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Third-generation Cephalosporins'],
      allergyClasses: ['Cephalosporins', 'Penicillins (cross-allergy 3–5%)'],
      isHighAlert: false,
      isAntibiotic: true,
      interactions: [
        DrugInteraction(
          agent: 'Calcium-containing IV solutions (Ringer\'s Lactate, Hartmann\'s)',
          effect: 'Fatal calcium-ceftriaxone precipitate in lungs and kidneys (especially neonates).',
          severity: 'Severe',
          management: 'CONTRAINDICATED in neonates ≤28 days. In older patients, flush line thoroughly or use separate lines.',
        ),
        DrugInteraction(
          agent: 'Warfarin',
          effect: 'Increased bleeding and elevated INR due to gut flora suppression.',
          severity: 'Moderate',
          management: 'Monitor INR on day 3-5 of therapy.',
        ),
      ],
      antibioticInfo: AntibioticStewardshipInfo(
        awareCategory: AWaReCategory.watch,
        culturesToCollect: ['Blood cultures x2 prior to first dose', 'CSF analysis (if meningitis)', 'Urine C&S'],
        defaultReviewStopDays: '48–72 hours formal review; de-escalate once pathogen and sensitivities known.',
        spectrumOfActivity: [
          'Neisseria meningitidis, Streptococcus pneumoniae, H. influenzae',
          'Enterobacteriaceae (E. coli, Klebsiella, Proteus, Salmonella typhi)',
          'NO activity against Pseudomonas aeruginosa, Listeria, Enterococcus, or MRSA',
        ],
        stewardshipNotes:
            'Critical Watch antibiotic. Do not use for simple surgical prophylaxis or unconfirmed mild infections.',
      ),
      dosageForms: [
        DosageForm(
          form: 'Powder for Injection (IV/IM)',
          strengths: ['500 mg', '1 g', '2 g'],
          routes: [AdministrationRoute.intravenous, AdministrationRoute.intramuscular],
          indications: ['Bacterial Meningitis', 'Severe Sepsis', 'Severe CAP', 'Typhoid Fever', 'Pyelonephritis', 'Gonorrhea'],
          adultDosing: DosingInfo(
            dose: '1 g to 2 g IV/IM OD (Meningitis: 2 g IV q12h; Gonorrhea: 500 mg IM stat)',
            frequency: 'Once daily (q12h in meningitis)',
            duration: '7–14 days',
          ),
          pediatricDosing: DosingInfo(
            dose: '50–100 mg/kg/day IV/IM OD (Meningitis: 100 mg/kg/day divided q12h; Max 4 g/day)',
            dosePerKg: '50–100 mg/kg/day',
            maxDose: '4000 mg/day',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(
            crclOver50: 'No dose adjustment required (dual biliary/renal clearance)',
            crcl10to50: 'No dose adjustment required',
            crclUnder10: 'Maximum 2 g/day in severe combined renal and hepatic failure',
          ),
          pregnancyInfo: PregnancyInfo(
            category: 'B',
            summary: 'Safe across all trimesters; preferred for severe maternal sepsis.',
            lactation: 'Compatible with breastfeeding.',
          ),
          contraindications: [
            'Hyperbilirubinemic neonates (displaces bilirubin from albumin)',
            'Concurrent IV calcium in neonates ≤28 days',
          ],
          adverseEffects: ['Biliary sludging (reversible pseudolithiasis)', 'Diarrhea / C. difficile', 'Phlebitis', 'Eosinophilia'],
          clinicalPearls: [
            'For IM injection: dissolve in 1% Lidocaine to reduce intense pain.',
            'Does NOT cover Listeria monocytogenes (add Ampicillin for neonates and adults >50 y with meningitis).',
          ],
        ),
      ],
      localStockNote: 'Widely stocked in primary and general hospitals across Ethiopia. Essential reserve medicine.',
    ),

    Drug(
      id: 'gentamicin',
      name: 'Gentamicin',
      genericName: 'Gentamicin sulfate',
      category: 'Antimicrobial',
      brandNames: ['Garamycin', 'Genticyn', 'Cidomycin', 'G-Mycin'],
      facilityLevels: [
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Aminoglycosides', 'Bactericidal antibiotics'],
      allergyClasses: ['Aminoglycosides'],
      isHighAlert: true,
      isAntibiotic: true,
      lasaNote: 'LASA: Gentamicin vs Amikacin. Confirm aminoglycoside and mg/kg calculation before administration.',
      interactions: [
        DrugInteraction(
          agent: 'Furosemide / Loop Diuretics',
          effect: 'Additive ototoxicity and permanent cochleovestibular damage.',
          severity: 'High',
          management: 'Avoid concurrent use; keep patient well hydrated; monitor hearing and renal function.',
        ),
        DrugInteraction(
          agent: 'Vancomycin / NSAIDs',
          effect: 'Additive nephrotoxicity; acute tubular necrosis risk.',
          severity: 'High',
          management: 'Monitor serial serum creatinine every 48–72 hours.',
        ),
      ],
      antibioticInfo: AntibioticStewardshipInfo(
        awareCategory: AWaReCategory.access,
        culturesToCollect: ['Blood culture', 'Urine C&S', 'CSF (neonates)'],
        defaultReviewStopDays: 'Limit to 3–5 days maximum to prevent cumulative ototoxicity and nephrotoxicity.',
        spectrumOfActivity: [
          'Aerobic Gram-negative bacilli (E. coli, Klebsiella, Proteus, Pseudomonas)',
          'Synergy with Ampicillin/Penicillin against Enterococci and Streptococci',
        ],
        stewardshipNotes:
            'Critical first-line Access antibiotic in neonatal sepsis and pelvic inflammatory disease regimens.',
      ),
      dosageForms: [
        DosageForm(
          form: 'Injection (IV/IM)',
          strengths: ['20 mg/2 mL', '80 mg/2 mL'],
          routes: [AdministrationRoute.intravenous, AdministrationRoute.intramuscular],
          indications: ['Neonatal Sepsis (with Ampicillin)', 'Severe Pelvic Inflammatory Disease', 'Urosepsis', 'Endocarditis synergy'],
          adultDosing: DosingInfo(
            dose: '5–7 mg/kg IV once daily (once-daily extended interval nomogram) or 1.5 mg/kg q8h',
            dosePerKg: '5–7 mg/kg/day',
            useWeightBased: true,
          ),
          pediatricDosing: DosingInfo(
            dose: 'Neonates: 4–5 mg/kg IV/IM q24h–36h (based on gestational age); Children: 7.5 mg/kg/day divided q8h or single daily 5–7.5 mg/kg',
            dosePerKg: '5–7.5 mg/kg/day',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(
            crclOver50: '5 mg/kg IV q24h',
            crcl10to50: 'Extend dosing interval: q36h–48h or dose per trough levels',
            crclUnder10: 'Give initial loading dose then monitor levels before re-dosing',
          ),
          pregnancyInfo: PregnancyInfo(
            category: 'D',
            summary: 'Ototoxic risk to fetus. Reserve for severe life-threatening maternal sepsis with no alternative.',
            lactation: 'Compatible (poor oral absorption by infant).',
          ),
          contraindications: ['Myasthenia gravis', 'Pre-existing severe vestibular/cochlear damage'],
          adverseEffects: ['Nephrotoxicity (non-oliguric ATN)', 'Ototoxicity (vestibular ataxia, sensorineural deafness)', 'Neuromuscular block'],
          clinicalPearls: [
            'Infuse IV over at least 30 minutes to prevent acute neuromuscular blockade.',
            'Once-daily dosing has lower nephrotoxicity and equal efficacy compared to TID dosing.',
          ],
          isHighAlert: true,
        ),
      ],
      localStockNote: 'Standard component of the Ethiopian Essential Health Package for health centers and hospitals.',
    ),

    Drug(
      id: 'metronidazole',
      name: 'Metronidazole',
      genericName: 'Metronidazole',
      category: 'Antimicrobial',
      brandNames: ['Flagyl', 'Metrozole', 'Trichozole', 'Metron'],
      facilityLevels: [
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Nitroimidazoles', 'Antiprotozoal', 'Antianaerobic'],
      isHighAlert: false,
      isAntibiotic: true,
      interactions: [
        DrugInteraction(
          agent: 'Alcohol / Ethanol',
          effect: 'Disulfiram-like reaction (flushing, throbbing headache, vomiting, tachycardia).',
          severity: 'High',
          management: 'Advise patient to completely avoid alcohol during therapy and for 48 hours after completion.',
        ),
        DrugInteraction(
          agent: 'Warfarin',
          effect: 'Marked increase in INR and bleeding risk via CYP2C9 inhibition.',
          severity: 'High',
          management: 'Reduce warfarin dose by 30–50% and monitor serial INR.',
        ),
      ],
      antibioticInfo: AntibioticStewardshipInfo(
        awareCategory: AWaReCategory.access,
        culturesToCollect: ['Pus aspirate for anaerobic culture', 'Stool microscopy'],
        defaultReviewStopDays: 'Review at 5–7 days; discontinue once anaerobic source controlled.',
        spectrumOfActivity: [
          'Bacteroides fragilis, Clostridioides difficile, oral anaerobes',
          'Entamoeba histolytica, Giardia lamblia, Trichomonas vaginalis',
        ],
        stewardshipNotes: 'Unrivaled oral bioavailability (~100%). Switch from IV to PO as soon as patient tolerates oral fluids.',
      ),
      dosageForms: [
        DosageForm(
          form: 'Oral Tablet',
          strengths: ['250 mg', '400 mg', '500 mg'],
          routes: [AdministrationRoute.oral],
          indications: ['Amoebiasis', 'Giardiasis', 'Bacterial Vaginosis', 'Trichomoniasis', 'Anaerobic Infections (step-down)'],
          adultDosing: DosingInfo(dose: '500 mg PO TID or 400 mg PO TID × 5–7 days; Amoebiasis: 750 mg PO TID × 7–10 days'),
          pediatricDosing: DosingInfo(dose: '30–40 mg/kg/day PO divided TID', dosePerKg: '30–40 mg/kg/day', useWeightBased: true),
          renalDosing: RenalDosing(crclOver50: '100% dose', crcl10to50: '100% dose', crclUnder10: '50% dose or 500 mg q12h'),
          pregnancyInfo: PregnancyInfo(
            category: 'B',
            summary: 'Avoid high-dose single regimen in 1st trimester; standard courses safe when indicated.',
            lactation: 'Caution; withhold breastfeeding for 12–24 h after large single dose.',
          ),
          contraindications: ['First trimester pregnancy in trichomoniasis (relative)', 'Concurrent disulfiram'],
          adverseEffects: ['Metallic taste', 'Darkened/reddish-brown urine', 'Nausea', 'Peripheral neuropathy (prolonged use)'],
          clinicalPearls: [
            'Counsel patients about metallic taste and darkening of urine to prevent non-adherence.',
            'Partner treatment required for Trichomonas vaginalis to prevent re-infection.',
          ],
        ),
        DosageForm(
          form: 'Infusion (IV)',
          strengths: ['500 mg / 100 mL'],
          routes: [AdministrationRoute.intravenous],
          indications: ['Peritonitis', 'Intra-abdominal Sepsis', 'Severe PID', 'Brain Abscess', 'Aspiration Pneumonia'],
          adultDosing: DosingInfo(dose: '500 mg IV q8h infused over 30–60 minutes'),
          pediatricDosing: DosingInfo(dose: '7.5–10 mg/kg IV q8h', dosePerKg: '22.5–30 mg/kg/day', useWeightBased: true),
          renalDosing: RenalDosing(crclOver50: '500 mg q8h', crcl10to50: '500 mg q8h', crclUnder10: '500 mg q12h'),
          pregnancyInfo: PregnancyInfo(category: 'B', summary: 'Safe for severe sepsis', lactation: 'Caution'),
          contraindications: ['Nitroimidazole allergy'],
          adverseEffects: ['Phlebitis', 'Disulfiram reaction with ethanol-containing elixirs'],
          clinicalPearls: ['Switch to oral tablets as soon as gastrointestinal motility returns.'],
        ),
      ],
      localStockNote: 'Readily available across all levels of Ethiopian healthcare.',
    ),

    Drug(
      id: 'artemether_lumefantrine',
      name: 'Artemether + Lumefantrine',
      genericName: 'Artemether / Lumefantrine',
      category: 'Antimalarial',
      brandNames: ['Coartem', 'Lonart', 'Artefan', 'Lumart', 'Riamet'],
      facilityLevels: [
        FacilityLevel.healthPost,
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Artemisinin-based combination therapies (ACT)'],
      isHighAlert: false,
      isAntibiotic: false,
      interactions: [
        DrugInteraction(
          agent: 'Grapefruit juice / CYP3A4 inhibitors',
          effect: 'Increased lumefantrine concentrations and prolonged QT interval.',
          severity: 'Moderate',
          management: 'Advise standard diet; avoid CYP3A4 inhibitors during therapy.',
        ),
      ],
      dosageForms: [
        DosageForm(
          form: 'Oral Tablet',
          strengths: ['20/120 mg (artemether/lumefantrine)'],
          routes: [AdministrationRoute.oral],
          indications: ['Uncomplicated Plasmodium falciparum Malaria', 'Uncomplicated Mixed Malaria'],
          adultDosing: DosingInfo(
            dose: '4 tablets stat, 4 tablets at 8 hours, then 4 tablets BID on days 2 and 3 (Total 24 tablets over 60 h)',
            frequency: '6-dose regimen over 3 days',
            duration: '3 days (6 doses total)',
          ),
          pediatricDosing: DosingInfo(
            dose: 'Weight-banded dosing: 5–14 kg: 1 tab BID × 3 d; 15–24 kg: 2 tabs BID × 3 d; 25–34 kg: 3 tabs BID × 3 d; ≥35 kg: 4 tabs BID × 3 d',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(
            crclOver50: 'No dose adjustment',
            crcl10to50: 'No dose adjustment',
            crclUnder10: 'Use with caution; clinical monitoring',
          ),
          pregnancyInfo: PregnancyInfo(
            category: 'C',
            summary: 'First-line for uncomplicated malaria in 2nd and 3rd trimesters. In 1st trimester, oral quinine is preferred unless ACT only option.',
            lactation: 'Compatible with breastfeeding.',
          ),
          contraindications: ['Severe malaria (use IV Artesunate)', 'History of congenital QT prolongation'],
          adverseEffects: ['Headache', 'Dizziness', 'Palpitations', 'Abdominal pain'],
          clinicalPearls: [
            'MUST be taken with fatty food or milk — fatty meal increases lumefantrine absorption by up to 16-fold.',
            'If vomiting occurs within 1 hour, repeat the full dose.',
          ],
        ),
      ],
      localStockNote: 'Provided free of charge in Ethiopian public health facilities under National Malaria Control Program.',
    ),

    Drug(
      id: 'artesunate',
      name: 'Artesunate',
      genericName: 'Artesunate powder for injection',
      category: 'Antimalarial',
      brandNames: ['Artesun', 'Larinate', 'Falcinil'],
      facilityLevels: [
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Water-soluble Artemisinin Derivative'],
      isHighAlert: true,
      isAntibiotic: false,
      interactions: [],
      dosageForms: [
        DosageForm(
          form: 'Injection (IV/IM)',
          strengths: ['60 mg vial', '120 mg vial'],
          routes: [AdministrationRoute.intravenous, AdministrationRoute.intramuscular],
          indications: ['Severe P. falciparum Malaria', 'Cerebral Malaria', 'Severe Malaria in Pregnancy'],
          adultDosing: DosingInfo(
            dose: '2.4 mg/kg IV at 0, 12, and 24 hours, then once daily until patient can tolerate oral ACT (minimum 3 doses)',
            dosePerKg: '2.4 mg/kg/dose',
            useWeightBased: true,
          ),
          pediatricDosing: DosingInfo(
            dose: 'Children < 20 kg: 3.0 mg/kg/dose IV/IM at 0, 12, 24 h then daily; Children ≥ 20 kg: 2.4 mg/kg/dose',
            dosePerKg: '<20 kg: 3.0 mg/kg; ≥20 kg: 2.4 mg/kg',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(
            crclOver50: 'No dose adjustment required',
            crcl10to50: 'No dose adjustment required',
            crclUnder10: 'No dose adjustment required',
          ),
          pregnancyInfo: PregnancyInfo(
            category: 'C',
            summary: 'First-line lifesaving therapy for severe malaria across ALL trimesters of pregnancy per WHO & Ethiopian guidelines.',
            lactation: 'Compatible with breastfeeding.',
          ),
          contraindications: ['Known hypersensitivity to artemisinins'],
          adverseEffects: ['Delayed post-artesunate hemolytic anemia (monitor Hb at day 7–14)', 'Hypoglycemia', 'Transient dizziness'],
          clinicalPearls: [
            'Reconstitute with 5% sodium bicarbonate first, then dilute with normal saline before injection.',
            'Significantly reduces mortality compared to IV Quinine (SEAQUAMAT and AQUAMAT trials).',
          ],
          isHighAlert: true,
        ),
      ],
      localStockNote: 'Stocked in health centers and hospitals as life-saving anti-malarial emergency therapy.',
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // ANALGESICS, ANTIPYRETICS & ANTI-INFLAMMATORY
    // ═══════════════════════════════════════════════════════════════════════════
    Drug(
      id: 'paracetamol',
      name: 'Paracetamol',
      genericName: 'Acetaminophen',
      category: 'Analgesic & Antipyretic',
      brandNames: ['Panadol', 'Calpol', 'Tylenol', 'Para', 'Perfalgan'],
      facilityLevels: [
        FacilityLevel.healthPost,
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Non-opioid Analgesics', 'Antipyretics'],
      isHighAlert: false,
      isAntibiotic: false,
      interactions: [
        DrugInteraction(
          agent: 'Warfarin',
          effect: 'Chronic regular high doses (>2 g/day) may potentiate warfarin anticoagulation.',
          severity: 'Moderate',
          management: 'Monitor INR if taking high daily doses for >4 consecutive days.',
        ),
      ],
      dosageForms: [
        DosageForm(
          form: 'Oral Tablet',
          strengths: ['500 mg'],
          routes: [AdministrationRoute.oral],
          indications: ['Mild to Moderate Pain', 'Fever', 'Osteoarthritis', 'Tension Headache'],
          adultDosing: DosingInfo(dose: '500 mg to 1000 mg PO q4–6h PRN (Maximum 4000 mg/24h)', maxDose: '4000 mg/day'),
          pediatricDosing: DosingInfo(
            dose: '10–15 mg/kg/dose PO q4–6h PRN (Maximum 60 mg/kg/day or 5 doses/24h)',
            dosePerKg: '10–15 mg/kg/dose',
            maxDose: '60 mg/kg/day',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(
            crclOver50: 'q4–6h PRN (max 4 g/day)',
            crcl10to50: 'Extend interval to q6h',
            crclUnder10: 'Extend interval to q8h (max 2 g/day)',
          ),
          hepaticDosing: HepaticDosing(
            mildImpairment: 'Standard doses; caution with chronic use',
            moderateImpairment: 'Maximum 2 g/day',
            severeImpairment: 'Avoid or maximum 1-2 g/day with close monitoring',
            notes: 'Hepatotoxicity exacerbated by chronic malnutrition and alcoholism.',
          ),
          pregnancyInfo: PregnancyInfo(
            category: 'B',
            summary: 'Analgesic and antipyretic of choice in all trimesters of pregnancy.',
            lactation: 'Compatible with breastfeeding.',
          ),
          contraindications: ['Severe acute hepatic impairment', 'Severe acute active hepatitis'],
          adverseEffects: ['Hepatotoxicity in overdose', 'Hypersensitivity rash (rare)'],
          clinicalPearls: [
            'Antidote for overdose is N-Acetylcysteine (effective within 8–24 hours).',
            'Always check combination cough/cold medications to prevent accidental paracetamol overdose.',
          ],
        ),
        DosageForm(
          form: 'Oral Syrup / Suspension',
          strengths: ['120 mg/5 mL', '250 mg/5 mL'],
          routes: [AdministrationRoute.oral],
          indications: ['Pediatric Fever', 'Post-vaccination Fever', 'Mild Pediatric Pain'],
          adultDosing: DosingInfo(dose: 'Use tablets for adults'),
          pediatricDosing: DosingInfo(
            dose: '10–15 mg/kg/dose PO q4–6h PRN; maximum 60 mg/kg/day',
            dosePerKg: '10–15 mg/kg/dose',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(crclOver50: '100% dose', crcl10to50: 'q6h', crclUnder10: 'q8h'),
          pregnancyInfo: PregnancyInfo(category: 'B', summary: 'Safe', lactation: 'Compatible'),
          contraindications: ['Hepatic failure'],
          adverseEffects: ['GI upset'],
          clinicalPearls: ['Ensure parents use a calibrated oral measuring syringe, not a household tea spoon.'],
        ),
      ],
      localStockNote: 'Universally available across all Ethiopian health facilities.',
    ),

    Drug(
      id: 'ibuprofen',
      name: 'Ibuprofen',
      genericName: 'Ibuprofen',
      category: 'Analgesic & NSAID',
      brandNames: ['Brufen', 'Advil', 'Motrin', 'Nurofen', 'Fenbid'],
      facilityLevels: [
        FacilityLevel.healthPost,
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['NSAIDs', 'Non-selective COX Inhibitors'],
      allergyClasses: ['NSAIDs', 'Aspirin'],
      isHighAlert: false,
      isAntibiotic: false,
      interactions: [
        DrugInteraction(
          agent: 'ACE Inhibitors / ARBs',
          effect: 'Risk of acute kidney injury and reduced antihypertensive effect.',
          severity: 'High',
          management: 'Avoid in elderly or hypovolemic patients; monitor creatinine.',
        ),
        DrugInteraction(
          agent: 'Oral Anticoagulants (Warfarin, Heparin)',
          effect: 'Increased gastrointestinal ulceration and major bleeding risk.',
          severity: 'High',
          management: 'Avoid combination; use Paracetamol for analgesia.',
        ),
      ],
      dosageForms: [
        DosageForm(
          form: 'Oral Tablet',
          strengths: ['200 mg', '400 mg'],
          routes: [AdministrationRoute.oral],
          indications: ['Musculoskeletal Pain', 'Dysmenorrhea', 'Inflammatory Arthritis', 'Dental Pain'],
          adultDosing: DosingInfo(dose: '400 mg PO q6–8h with or after meals (Max 2400 mg/day)', maxDose: '2400 mg/day'),
          pediatricDosing: DosingInfo(
            dose: '5–10 mg/kg/dose PO q6–8h (Max 40 mg/kg/day; do not use in infants < 3 months)',
            dosePerKg: '5–10 mg/kg/dose',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(
            crclOver50: 'Use lowest effective dose',
            crcl10to50: 'Avoid or reduce dose; monitor renal function',
            crclUnder10: 'CONTRAINDICATED in severe renal impairment',
          ),
          pregnancyInfo: PregnancyInfo(
            category: 'D',
            summary: 'Avoid in 3rd trimester (premature closure of ductus arteriosus and oligohydramnios).',
            lactation: 'Compatible (minimal transfer to breast milk).',
          ),
          contraindications: [
            'Active peptic ulcer disease or GI bleeding',
            'Third trimester of pregnancy',
            'Severe heart failure or severe renal failure',
          ],
          adverseEffects: ['Dyspepsia', 'GI bleeding', 'Fluid retention', 'Bronchospasm in aspirin-sensitive asthma'],
          clinicalPearls: [
            'Always administer with or immediately after food.',
            'Co-prescribe Omeprazole in patients aged >60 years or with history of peptic ulcer.',
          ],
        ),
      ],
      localStockNote: 'Widely available in all health facilities.',
    ),

    Drug(
      id: 'morphine',
      name: 'Morphine',
      genericName: 'Morphine sulfate',
      category: 'Analgesic & Opioid',
      brandNames: ['MST Continus', 'Sevredol', 'Oramorph', 'Morphine'],
      facilityLevels: [
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Opioid Analgesics', 'Controlled Substances (Schedule II)'],
      allergyClasses: ['Opioids'],
      isHighAlert: true,
      isAntibiotic: false,
      interactions: [
        DrugInteraction(
          agent: 'Benzodiazepines / Sedatives',
          effect: 'Profound sedation, respiratory depression, coma, and death.',
          severity: 'Severe',
          management: 'Avoid concurrent use unless strictly monitored in ICU/palliative setting.',
        ),
      ],
      dosageForms: [
        DosageForm(
          form: 'Injection (IV/IM/SC)',
          strengths: ['10 mg/mL ampoule'],
          routes: [AdministrationRoute.intravenous, AdministrationRoute.intramuscular, AdministrationRoute.subcutaneous],
          indications: ['Severe Acute Trauma Pain', 'Myocardial Infarction', 'Post-operative Pain', 'Acute Pulmonary Edema'],
          adultDosing: DosingInfo(
            dose: '2.5–5 mg IV slowly q3–4h PRN titrated to pain, or 5–10 mg IM/SC q4h',
            monitoring: 'Respiratory rate, sedation score, blood pressure',
          ),
          pediatricDosing: DosingInfo(
            dose: '0.05–0.1 mg/kg IV slowly over 5 minutes q4h PRN',
            dosePerKg: '0.05–0.1 mg/kg/dose',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(
            crclOver50: '100% standard dose',
            crcl10to50: '75% dose; extend interval to q6h',
            crclUnder10: '50% dose; active metabolite accumulation risk',
          ),
          pregnancyInfo: PregnancyInfo(
            category: 'C',
            summary: 'Risk of neonatal respiratory depression if given close to delivery; neonatal withdrawal with chronic use.',
            lactation: 'Compatible in short term; monitor infant for drowsiness.',
          ),
          contraindications: ['Severe respiratory depression', 'Acute asthma attack', 'Raised intracranial pressure'],
          adverseEffects: ['Respiratory depression', 'Constipation', 'Nausea/vomiting', 'Hypotension', 'Pruritus'],
          clinicalPearls: [
            'Have Naloxone (0.4 mg IV) immediately available for emergency reversal of respiratory depression.',
            'Always prescribe a stimulant laxative (e.g. Bisacodyl/Senna) when starting round-the-clock opioid therapy.',
          ],
          isHighAlert: true,
        ),
      ],
      localStockNote: 'Locked controlled substance store in hospitals; requires duplicate narcotic prescription.',
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // CARDIOVASCULAR & RENAL
    // ═══════════════════════════════════════════════════════════════════════════
    Drug(
      id: 'enalapril',
      name: 'Enalapril',
      genericName: 'Enalapril maleate',
      category: 'Cardiovascular',
      brandNames: ['Renitec', 'Vasotec', 'Envas', 'Enalapril'],
      facilityLevels: [
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['ACE Inhibitors', 'Antihypertensives'],
      isHighAlert: false,
      isAntibiotic: false,
      interactions: [
        DrugInteraction(
          agent: 'Potassium-sparing Diuretics / K+ Supplements',
          effect: 'Dangerous hyperkalemia.',
          severity: 'High',
          management: 'Monitor serum potassium closely; avoid potassium supplements.',
        ),
      ],
      dosageForms: [
        DosageForm(
          form: 'Oral Tablet',
          strengths: ['2.5 mg', '5 mg', '10 mg', '20 mg'],
          routes: [AdministrationRoute.oral],
          indications: ['Essential Hypertension', 'Heart Failure (HFrEF)', 'Diabetic Nephropathy / Proteinuria'],
          adultDosing: DosingInfo(dose: 'Initial: 5 mg PO OD (2.5 mg if on diuretic or elderly); Titrate to 10–20 mg PO OD or BID (Max 40 mg/day)'),
          pediatricDosing: DosingInfo(dose: '0.1 mg/kg/day PO OD; titrate up to 0.5 mg/kg/day', useWeightBased: true),
          renalDosing: RenalDosing(
            crclOver50: 'Initial 5 mg/day',
            crcl10to50: 'Initial 2.5 mg/day; titrate slowly',
            crclUnder10: 'Initial 2.5 mg on dialysis days',
          ),
          pregnancyInfo: PregnancyInfo(
            category: 'D',
            summary: 'STRICTLY CONTRAINDICATED in pregnancy (teratogenic, oligohydramnios, neonatal renal failure).',
            lactation: 'Compatible with breastfeeding.',
          ),
          contraindications: ['Pregnancy (all trimesters)', 'History of ACE inhibitor-induced angioedema', 'Bilateral renal artery stenosis'],
          adverseEffects: ['Dry persistent cough (bradykinin-mediated)', 'Hyperkalemia', 'First-dose hypotension', 'Angioedema'],
          clinicalPearls: [
            'Re-check serum potassium and creatinine within 1–2 weeks of initiation.',
            'An elevation of serum creatinine up to 30% from baseline is acceptable and hemodynamically expected.',
          ],
        ),
      ],
      localStockNote: 'First-line antihypertensive in Ethiopian national non-communicable disease (NCD) program.',
    ),

    Drug(
      id: 'amlodipine',
      name: 'Amlodipine',
      genericName: 'Amlodipine besylate',
      category: 'Cardiovascular',
      brandNames: ['Norvasc', 'Amlo', 'Amlopin', 'Stamlo'],
      facilityLevels: [
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Dihydropyridine Calcium Channel Blockers'],
      isHighAlert: false,
      isAntibiotic: false,
      dosageForms: [
        DosageForm(
          form: 'Oral Tablet',
          strengths: ['5 mg', '10 mg'],
          routes: [AdministrationRoute.oral],
          indications: ['Hypertension', 'Chronic Stable Angina', 'Vasospastic Angina'],
          adultDosing: DosingInfo(dose: '5 mg PO OD; may increase after 1–2 weeks to 10 mg PO OD'),
          pediatricDosing: DosingInfo(dose: '0.05–0.2 mg/kg PO OD; Max 5 mg/day', useWeightBased: true),
          renalDosing: RenalDosing(crclOver50: '5 mg OD', crcl10to50: '5 mg OD', crclUnder10: '5 mg OD (no renal adjustment)'),
          pregnancyInfo: PregnancyInfo(category: 'C', summary: 'Use if other agents (Methyldopa, Labetalol, Nifedipine) unavailable.', lactation: 'Compatible'),
          contraindications: ['Severe hypotension', 'Cardiogenic shock', 'Severe aortic stenosis'],
          adverseEffects: ['Peripheral ankle edema', 'Flushing', 'Headache', 'Palpitations', 'Gingival hyperplasia'],
          clinicalPearls: [
            'Peripheral edema is caused by precapillary vasodilation, NOT fluid overload (do not add furosemide for pure amlodipine edema).',
            'Excellent 24-hour BP control due to long half-life (35–50 hours).',
          ],
        ),
      ],
      localStockNote: 'Extensively available in Ethiopian NCD clinics and public pharmacies.',
    ),

    Drug(
      id: 'furosemide',
      name: 'Furosemide',
      genericName: 'Furosemide',
      category: 'Cardiovascular & Diuretic',
      brandNames: ['Lasix', 'Frusid', 'Furocot', 'Salix'],
      facilityLevels: [
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Loop Diuretics'],
      isHighAlert: false,
      isAntibiotic: false,
      dosageForms: [
        DosageForm(
          form: 'Oral Tablet',
          strengths: ['40 mg'],
          routes: [AdministrationRoute.oral],
          indications: ['Congestive Heart Failure Edema', 'Acute Pulmonary Edema', 'Chronic Kidney Disease Edema', 'Cirrhotic Ascites'],
          adultDosing: DosingInfo(dose: '20–80 mg PO OD in the morning; titrate to response up to 160 mg/day'),
          pediatricDosing: DosingInfo(dose: '1–2 mg/kg PO OD or BID (Max 6 mg/kg/day)', useWeightBased: true),
          renalDosing: RenalDosing(
            crclOver50: 'Standard dosing',
            crcl10to50: 'May require higher doses (80–160 mg) due to reduced tubular delivery',
            crclUnder10: 'High doses (160–250 mg) for residual volume control',
          ),
          pregnancyInfo: PregnancyInfo(category: 'C', summary: 'Use only for maternal volume overload / pulmonary edema.', lactation: 'Compatible'),
          contraindications: ['Anuria resistant to test dose', 'Severe hypovolemia / dehydration', 'Severe hypokalemia'],
          adverseEffects: ['Hypokalemia', 'Hyponatremia', 'Hypovolemia / dehydration', 'Hyperuricemia', 'Ototoxicity (rapid high-dose IV)'],
          clinicalPearls: [
            'Advise patients to take morning dose to avoid nighttime nocturia.',
            'Monitor serial potassium and magnesium; co-prescribe oral potassium or spironolactone if hypokalemia develops.',
          ],
        ),
        DosageForm(
          form: 'Injection (IV/IM)',
          strengths: ['20 mg / 2 mL ampoule'],
          routes: [AdministrationRoute.intravenous, AdministrationRoute.intramuscular],
          indications: ['Acute Pulmonary Edema', 'Severe Congestive Heart Failure Exacerbation', 'Oliguric AKI challenge'],
          adultDosing: DosingInfo(dose: '40–80 mg IV bolus slowly over 2 minutes; repeat in 1 hour if urine output inadequate'),
          pediatricDosing: DosingInfo(dose: '1 mg/kg IV slowly (Max 2 mg/kg/dose)', useWeightBased: true),
          renalDosing: RenalDosing(crclOver50: '40 mg IV', crcl10to50: '80 mg IV', crclUnder10: '100–250 mg IV slow infusion'),
          pregnancyInfo: PregnancyInfo(category: 'C', summary: 'Emergency use only', lactation: 'Compatible'),
          contraindications: ['Hypovolemic shock', 'Severe electrolyte depletion'],
          adverseEffects: ['Acute hypotension', 'Profound diuresis', 'Transient tinnitus'],
          clinicalPearls: ['Do not exceed 4 mg/min IV push rate to prevent ototoxicity.'],
        ),
      ],
      localStockNote: 'Standard emergency medicine in all health centres and hospital emergency departments.',
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // EMERGENCY, RESUSCITATION & CRITICAL CARE
    // ═══════════════════════════════════════════════════════════════════════════
    Drug(
      id: 'epinephrine',
      name: 'Epinephrine',
      genericName: 'Adrenaline',
      category: 'Emergency & Resuscitation',
      brandNames: ['Adrenaline', 'EpiPen', 'Adrenaclick'],
      facilityLevels: [
        FacilityLevel.healthPost,
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Sympathomimetics', 'Alpha & Beta Adrenergic Agonists'],
      isHighAlert: true,
      isAntibiotic: false,
      dosageForms: [
        DosageForm(
          form: 'Injection (1:1,000 & 1:10,000)',
          strengths: ['1 mg/mL (1:1,000) ampoule'],
          routes: [AdministrationRoute.intramuscular, AdministrationRoute.intravenous, AdministrationRoute.subcutaneous],
          indications: ['Anaphylaxis', 'Cardiac Arrest', 'Severe Croup (nebulized)', 'Severe Refractory Asthma'],
          adultDosing: DosingInfo(
            dose: 'Anaphylaxis: 0.5 mg (0.5 mL of 1:1,000) IM into anterolateral thigh; repeat every 5–15 min. Cardiac arrest: 1 mg (1:10,000) IV q3–5 min.',
            monitoring: 'Continuous ECG, BP, pulse oximetry',
          ),
          pediatricDosing: DosingInfo(
            dose: 'Anaphylaxis: 0.01 mg/kg (0.01 mL/kg of 1:1,000) IM anterolateral thigh (Max 0.5 mg); Croup: 0.5 mL/kg 1:1,000 nebulized (Max 5 mL)',
            dosePerKg: '0.01 mg/kg IM',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(crclOver50: '100% dose', crcl10to50: '100% dose', crclUnder10: '100% dose (titrate to vital signs)'),
          pregnancyInfo: PregnancyInfo(
            category: 'C',
            summary: 'Emergency life-saving drug in maternal anaphylaxis and arrest; maternal resuscitation takes top priority.',
            lactation: 'Compatible (destroyed in infant gut).',
          ),
          contraindications: ['No absolute contraindications in cardiac arrest or anaphylaxis'],
          adverseEffects: ['Tachycardia', 'Hypertension', 'Ventricular arrhythmias', 'Anxiety', 'Tremor', 'Myocardial ischemia'],
          clinicalPearls: [
            'NEVER give undiluted 1:1,000 IV in a patient with a pulse — risk of fatal ventricular fibrillation and intracranial hemorrhage!',
            'Anterolateral thigh IM gives significantly faster and higher peak plasma levels than deltoid or gluteal injection.',
          ],
          isHighAlert: true,
        ),
      ],
      localStockNote: 'Essential emergency kit item required in all health facilities and delivery rooms.',
    ),

    Drug(
      id: 'magnesium_sulfate',
      name: 'Magnesium Sulfate',
      genericName: 'Magnesium sulfate heptahydrate',
      category: 'Emergency & OB/GYN',
      brandNames: ['MgSO4 Injection'],
      facilityLevels: [
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Anticonvulsants', 'Mineral Supplements', 'Tocolytics'],
      isHighAlert: true,
      isAntibiotic: false,
      dosageForms: [
        DosageForm(
          form: 'Injection (50% w/v = 500 mg/mL)',
          strengths: ['50% (5 g / 10 mL vial)'],
          routes: [AdministrationRoute.intravenous, AdministrationRoute.intramuscular],
          indications: ['Severe Pre-eclampsia (seizure prophylaxis)', 'Eclampsia (seizure termination)', 'Severe Acute Asthma', 'Torsades de Pointes'],
          adultDosing: DosingInfo(
            dose: 'Pritchard Regimen: 4 g IV slowly over 15–20 min + 10 g IM (5 g in each buttock with 1% lidocaine); Maintenance: 5 g IM q4h into alternating buttocks for 24 hours post-delivery or post-last seizure.',
            monitoring: 'Patellar reflex, Respiratory rate (≥16/min), Urine output (≥30 mL/h or ≥100 mL/4h)',
          ),
          pediatricDosing: DosingInfo(
            dose: 'Severe Acute Asthma: 25–50 mg/kg IV infusion over 20–30 min (Max 2 g)',
            dosePerKg: '25–50 mg/kg',
            maxDose: '2000 mg',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(
            crclOver50: 'Standard regimen',
            crcl10to50: 'Reduce maintenance dose by 50%; monitor reflexes closely',
            crclUnder10: 'Withhold maintenance if oliguric/anuric; check serum magnesium',
          ),
          pregnancyInfo: PregnancyInfo(
            category: 'A',
            summary: 'Drug of choice for prevention and treatment of eclamptic convulsions in pregnancy and labor.',
            lactation: 'Compatible with breastfeeding.',
          ),
          contraindications: ['Myasthenia gravis', 'Severe heart block', 'Anuria / severe acute renal failure (for maintenance)'],
          adverseEffects: ['Loss of patellar reflexes (first sign of toxicity)', 'Respiratory depression', 'Flushing / sensation of heat', 'Hypotension'],
          clinicalPearls: [
            'ANTIDOTE: 10% Calcium Gluconate (1 g = 10 mL IV over 10 minutes) must be kept at the bedside!',
            'Check clinical safety triangle before EVERY maintenance dose: Deep tendon reflexes present + RR ≥ 16/min + Urine output ≥ 30 mL/h.',
          ],
          isHighAlert: true,
        ),
      ],
      localStockNote: 'Life-saving maternal commodity; mandatory in all maternity and delivery wards across Ethiopia.',
    ),

    Drug(
      id: 'oxytocin',
      name: 'Oxytocin',
      genericName: 'Synthetic oxytocin',
      category: 'Obstetrics & Gynaecology',
      brandNames: ['Pitocin', 'Syntocinon'],
      facilityLevels: [
        FacilityLevel.healthPost,
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Uterotonic Agents', 'Posterior Pituitary Hormones'],
      isHighAlert: true,
      isAntibiotic: false,
      dosageForms: [
        DosageForm(
          form: 'Injection',
          strengths: ['10 IU / 1 mL ampoule'],
          routes: [AdministrationRoute.intramuscular, AdministrationRoute.intravenous],
          indications: ['Active Management of 3rd Stage of Labor (AMTSL / PPH prevention)', 'Postpartum Hemorrhage Treatment', 'Induction / Augmentation of Labor'],
          adultDosing: DosingInfo(
            dose: 'PPH Prevention (AMTSL): 10 IU IM immediately after delivery of baby. PPH Treatment: 20–40 IU in 1000 mL Normal Saline at 60 drops/min.',
          ),
          pediatricDosing: DosingInfo(dose: 'Not indicated in pediatrics'),
          renalDosing: RenalDosing(crclOver50: '100% dose', crcl10to50: '100% dose', crclUnder10: '100% dose'),
          pregnancyInfo: PregnancyInfo(
            category: 'X',
            summary: 'Indicated for labor management; strictly contraindicated for unmonitored fetal distress.',
            lactation: 'Compatible; naturally stimulates milk letdown.',
          ),
          contraindications: ['Cephalopelvic disproportion', 'Obstructed labor', 'Previous classical uterine scar without monitoring'],
          adverseEffects: ['Uterine hyperstimulation / rupture', 'Water intoxication (antidiuretic effect in high-volume dextrose)', 'Hypotension with rapid IV push'],
          clinicalPearls: [
            'MUST be kept refrigerated (2°C–8°C) to maintain potency in hot climates.',
            'NEVER administer as a rapid IV undiluted bolus — causes acute hypotension and collapse.',
          ],
          isHighAlert: true,
        ),
      ],
      localStockNote: 'Mandatory cold-chain medication in all delivery rooms.',
    ),

    Drug(
      id: 'misoprostol',
      name: 'Misoprostol',
      genericName: 'Misoprostol',
      category: 'Obstetrics & Gynaecology',
      brandNames: ['Cytotec', 'Gymiso', 'Misoprost'],
      facilityLevels: [
        FacilityLevel.healthPost,
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Prostaglandin E1 Analogues', 'Uterotonics'],
      isHighAlert: false,
      isAntibiotic: false,
      dosageForms: [
        DosageForm(
          form: 'Oral / Sublingual / Vaginal / Rectal Tablet',
          strengths: ['200 mcg'],
          routes: [AdministrationRoute.oral, AdministrationRoute.rectal, AdministrationRoute.vaginal],
          indications: ['Postpartum Hemorrhage Prevention (where oxytocin unavailable)', 'PPH Treatment', 'Post-Abortion Care (PAC)', 'Cervical Ripening'],
          adultDosing: DosingInfo(
            dose: 'PPH Prevention: 600 mcg PO/sublingual stat after birth; PPH Treatment: 800 mcg sublingual; PAC: 400 mcg sublingual/vaginal',
          ),
          pediatricDosing: DosingInfo(dose: 'Not indicated'),
          renalDosing: RenalDosing(crclOver50: '100% dose', crcl10to50: '100% dose', crclUnder10: '100% dose'),
          pregnancyInfo: PregnancyInfo(
            category: 'X',
            summary: 'Causes uterine contractions and abortion; used under clinical protocol for termination/PAC.',
            lactation: 'Compatible (small amounts excreted in breast milk).',
          ),
          contraindications: ['Known allergy to prostaglandins', 'Previous cesarean section (for labor induction/ripening due to rupture risk)'],
          adverseEffects: ['Transient shivering / chills', 'Pyrexia (temperature spike)', 'Diarrhea', 'Abdominal cramping'],
          clinicalPearls: [
            'Does NOT require refrigeration — heat-stable alternative to oxytocin for home deliveries and peripheral health posts.',
            'Inform mother that shivering and chills are expected transient effects, not infection.',
          ],
        ),
      ],
      localStockNote: 'Stocked at Health Posts and primary clinics for community-based PPH prevention.',
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // RESPIRATORY & STEROIDS
    // ═══════════════════════════════════════════════════════════════════════════
    Drug(
      id: 'salbutamol',
      name: 'Salbutamol',
      genericName: 'Albuterol sulfate',
      category: 'Respiratory',
      brandNames: ['Ventolin', 'Asthalin', 'Salamol', 'Aerolin'],
      facilityLevels: [
        FacilityLevel.healthPost,
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Short-Acting Beta-2 Agonists (SABA)', 'Bronchodilators'],
      isHighAlert: false,
      isAntibiotic: false,
      dosageForms: [
        DosageForm(
          form: 'Metered Dose Inhaler (MDI)',
          strengths: ['100 mcg/puff'],
          routes: [AdministrationRoute.inhaled],
          indications: ['Acute Asthma Bronchospasm', 'COPD Exacerbation', 'Exercise-Induced Bronchospasm'],
          adultDosing: DosingInfo(dose: '2–4 puffs q4–6h PRN (Acute exacerbation: 4–8 puffs every 20 min for 1st hour with spacer)'),
          pediatricDosing: DosingInfo(dose: '2–6 puffs via spacer with mask every 20 min in acute attack for 1st hour, then 2–4 puffs q4h'),
          renalDosing: RenalDosing(crclOver50: '100% dose', crcl10to50: '100% dose', crclUnder10: '100% dose'),
          pregnancyInfo: PregnancyInfo(category: 'C', summary: 'Safe and preferred bronchodilator for asthma during pregnancy.', lactation: 'Compatible'),
          contraindications: ['Known hypersensitivity'],
          adverseEffects: ['Skeletal muscle tremor', 'Tachycardia / palpitations', 'Hypokalemia (high doses)', 'Headache'],
          clinicalPearls: [
            'ALWAYS use with a spacer chamber in children < 5 years and elderly for proper lung deposition.',
            'Overuse (>2 canisters/year) indicates poor asthma control and urgent need for inhaled corticosteroid.',
          ],
        ),
      ],
      localStockNote: 'Standard essential medicine available at all facility levels.',
    ),

    Drug(
      id: 'prednisolone',
      name: 'Prednisolone',
      genericName: 'Prednisolone',
      category: 'Respiratory & Steroids',
      brandNames: ['Prelone', 'Pediapred', 'Deltastab', 'Prednisolone'],
      facilityLevels: [
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Systemic Corticosteroids', 'Glucocorticoids'],
      isHighAlert: false,
      isAntibiotic: false,
      dosageForms: [
        DosageForm(
          form: 'Oral Tablet',
          strengths: ['5 mg', '20 mg'],
          routes: [AdministrationRoute.oral],
          indications: ['Acute Asthma Exacerbation', 'COPD Flare', 'Nephrotic Syndrome', 'Autoimmune Disorders', 'Severe Croup'],
          adultDosing: DosingInfo(dose: 'Asthma flare: 40–50 mg PO OD for 5–7 days (no taper needed for courses ≤14 days)'),
          pediatricDosing: DosingInfo(
            dose: '1–2 mg/kg/day PO OD for 3–5 days (Max 40 mg/day)',
            dosePerKg: '1–2 mg/kg/day',
            maxDose: '40 mg/day',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(crclOver50: '100% dose', crcl10to50: '100% dose', crclUnder10: '100% dose'),
          pregnancyInfo: PregnancyInfo(
            category: 'C',
            summary: 'Short bursts for acute asthma are safe and indicated; benefits far outweigh fetal hypoxia risk.',
            lactation: 'Compatible (wait 3–4 hours after dose before nursing if high single dose).',
          ),
          contraindications: ['Systemic fungal infections', 'Live vaccines during high-dose immunosuppression'],
          adverseEffects: ['Dyspepsia', 'Hyperglycemia', 'Insomnia / mood changes', 'Fluid retention', 'HPA axis suppression (long term)'],
          clinicalPearls: [
            'Short courses (<14 days) do NOT require gradual dose tapering.',
            'Give with or after breakfast to minimize gastric irritation and mimic diurnal cortisol rhythm.',
          ],
        ),
      ],
      localStockNote: 'Widely stocked in primary and general hospital pharmacies.',
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // GASTROINTESTINAL & METABOLIC
    // ═══════════════════════════════════════════════════════════════════════════
    Drug(
      id: 'omeprazole',
      name: 'Omeprazole',
      genericName: 'Omeprazole',
      category: 'Gastrointestinal',
      brandNames: ['Losec', 'Prilosec', 'Omez', 'Omepra', 'Gasec'],
      facilityLevels: [
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Proton Pump Inhibitors (PPI)'],
      isHighAlert: false,
      isAntibiotic: false,
      dosageForms: [
        DosageForm(
          form: 'Oral Capsule (delayed release)',
          strengths: ['20 mg', '40 mg'],
          routes: [AdministrationRoute.oral],
          indications: ['Peptic Ulcer Disease (PUD)', 'Gastroesophageal Reflux (GERD)', 'H. pylori Eradication', 'NSAID Gastropathy Prophylaxis'],
          adultDosing: DosingInfo(dose: '20–40 mg PO OD 30–60 minutes before breakfast; H. pylori: 20 mg PO BID with antibiotics × 14 days'),
          pediatricDosing: DosingInfo(dose: '0.7–1.0 mg/kg PO OD (Max 20 mg/day)', useWeightBased: true),
          renalDosing: RenalDosing(crclOver50: '100% dose', crcl10to50: '100% dose', crclUnder10: '100% dose'),
          pregnancyInfo: PregnancyInfo(category: 'C', summary: 'Safe when indicated for severe refractory GERD.', lactation: 'Compatible'),
          contraindications: ['Known hypersensitivity to PPIs'],
          adverseEffects: ['Headache', 'Diarrhea / constipation', 'C. difficile risk (prolonged use)', 'Hypomagnesemia / B12 deficiency (chronic)'],
          clinicalPearls: [
            'Must be swallowed whole 30–60 minutes BEFORE the first meal of the day to block active proton pumps.',
            'Do not crush enteric-coated pellets inside capsules.',
          ],
        ),
      ],
      localStockNote: 'Widely prescribed and stocked in all hospitals and health centres.',
    ),

    Drug(
      id: 'oral_rehydration_salts',
      name: 'Oral Rehydration Salts (ORS)',
      genericName: 'WHO Low-Osmolarity ORS',
      category: 'Gastrointestinal & Fluids',
      brandNames: ['ORS', 'Electral', 'Oralyte'],
      facilityLevels: [
        FacilityLevel.healthPost,
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Electrolyte Replacements', 'Oral Rehydration'],
      isHighAlert: false,
      isAntibiotic: false,
      dosageForms: [
        DosageForm(
          form: 'Powder for Oral Solution',
          strengths: ['Sachet for 1 Liter of clean water (245 mOsm/L)'],
          routes: [AdministrationRoute.oral],
          indications: ['Acute Diarrheal Dehydration (IMNCI Plan A & Plan B)', 'Cholera Rehydration'],
          adultDosing: DosingInfo(dose: 'Plan A: 200–400 mL after each loose stool; Plan B: 75 mL/kg over 4 hours'),
          pediatricDosing: DosingInfo(
            dose: 'Plan A: 50–100 mL (<2 y) or 100–200 mL (2–9 y) after each loose stool; Plan B: 75 mL/kg over 4 hours',
            dosePerKg: '75 mL/kg over 4 h',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(crclOver50: '100% dose', crcl10to50: 'Monitor volume', crclUnder10: 'Careful monitoring of K+ and volume'),
          pregnancyInfo: PregnancyInfo(category: 'A', summary: 'Safe and life-saving in pregnancy.', lactation: 'Compatible'),
          contraindications: ['Intractable vomiting despite slow spoon feeding', 'Severe shock (use IV Ringer\'s Lactate)', 'Paralytic ileus'],
          adverseEffects: ['Vomiting if given too rapidly by cup'],
          clinicalPearls: [
            'Dissolve exactly 1 sachet in exactly 1 liter of safe drinking water (do not boil after mixing).',
            'Always combine with Zinc Sulfate 20 mg/day × 10–14 days in pediatric acute diarrhea.',
          ],
        ),
      ],
      localStockNote: 'Ubiquitous commodity at every Health Post, clinic, and hospital in Ethiopia.',
    ),

    Drug(
      id: 'zinc_sulfate',
      name: 'Zinc Sulfate',
      genericName: 'Zinc sulfate dispersible',
      category: 'Gastrointestinal & Nutrition',
      brandNames: ['Zincovit', 'Zinc Kid', 'Zincol'],
      facilityLevels: [
        FacilityLevel.healthPost,
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Trace Mineral Supplements'],
      isHighAlert: false,
      isAntibiotic: false,
      dosageForms: [
        DosageForm(
          form: 'Dispersible Tablet',
          strengths: ['20 mg elemental zinc'],
          routes: [AdministrationRoute.oral],
          indications: ['Pediatric Acute Diarrhea (IMNCI Adjunct)', 'Severe Acute Malnutrition'],
          adultDosing: DosingInfo(dose: 'Not typically used for adult diarrhea'),
          pediatricDosing: DosingInfo(
            dose: 'Infants < 6 months: 10 mg (half tab) PO daily × 10–14 days; Children ≥ 6 months: 20 mg (1 tab) PO daily × 10–14 days',
            duration: '10–14 days complete course',
          ),
          renalDosing: RenalDosing(crclOver50: '100% dose', crcl10to50: '100% dose', crclUnder10: '100% dose'),
          pregnancyInfo: PregnancyInfo(category: 'A', summary: 'Essential nutrient', lactation: 'Compatible'),
          contraindications: ['Known hypersensitivity'],
          adverseEffects: ['Nausea or vomiting if taken on empty stomach'],
          clinicalPearls: [
            'Reduces duration and severity of diarrhea and prevents recurrence for up to 3 months.',
            'Disperse tablet in a teaspoon of breastmilk, ORS, or clean water.',
          ],
        ),
      ],
      localStockNote: 'Co-packaged with ORS as basic child survival kit in Ethiopia.',
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // ENDOCRINE & DIABETES
    // ═══════════════════════════════════════════════════════════════════════════
    Drug(
      id: 'metformin',
      name: 'Metformin',
      genericName: 'Metformin hydrochloride',
      category: 'Endocrine & Diabetes',
      brandNames: ['Glucophage', 'Diaformin', 'Formet', 'Metfor'],
      facilityLevels: [
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Biguanides', 'Oral Hypoglycemics'],
      isHighAlert: false,
      isAntibiotic: false,
      dosageForms: [
        DosageForm(
          form: 'Oral Tablet',
          strengths: ['500 mg', '850 mg', '1000 mg'],
          routes: [AdministrationRoute.oral],
          indications: ['Type 2 Diabetes Mellitus (First-Line)', 'Polycystic Ovary Syndrome (PCOS)'],
          adultDosing: DosingInfo(dose: '500 mg PO with evening meal; titrate weekly by 500 mg up to 1000 mg PO BID (Max 2550 mg/day)'),
          pediatricDosing: DosingInfo(dose: 'Children ≥ 10 years: 500 mg PO OD; max 2000 mg/day'),
          renalDosing: RenalDosing(
            crclOver50: '100% standard dose (up to 2000 mg/day)',
            crcl10to50: 'eGFR 30–45: Maximum 1000 mg/day; eGFR < 30: CONTRAINDICATED (lactic acidosis risk)',
            crclUnder10: 'STRICTLY CONTRAINDICATED',
            dialysisNotes: 'Contraindicated on chronic dialysis',
          ),
          pregnancyInfo: PregnancyInfo(
            category: 'B',
            summary: 'May be continued in GDM if insulin unavailable; insulin remains first-line in pregnancy.',
            lactation: 'Compatible with breastfeeding.',
          ),
          contraindications: ['eGFR < 30 mL/min', 'Severe acute illness, sepsis, dehydration', 'Acute metabolic acidosis / DKA'],
          adverseEffects: ['GI distress (nausea, diarrhea, flatulence)', 'Metallic taste', 'Lactic acidosis (rare but fatal)', 'B12 deficiency'],
          clinicalPearls: [
            'Take WITH or immediately AFTER meals to minimize gastrointestinal discomfort.',
            'Withhold 48 hours before and after IV iodinated radiocontrast procedures.',
          ],
        ),
      ],
      localStockNote: 'Standard first-line diabetes agent across all Ethiopian public hospitals.',
    ),

    Drug(
      id: 'regular_insulin',
      name: 'Regular Human Insulin',
      genericName: 'Soluble human insulin (short-acting)',
      category: 'Endocrine & Diabetes',
      brandNames: ['Actrapid', 'Humulin R', 'Novolin R'],
      facilityLevels: [
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Human Insulins', 'Short-Acting Insulins'],
      isHighAlert: true,
      isAntibiotic: false,
      dosageForms: [
        DosageForm(
          form: 'Injection (100 IU/mL vial)',
          strengths: ['100 IU/mL (10 mL vial = 1000 IU)'],
          routes: [AdministrationRoute.intravenous, AdministrationRoute.subcutaneous, AdministrationRoute.intramuscular],
          indications: ['Diabetic Ketoacidosis (DKA Protocol)', 'Hyperkalemia (with 40% Dextrose)', 'Hyperosmolar Hyperglycemic State (HHS)', 'Inpatient Glycemic Control'],
          adultDosing: DosingInfo(
            dose: 'DKA: 0.1 units/kg IV bolus, then 0.1 units/kg/hour continuous infusion (or 0.1 units/kg IM/SC hourly); Hyperkalemia: 10 units IV with 50 mL of 40% Dextrose over 15 min.',
            monitoring: 'Hourly capillary blood glucose, serum potassium',
          ),
          pediatricDosing: DosingInfo(
            dose: 'DKA: 0.05–0.1 units/kg/hour IV infusion (NO initial IV bolus in pediatric DKA to prevent cerebral edema)',
            dosePerKg: '0.05–0.1 units/kg/h',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(
            crclOver50: '100% dose',
            crcl10to50: 'Reduce dose by 25% (prolonged insulin clearance)',
            crclUnder10: 'Reduce dose by 50%; high risk of severe hypoglycemia',
          ),
          pregnancyInfo: PregnancyInfo(
            category: 'B',
            summary: 'Gold standard insulin of choice for diabetes in pregnancy.',
            lactation: 'Compatible (does not pass into breast milk).',
          ),
          contraindications: ['Hypoglycemia (<70 mg/dL)', 'Hypokalemia (<3.3 mEq/L) — correct potassium BEFORE starting insulin!'],
          adverseEffects: ['Hypoglycemia (diaphoresis, tremor, coma)', 'Hypokalemia', 'Lipodystrophy at injection sites'],
          clinicalPearls: [
            'ALWAYS verify serum potassium ≥3.3 mEq/L before starting insulin in DKA.',
            'Store unopened vials in refrigerator (2°C–8°C); in-use vial stable at room temperature (<25°C) for 28 days.',
          ],
          isHighAlert: true,
        ),
      ],
      localStockNote: 'Cold-chain medication in hospital pharmacies and emergency wards.',
    ),

    // ═══════════════════════════════════════════════════════════════════════════
    // NEUROLOGY & PSYCHIATRY
    // ═══════════════════════════════════════════════════════════════════════════
    Drug(
      id: 'diazepam',
      name: 'Diazepam',
      genericName: 'Diazepam',
      category: 'Neurology & Psychiatry',
      brandNames: ['Valium', 'Stesolid', 'Diapam'],
      facilityLevels: [
        FacilityLevel.healthCentre,
        FacilityLevel.primaryHospital,
        FacilityLevel.generalHospital,
        FacilityLevel.specializedHospital,
      ],
      therapeuticClasses: ['Benzodiazepines', 'Anticonvulsants', 'Anxiolytics'],
      isHighAlert: true,
      isAntibiotic: false,
      dosageForms: [
        DosageForm(
          form: 'Injection (IV/Rectal)',
          strengths: ['10 mg / 2 mL ampoule'],
          routes: [AdministrationRoute.intravenous, AdministrationRoute.rectal],
          indications: ['Status Epilepticus', 'Acute Febrile Convulsions', 'Severe Alcohol Withdrawal', 'Tetanus Spasms'],
          adultDosing: DosingInfo(
            dose: 'Status Epilepticus: 10 mg IV slowly (≤2 mg/min); repeat in 10 min if seizure continues (Max 30 mg).',
            monitoring: 'Airway, respiratory rate, oxygen saturation',
          ),
          pediatricDosing: DosingInfo(
            dose: 'IV: 0.2–0.3 mg/kg IV slowly over 3 min (Max 10 mg); Rectal: 0.5 mg/kg per rectum using needleless syringe (Max 10 mg)',
            dosePerKg: '0.2–0.3 mg/kg IV',
            useWeightBased: true,
          ),
          renalDosing: RenalDosing(crclOver50: '100% dose', crcl10to50: '100% dose', crclUnder10: 'Caution with active metabolites'),
          pregnancyInfo: PregnancyInfo(
            category: 'D',
            summary: 'Risk of neonatal hypotonia ("floppy infant syndrome") and respiratory depression; use for maternal status epilepticus.',
            lactation: 'Caution (excreted in breast milk; causes infant sedation).',
          ),
          contraindications: ['Severe respiratory depression', 'Myasthenia gravis', 'Acute narrow-angle glaucoma'],
          adverseEffects: ['Respiratory depression / apnea', 'Hypotension', 'Sedation', 'Paradoxical agitation'],
          clinicalPearls: [
            'Do NOT dilute in small volume IV fluids (causes precipitation).',
            'Prepare bag-valve-mask (Ambu bag) and suction at bedside prior to IV administration.',
          ],
          isHighAlert: true,
        ),
      ],
      localStockNote: 'Controlled narcotic substance stocked in hospital emergency departments.',
    ),
  ];
}

