import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/models/drug_model.dart';

void main() {
  group('Drug Model Tests', () {
    test('Backward-compatible deserialize of legacy Drug JSON (no new fields)',
        () {
      final json = {
        "id": "amoxicillin",
        "name": "Amoxicillin",
        "category": "Antimicrobial",
        "brandNames": ["Amoxil", "Novamox"],
        "dosageForms": [
          {
            "form": "Capsule",
            "strengths": ["250 mg", "500 mg"],
            "indications": ["Otitis Media", "Pneumonia"],
            "adultDosing": {"dose": "500 mg PO TID"},
            "pediatricDosing": {"dose": "40-90 mg/kg/day"},
            "renalDosing": {
              "crclOver50": "No change",
              "crcl10to50": "q8-12h",
              "crclUnder10": "q24h"
            },
            "pregnancyInfo": {
              "category": "B",
              "summary": "Safe in pregnancy",
              "lactation": "Compatible"
            },
            "contraindications": ["Penicillin allergy"],
            "adverseEffects": ["Diarrhea", "Rash"],
            "clinicalPearls": ["Take with water"]
          }
        ]
      };

      final drug = Drug.fromJson(json);
      expect(drug.id, 'amoxicillin');
      expect(drug.name, 'Amoxicillin');
      expect(drug.category, 'Antimicrobial');
      expect(drug.brandNames, contains('Amoxil'));
      expect(drug.dosageForms.length, 1);
      expect(drug.dosageForms.first.form, 'Capsule');
      expect(drug.dosageForms.first.adultDosing.dose, '500 mg PO TID');
      expect(drug.dosageForms.first.pregnancyInfo.category, 'B');
      // Default values (backward compatible)
      expect(drug.facilityLevels.length, 5);
      expect(drug.facilityLevels, contains(FacilityLevel.healthPost));
      expect(drug.facilityLevels, contains(FacilityLevel.specializedHospital));
      expect(drug.isHighAlert, isFalse);
      expect(drug.isAntibiotic, isTrue);
      expect(drug.dosageForms.first.routes, equals([AdministrationRoute.oral]));
      expect(drug.dosageForms.first.hepaticDosing, isNull);
    });

    test('Deserialize with all medication-safety & facility-aware fields', () {
      final json = {
        "id": "gentamicin",
        "name": "Gentamicin",
        "genericName": "Gentamicin sulfate",
        "category": "Antimicrobial",
        "brandNames": ["Garamycin", "Genticyn"],
        "facilityLevels": [
          "healthCentre",
          "primaryHospital",
          "generalHospital",
          "specializedHospital"
        ],
        "therapeuticClasses": ["Aminoglycosides"],
        "allergyClasses": ["Aminoglycosides"],
        "isHighAlert": true,
        "isAntibiotic": true,
        "lasaNote": "LASA: Gentamicin vs Amikacin",
        "lookAlikeSoundAlike": [
          "Gentamicin ↔ Amikacin — different dose ranges and spectra"
        ],
        "interactions": [
          {
            "agent": "Loop diuretics",
            "effect": "Additive ototoxicity",
            "severity": "High",
            "management": "Avoid concurrent use"
          }
        ],
        "antibioticInfo": {
          "awareCategory": "access",
          "culturesToCollect": [
            "Blood cultures x2 sets — before first dose"
          ],
          "defaultReviewStopDays":
              "48–72 hours review, step down per sensitivity",
          "spectrumOfActivity": [
            "Gram-negative: E. coli, Klebsiella, P. aeruginosa"
          ],
          "restrictedIndications": [
            "Not for routine use at Health Post"
          ],
          "stewardshipNotes":
              "Shortest effective course. Avoid in pregnancy."
        },
        "monitoring": [
          "Serum levels: trough <1 mg/L",
          "Renal function every 2–3 days"
        ],
        "localStockNote": "80 mg/2 mL ampoules in stock.",
        "dosageForms": [
          {
            "form": "IV Injection / Infusion",
            "strengths": ["40 mg/mL", "80 mg/2 mL ampoule"],
            "routes": ["intravenous", "intramuscular"],
            "indications": ["Severe Gram-negative sepsis", "Pyelonephritis"],
            "adultDosing": {
              "dose": "5–7 mg/kg IV ONCE daily",
              "dosePerKg": "5–7 mg/kg/day",
              "maxDose": "560 mg/day",
              "frequency": "Once daily",
              "duration": "5–10 days",
              "dilution": "Dilute in 50–250 mL NS",
              "infusionRate": "Over 30–60 minutes",
              "useWeightBased": true,
              "monitoring": "Levels, CrCl, hearing"
            },
            "pediatricDosing": {
              "dose": "6–7.5 mg/kg/day divided q8h",
              "dosePerKg": "6–7.5 mg/kg/day",
              "useWeightBased": true
            },
            "renalDosing": {
              "crclOver50": "5–7 mg/kg q24h",
              "crcl10to50": "5–7 mg/kg q36–48h with TDM",
              "crclUnder10":
                  "AVOID unless life-threatening. 1–1.5 mg/kg q48–72h with levels.",
              "dialysisNotes": "Supplemental post-HD dose 1–1.7 mg/kg"
            },
            "hepaticDosing": {
              "mildImpairment": "No adjustment",
              "moderateImpairment":
                  "Use with caution; TDM if hepato-renal",
              "severeImpairment": "TDM mandatory",
              "notes":
                  "Eliminated renally; liver disease may reduce clearance indirectly."
            },
            "pregnancyInfo": {
              "category": "D",
              "summary":
                  "Avoid unless life-threatening. Fetal ototoxicity risk.",
              "lactation": "Low transfer — seek alternative preferred",
              "source": "EFDA EML 2024"
            },
            "contraindications": [
              "Aminoglycoside hypersensitivity",
              "Pregnancy — unless life-threatening"
            ],
            "adverseEffects": ["Nephrotoxicity", "Ototoxicity"],
            "clinicalPearls": [
              "HIGH-ALERT: double-check dose/interval/weight.",
              "Avoid rapid IV push."
            ],
            "frequency": "Once daily (extended-interval preferred)",
            "duration": "5–14 days depending on focus",
            "dilutionReconstitution":
                "Dilute in 50–250 mL NS or D5W; not for rapid push",
            "infusionRate": "30–60 minutes; never IV push rapid bolus",
            "monitoringRequirements": [
              "Trough level <1 mg/L (conventional)",
              "CrCl baseline then q2–3 days",
              "Urine output, daily weights"
            ],
            "isHighAlert": true
          }
        ]
      };

      final drug = Drug.fromJson(json);
      // Top-level medication safety
      expect(drug.isHighAlert, isTrue);
      expect(drug.isAntibiotic, isTrue);
      expect(drug.lasaNote, contains('LASA'));
      expect(drug.lookAlikeSoundAlike, isNotEmpty);
      expect(drug.therapeuticClasses, contains('Aminoglycosides'));
      expect(drug.allergyClasses, contains('Aminoglycosides'));
      expect(drug.localStockNote, contains('ampoules'));
      expect(drug.monitoring, isNotEmpty);

      // Facility levels
      expect(drug.facilityLevels.length, 4);
      expect(drug.facilityLevels, isNot(contains(FacilityLevel.healthPost)));
      expect(drug.facilityLevels, contains(FacilityLevel.primaryHospital));

      // Interactions
      expect(drug.interactions, isNotNull);
      expect(drug.interactions!.length, 1);
      expect(drug.interactions!.first.agent, 'Loop diuretics');
      expect(drug.interactions!.first.severity, 'High');
      expect(drug.interactions!.first.management, isNotNull);

      // Antibiotic stewardship (AWaRe)
      final ab = drug.antibioticInfo;
      expect(ab, isNotNull);
      expect(ab!.awareCategory, AWaReCategory.access);
      expect(ab.culturesToCollect, isNotNull);
      expect(ab.defaultReviewStopDays, isNotNull);
      expect(ab.spectrumOfActivity, isNotEmpty);
      expect(ab.restrictedIndications, isNotEmpty);
      expect(ab.stewardshipNotes, isNotEmpty);

      // Dosage form features
      final df = drug.dosageForms.first;
      expect(df.routes,
          containsAll([AdministrationRoute.intravenous, AdministrationRoute.intramuscular]));
      expect(df.dilutionReconstitution, isNotNull);
      expect(df.infusionRate, contains('30–60'));
      expect(df.monitoringRequirements, isNotEmpty);
      expect(df.isHighAlert, isTrue);
      expect(df.hepaticDosing, isNotNull);
      expect(df.hepaticDosing!.mildImpairment, isNotNull);
      expect(df.hepaticDosing!.severeImpairment, isNotNull);
      expect(df.hepaticDosing!.notes, isNotNull);

      // Adult & pediatric dosing extras
      final ad = df.adultDosing;
      expect(ad.dosePerKg, isNotNull);
      expect(ad.maxDose, contains('560'));
      expect(ad.frequency, isNotNull);
      expect(ad.duration, isNotNull);
      expect(ad.dilution, isNotNull);
      expect(ad.infusionRate, isNotNull);
      expect(ad.useWeightBased, isTrue);
      expect(ad.monitoring, isNotNull);

      final pd = df.pediatricDosing;
      expect(pd.useWeightBased, isTrue);
      expect(pd.dosePerKg, contains('6–7.5'));

      // Pregnancy source
      expect(df.pregnancyInfo.source, 'EFDA EML 2024');
    });

    test('FacilityLevel enum parsing with alias strings', () {
      final drug = Drug.fromJson({
        "id": "x",
        "name": "X",
        "category": "Misc",
        "brandNames": ["Brand"],
        "facilityLevels": ["hp", "Primary Hospital", "gh"],
        "dosageForms": [
          {
            "form": "Tablet",
            "strengths": ["10 mg"],
            "routes": ["Oral"],
            "indications": ["Headache"],
            "adultDosing": {"dose": "10 mg daily"},
            "pediatricDosing": {"dose": "5 mg daily"},
            "renalDosing": {
              "crclOver50": "a",
              "crcl10to50": "b",
              "crclUnder10": "c"
            },
            "pregnancyInfo": {
              "category": "C",
              "summary": "-",
              "lactation": "-"
            },
            "contraindications": [],
            "adverseEffects": [],
            "clinicalPearls": []
          }
        ]
      });
      expect(drug.facilityLevels, contains(FacilityLevel.healthPost));
      expect(drug.facilityLevels, contains(FacilityLevel.primaryHospital));
      expect(drug.facilityLevels, contains(FacilityLevel.generalHospital));
    });

    test('AWaRe alias mapping (Access / Watch / Reserve aliases)', () {
      Drug buildAware(String awareValue) => Drug.fromJson({
            "id": "ab$awareValue",
            "name": "AB",
            "category": "Antimicrobial",
            "brandNames": ["A"],
            "antibioticInfo": {"awareCategory": awareValue},
            "dosageForms": [
              {
                "form": "Tab",
                "strengths": ["1 g"],
                "routes": ["po"],
                "indications": ["x"],
                "adultDosing": {"dose": "1 g"},
                "pediatricDosing": {"dose": "10 mg/kg"},
                "renalDosing": {
                  "crclOver50": "a",
                  "crcl10to50": "b",
                  "crclUnder10": "c"
                },
                "pregnancyInfo": {
                  "category": "B",
                  "summary": "-",
                  "lactation": "-"
                },
                "contraindications": [],
                "adverseEffects": [],
                "clinicalPearls": []
              }
            ]
          });
      expect(buildAware('1st line').antibioticInfo!.awareCategory,
          AWaReCategory.access);
      expect(buildAware('broad spectrum').antibioticInfo!.awareCategory,
          AWaReCategory.watch);
      expect(buildAware('last resort').antibioticInfo!.awareCategory,
          AWaReCategory.reserve);
      expect(buildAware('Watch').antibioticInfo!.awareCategory,
          AWaReCategory.watch);
    });

    test('Administration route aliases', () {
      final drug = Drug.fromJson({
        "id": "r",
        "name": "R",
        "category": "X",
        "brandNames": ["b"],
        "dosageForms": [
          {
            "form": "Injection",
            "strengths": ["5 mg/mL"],
            "routes": ["IV", "im", "Per Rectum", "Eye", "SC", "Nebulised"],
            "indications": ["x"],
            "adultDosing": {"dose": "10 mg"},
            "pediatricDosing": {"dose": "1 mg"},
            "renalDosing": {
              "crclOver50": "a",
              "crcl10to50": "b",
              "crclUnder10": "c"
            },
            "pregnancyInfo": {
              "category": "B",
              "summary": "-",
              "lactation": "-"
            },
            "contraindications": [],
            "adverseEffects": [],
            "clinicalPearls": []
          }
        ]
      });
      final r = drug.dosageForms.first.routes;
      expect(r, contains(AdministrationRoute.intravenous));
      expect(r, contains(AdministrationRoute.intramuscular));
      expect(r, contains(AdministrationRoute.rectal));
      expect(r, contains(AdministrationRoute.ophthalmic));
      expect(r, contains(AdministrationRoute.subcutaneous));
      expect(r, contains(AdministrationRoute.inhaled));
    });

    test('Prescription checklist has 10 learning items with keys', () {
      expect(PrescriptionChecklist.items.length, 10);
      final checks = PrescriptionChecklist.items.map((e) => e['check']!).toSet();
      expect(checks, contains('Right Patient'));
      expect(checks, contains('Right Dose'));
      expect(checks, contains('Right Route'));
      expect(checks, contains('Allergies & Reactions'));
      expect(checks, contains('Indication Documented'));
      expect(checks, contains('Monitoring Plan'));
      expect(checks, contains('Counselling & Consent'));
      expect(checks, contains('Right Duration'));
    });

    test('isAntibiotic inferred from category when antibioticInfo absent', () {
      final noAbInfo = Drug.fromJson({
        "id": "ab",
        "name": "Ciprofloxacin",
        "category": "Antimicrobial",
        "brandNames": ["Cipro"],
        "dosageForms": [
          {
            "form": "Tab",
            "strengths": ["500 mg"],
            "indications": ["UTI"],
            "adultDosing": {"dose": "500 mg BID"},
            "pediatricDosing": {"dose": "10 mg/kg BID"},
            "renalDosing": {
              "crclOver50": "a",
              "crcl10to50": "b",
              "crclUnder10": "c"
            },
            "pregnancyInfo": {
              "category": "C",
              "summary": "-",
              "lactation": "-"
            },
            "contraindications": [],
            "adverseEffects": [],
            "clinicalPearls": []
          }
        ]
      });
      expect(noAbInfo.isAntibiotic, isTrue);

      final nsaid = Drug.fromJson({
        "id": "ibu",
        "name": "Ibuprofen",
        "category": "NSAID",
        "brandNames": ["Advil"],
        "dosageForms": [
          {
            "form": "Tab",
            "strengths": ["200 mg"],
            "indications": ["Pain"],
            "adultDosing": {"dose": "200 mg"},
            "pediatricDosing": {"dose": "5 mg/kg"},
            "renalDosing": {
              "crclOver50": "a",
              "crcl10to50": "b",
              "crclUnder10": "c"
            },
            "pregnancyInfo": {
              "category": "C",
              "summary": "-",
              "lactation": "-"
            },
            "contraindications": [],
            "adverseEffects": [],
            "clinicalPearls": []
          }
        ]
      });
      expect(nsaid.isAntibiotic, isFalse);
    });
  });
}
