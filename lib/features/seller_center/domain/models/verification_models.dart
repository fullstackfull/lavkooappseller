import 'package:syriacosmeticsmanger/features/storefront/domain/models/markets_on_offer.dart';

/// The seller's KYC standing, as `GET /api/v3/seller/seller-center/verification`
/// returns it. Admin review internals are never sent, so a document reports
/// [hasFile] instead of a storage path.
class VerificationStatusModel {
  final String overallStatus;
  final bool kycRequiredForPayout;
  final List<String> requiredDocuments;
  final List<VerificationDocumentModel> documents;

  /// The markets a document may be sent for, and the standing of the shop in each. Null and empty while the papers of a shop
  /// name no market.
  final MarketsOnOffer? markets;
  final Map<String, String> statusByMarket;

  VerificationStatusModel({
    this.overallStatus = 'unverified',
    this.kycRequiredForPayout = false,
    this.requiredDocuments = const [],
    this.documents = const [],
    this.markets,
    this.statusByMarket = const {},
  });

  factory VerificationStatusModel.fromJson(Map<String, dynamic> json) {
    return VerificationStatusModel(
      overallStatus: json['overall_status'] ?? 'unverified',
      kycRequiredForPayout: json['kyc_required_for_payout'] == true,
      requiredDocuments: json['required_documents'] != null
          ? List<String>.from(json['required_documents'].map((type) => '$type'))
          : const [],
      documents: json['documents'] != null
          ? List<VerificationDocumentModel>.from(
              json['documents'].map((document) => VerificationDocumentModel.fromJson(document)))
          : const [],
      markets: MarketsOnOffer.fromJson(json),
      statusByMarket: json['status_by_market'] is Map
          ? Map<String, String>.from(json['status_by_market'].map((market, status) => MapEntry('$market', '$status')))
          : const {},
    );
  }

  /// The required types with no approved document yet — what the seller still owes.
  List<String> get outstandingDocuments => requiredDocuments
      .where((type) => !documents.any((document) =>
          document.documentType == type && document.status == 'approved'))
      .toList();
}

class VerificationDocumentModel {
  final int? id;
  final String? documentType;
  final String? documentNumber;
  final String status;
  final String? rejectionReason;
  final String? expiresAt;
  final bool hasFile;

  /// The market it was sent for, or null for all of them.
  final String? country;

  VerificationDocumentModel({
    this.id,
    this.documentType,
    this.documentNumber,
    this.status = 'pending',
    this.rejectionReason,
    this.expiresAt,
    this.hasFile = false,
    this.country,
  });

  factory VerificationDocumentModel.fromJson(Map<String, dynamic> json) {
    return VerificationDocumentModel(
      id: int.tryParse('${json['id']}'),
      documentType: json['document_type'],
      documentNumber: json['document_number'],
      status: json['status'] ?? 'pending',
      rejectionReason: json['rejection_reason'],
      expiresAt: json['expires_at'],
      hasFile: json['has_file'] == true,
      country: json['country']?.toString(),
    );
  }
}
