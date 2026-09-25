import '../models/calculator_model.dart';
import '../models/content_metadata.dart';
import '../models/drug_model.dart';
import '../models/protocol_model.dart';

class ContentCatalog {
  ContentCatalog._();

  static const bundleVersion = '2026.09.0';
  static const _protocolUrl =
      'https://ict.moh.gov.et/en/elibrary/guests/e66809bc-41dd-43d1-b920-25767226cdca';
  static const _formularyUrl = 'https://www.efda.gov.et/doc-category/drug-lists/';
  static const _calculatorNotice =
      'Calculator outputs are for clinical decision support only. '
      'Verify inputs, units, and patient eligibility before acting on a result. '
      'Escalate to a senior clinician for unstable or high-risk patients.';
  static const _defaultChangeSummary =
      'No recorded changes since initial release.';

  static ClinicalContentMetadata forProtocol(ClinicalProtocol protocol) {
    return ClinicalContentMetadata(
      itemId: protocol.id,
      type: ClinicalContentType.protocol,
      sourceTitle: 'Ethiopian Standard Treatment Guidelines for Hospitals',
      sourceEdition: '4th Edition (2021)',
      sourceReference: protocol.stgReference ?? 'Reference not yet recorded',
      sourceUrl: _protocolUrl,
      contentVersion: bundleVersion,
      reviewStatus: ContentReviewStatus.reviewRequired,
      evidenceStatus: EvidenceStatus.guideline,
      reviewers: const ['Not yet reviewed — pending named clinical approver'],
      facilityScope: const ['Confirm scope with your local facility policy'],
      useNotice:
          'Use current local policy and senior review for all patient-care decisions.',
      changeSummary: _defaultChangeSummary,
    );
  }

  static ClinicalContentMetadata forDrug(Drug drug) {
    final facilityScopeLabels = drug.facilityLevels
        .map((f) => f.label)
        .toList();
    final awareTag = drug.isAntibiotic && drug.antibioticInfo != null
        ? ' (AWaRe: ${drug.antibioticInfo!.awareCategory.label})'
        : '';
    final highAlertTag = drug.isHighAlert ? ' ⚠ HIGH-ALERT' : '';
    final reviewers = <String>[
      if (drug.isAntibiotic)
        'Pending named antibiotic stewardship approver — pharmacist + ID clinician$highAlertTag'
      else
        'Pending pharmacist review$highAlertTag',
    ];
    if (drug.isHighAlert) {
      reviewers.add('HIGH-ALERT MEDICATION: requires senior pharmacist + clinician double-check per local policy');
    }
    final scopes = [
      if (facilityScopeLabels.isNotEmpty)
        'Appropriate at: ${facilityScopeLabels.join(", ")}'
      else
        'Confirm scope with your local facility policy',
    ];
    if (drug.isAntibiotic && drug.antibioticInfo != null) {
      scopes.insert(
        0,
        'Antibiotic stewardship: AWaRe ${drug.antibioticInfo!.awareCategory.label}$awareTag — review at ${drug.antibioticInfo!.defaultReviewStopDays ?? '48–72 h'} and step-down per cultures/clinical response',
      );
    }
    if (drug.lasaNote != null ||
        (drug.lookAlikeSoundAlike != null &&
            drug.lookAlikeSoundAlike!.isNotEmpty)) {
      scopes.add('LASA caution: confirm correct name, strength, route against patient and product label');
    }
    final refs = <String>[
      'Bundled formulary entry for ${drug.name}${drug.genericName != null ? ' (${drug.genericName})' : ''}',
    ];
    if (drug.therapeuticClasses != null && drug.therapeuticClasses!.isNotEmpty) {
      refs.add('Class: ${drug.therapeuticClasses!.join(", ")}');
    }
    if (drug.isHighAlert) {
      refs.add('ISMP high-alert medication category — independent double-check required');
    }
    return ClinicalContentMetadata(
      itemId: drug.id,
      type: ClinicalContentType.formulary,
      sourceTitle: 'EFDA Essential Medicines List and Ethiopian STG references',
      sourceEdition: '2024 EML + EFDA 7th Ed. alignment (2025)',
      sourceReference: refs.join('. '),
      sourceUrl: _formularyUrl,
      contentVersion: bundleVersion,
      reviewStatus: ContentReviewStatus.reviewRequired,
      evidenceStatus: EvidenceStatus.guideline,
      reviewers: reviewers,
      facilityScope: scopes,
      useNotice:
          'Do not use this entry as a prescription without clinical and pharmacy verification.${drug.isHighAlert ? ' HIGH-ALERT: confirm dose, route, patient weight, and infusion rate with a second qualified clinician before administration.' : ''}',
      changeSummary: _defaultChangeSummary,
    );
  }

  static ClinicalContentMetadata forCalculator(ClinicalCalculator calculator) {
    return ClinicalContentMetadata(
      itemId: calculator.id,
      type: ClinicalContentType.calculator,
      sourceTitle: 'Clinical scoring and calculation reference',
      sourceEdition: 'See calculator source',
      sourceReference:
          'Embedded calculator definition — ${calculator.description}',
      sourceUrl: _protocolUrl,
      contentVersion: bundleVersion,
      reviewStatus: ContentReviewStatus.reviewRequired,
      evidenceStatus: EvidenceStatus.guideline,
      reviewers: const ['Not yet reviewed — pending named clinical approver'],
      facilityScope: const [
        'Confirm patient eligibility and local availability of required monitoring'
      ],
      useNotice: _calculatorNotice,
      changeSummary: _defaultChangeSummary,
    );
  }
}