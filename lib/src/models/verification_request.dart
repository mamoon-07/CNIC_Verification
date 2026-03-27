import 'package:meta/meta.dart';

/// Request model for NADRA CNIC verification
@immutable
class VerificationRequest {
  /// CNIC number without dashes (13 digits)
  final String cnicNumber;

  /// Contact number for verification (optional)
  final String? contactNumber;

  /// Date of birth in YYYY-MM-DD format (optional)
  final String? dateOfBirth;

  /// Full name for verification (optional)
  final String? fullName;

  /// Issue date of CNIC (optional)
  final String? issueDate;

  const VerificationRequest({
    required this.cnicNumber,
    this.contactNumber,
    this.dateOfBirth,
    this.fullName,
    this.issueDate,
  });

  /// Validates the CNIC number format
  bool get isValidCnic {
    // CNIC should be 13 digits
    if (cnicNumber.length != 13) return false;
    // Should contain only digits
    return RegExp(r'^\d{13}$').hasMatch(cnicNumber);
  }

  /// Formats CNIC with dashes (xxxxx-xxxxxxx-x)
  String get formattedCnic {
    if (cnicNumber.length == 13) {
      return '${cnicNumber.substring(0, 5)}-${cnicNumber.substring(5, 12)}-${cnicNumber.substring(12)}';
    }
    return cnicNumber;
  }

  /// Converts request to JSON
  Map<String, dynamic> toJson() {
    return {
      'citizen_number': cnicNumber,
      if (contactNumber != null) 'contact_number': contactNumber,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth,
      if (fullName != null) 'full_name': fullName,
      if (issueDate != null) 'issue_date': issueDate,
    };
  }

  @override
  String toString() {
    return 'VerificationRequest(cnicNumber: $formattedCnic, contactNumber: $contactNumber)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is VerificationRequest &&
        other.cnicNumber == cnicNumber &&
        other.contactNumber == contactNumber &&
        other.dateOfBirth == dateOfBirth &&
        other.fullName == fullName &&
        other.issueDate == issueDate;
  }

  @override
  int get hashCode {
    return cnicNumber.hashCode ^
        contactNumber.hashCode ^
        dateOfBirth.hashCode ^
        fullName.hashCode ^
        issueDate.hashCode;
  }
}
