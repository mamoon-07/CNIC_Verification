/// A Flutter package for integrating NADRA Verisys API for Pakistani CNIC
/// verification, biometric validation, and KYC compliance.
///
/// This package provides a simple and type-safe way to verify Pakistani
/// national identity cards (CNICs) through NADRA's Verisys service.
///
/// ## Features
///
/// * CNIC verification with NADRA database
/// * Biometric verification support
/// * Type-safe models and error handling
/// * Production and sandbox environment support
/// * Transaction history tracking
///
/// ## Getting Started
///
/// ```dart
/// import 'package:nadra_verisys_flutter/nadra_verisys_flutter.dart';
///
/// // Initialize client
/// final client = VerisysClient(
///   apiKey: 'your-api-key',
///   useSandbox: true, // Use sandbox for testing
/// );
///
/// // Verify CNIC
/// final request = VerificationRequest(
///   cnicNumber: '1234567890123',
///   fullName: 'John Doe',
/// );
///
/// final response = await client.verifyCnic(request);
///
/// if (response.isVerified) {
///   print('Verification successful!');
///   print('Name: ${response.citizenData?.fullName}');
/// }
/// ```
library;

// Export models
export 'src/models/verification_request.dart';
export 'src/models/verification_response.dart';
export 'src/models/verisys_exception.dart';

// Export services
export 'src/services/verisys_client.dart';
