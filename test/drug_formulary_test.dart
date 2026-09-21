import 'package:flutter_test/flutter_test.dart';
import 'package:hibir/models/drug_model.dart';

void main() {
  group('Drug Model Tests', () {
    test('Can deserialize complete Drug model from JSON', () {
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
    });
  });
}