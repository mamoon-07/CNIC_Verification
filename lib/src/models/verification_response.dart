import 'package:meta/meta.dart';

/// Verification status enum
enum VerificationStatus {
  /// Verification successful - data matches
  verified,

  /// Verification failed - data mismatch
  failed,

  /// CNIC not found in NADRA database
  notFound,

  /// API error or network issue
  error,

  /// Pending verification
  pending,
}

/// Response model for NADRA verification
@immutable
class VerificationResponse {
  /// Verification status
  final VerificationStatus status;

  /// Success or failure message
  final String message;

  /// Verified citizen data (if successful)
  final CitizenData? citizenData;

  /// Transaction ID for tracking
  final String? transactionId;

  /// Verification timestamp
  final DateTime? verifiedAt;

  /// Error details (if any)
  final String? errorDetails;

  const VerificationResponse({
    required this.status,
    required this.message,
    this.citizenData,
    this.transactionId,
    this.verifiedAt,
    this.errorDetails,
  });

  /// Creates response from JSON
  factory VerificationResponse.fromJson(Map<String, dynamic> json) {
    return VerificationResponse(
      status: _parseStatus(json['status'] as String?),
      message: json['message'] as String? ?? 'Unknown response',
      citizenData: json['data'] != null
          ? CitizenData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
      transactionId: json['transaction_id'] as String?,
      verifiedAt: json['verified_at'] != null
          ? DateTime.tryParse(json['verified_at'] as String)
          : null,
      errorDetails: json['error_details'] as String?,
    );
  }

  static VerificationStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'verified':
      case 'success':
        return VerificationStatus.verified;
      case 'failed':
      case 'mismatch':
        return VerificationStatus.failed;
      case 'not_found':
      case 'notfound':
        return VerificationStatus.notFound;
      case 'pending':
        return VerificationStatus.pending;
      default:
        return VerificationStatus.error;
    }
  }

  /// Whether verification was successful
  bool get isVerified => status == VerificationStatus.verified;

  @override
  String toString() {
    return 'VerificationResponse(status: $status, message: $message, transactionId: $transactionId)';
  }
}

/// Citizen data from NADRA
@immutable
class CitizenData {
  /// CNIC number
  final String cnicNumber;

  /// Full name
  final String fullName;

  /// Father's name
  final String? fatherName;

  /// Date of birth
  final String? dateOfBirth;

  /// Gender (M/F)
  final String? gender;

  /// Issue date
  final String? issueDate;

  /// Expiry date
  final String? expiryDate;

  /// Present address
  final String? presentAddress;

  /// Permanent address
  final String? permanentAddress;

  /// Photo (base64 encoded)
  final String? photo;

  const CitizenData({
    required this.cnicNumber,
    required this.fullName,
    this.fatherName,
    this.dateOfBirth,
    this.gender,
    this.issueDate,
    this.expiryDate,
    this.presentAddress,
    this.permanentAddress,
    this.photo,
  });

  /// Creates CitizenData from JSON
  factory CitizenData.fromJson(Map<String, dynamic> json) {
    return CitizenData(
      cnicNumber: json['cnic_number'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      fatherName: json['father_name'] as String?,
      dateOfBirth: json['date_of_birth'] as String?,
      gender: json['gender'] as String?,
      issueDate: json['issue_date'] as String?,
      expiryDate: json['expiry_date'] as String?,
      presentAddress: json['present_address'] as String?,
      permanentAddress: json['permanent_address'] as String?,
      photo: json['photo'] as String?,
    );
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'cnic_number': cnicNumber,
      'full_name': fullName,
      if (fatherName != null) 'father_name': fatherName,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
      if (gender != null) 'gender': gender,
      if (issueDate != null) 'issue_date': issueDate,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (presentAddress != null) 'present_address': presentAddress,
      if (permanentAddress != null) 'permanent_address': permanentAddress,
      if (photo != null) 'photo': photo,
    };
  }

  @override
  String toString() {
    return 'CitizenData(cnicNumber: $cnicNumber, fullName: $fullName)';
  }
}
