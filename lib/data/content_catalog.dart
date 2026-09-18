import '../models/content_metadata.dart';
import '../models/drug_model.dart';
import '../models/protocol_model.dart';

class ContentCatalog {
  ContentCatalog._();

  static const bundleVersion = '2026.09.0';
  static const _protocolUrl = 'https://ict.moh.gov.et/en/elibrary/guests/e66809bc-41dd-43d1-b920-25767226cdca';
  static const _formularyUrl = 'https://www.efda.gov.et/doc-category/drug-lists/';

  static ClinicalContentMetadata forProtocol(ClinicalProtocol protocol) {
    return ClinicalContentMetadata(
      itemId: protocol.id,
      type: ClinicalContentType.protocol,
      sourceTitle: 'Ethiopian clinical guidance',
      sourceEdition: '2021 (4th Edition)',
      sourceReference: protocol.stgReference ?? 'Reference not yet recorded',
      sourceUrl: _protocolUrl,
      contentVersion: bundleVersion,
      reviewStatus: ContentReviewStatus.reviewRequired,
      evidenceStatus: EvidenceStatus.guideline,
      reviewers: const ['Not yet reviewed'],
      facilityScope: const ['Confirm scope with your local facility'],
      useNotice: 'Use current local policy and senior review for patient care.',
    );
  }

  static ClinicalContentMetadata forDrug(DrugItem drug) {
    return ClinicalContentMetadata(
      itemId: drug.id,
      type: ClinicalContentType.formulary,
      sourceTitle: 'EFDA essential medicines and Ethiopian STG references',
      sourceEdition: '2024 EML',
      sourceReference: 'Bundled formulary entry for ${drug.genericName}',
      sourceUrl: _formularyUrl,
      contentVersion: bundleVersion,
      reviewStatus: ContentReviewStatus.reviewRequired,
      evidenceStatus: EvidenceStatus.guideline,
      reviewers: const ['Not yet reviewed'],
      facilityScope: const ['Confirm local stock, formulary, and treatment policy'],
      useNotice: 'Do not use this entry as a prescription without clinical verification.',
    );
  }
}