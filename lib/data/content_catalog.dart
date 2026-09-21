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
    return ClinicalContentMetadata(
      itemId: drug.id,
      type: ClinicalContentType.formulary,
      sourceTitle: 'EFDA Essential Medicines List and Ethiopian STG references',
      sourceEdition: '2024 EML',
      sourceReference: 'Bundled formulary entry for ${drug.name}',
      sourceUrl: _formularyUrl,
      contentVersion: bundleVersion,
      reviewStatus: ContentReviewStatus.reviewRequired,
      evidenceStatus: EvidenceStatus.guideline,
      reviewers: const ['Not yet reviewed — pending pharmacist approver'],
      facilityScope: const [
        'Confirm local stock, formulary status, and treatment policy before prescribing'
      ],
      useNotice:
          'Do not use this entry as a prescription without clinical and pharmacy verification.',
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