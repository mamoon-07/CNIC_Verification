import 'package:flutter_test/flutter_test.dart';
import 'package:nadra_verisys_flutter/nadra_verisys_flutter.dart';

void main() {
  group('VerificationRequest', () {
    test('validates CNIC format correctly', () {
      // Valid CNIC
      final validRequest = VerificationRequest(
        cnicNumber: '1234567890123',
      );
      expect(validRequest.isValidCnic, true);

      // Invalid CNIC - too short
      final invalidRequest1 = VerificationRequest(
        cnicNumber: '12345',
      );
      expect(invalidRequest1.isValidCnic, false);

      // Invalid CNIC - contains letters
      final invalidRequest2 = VerificationRequest(
        cnicNumber: '12345678901AB',
      );
      expect(invalidRequest2.isValidCnic, false);
    });

    test('formats CNIC with dashes correctly', () {
      final request = VerificationRequest(
        cnicNumber: '4210112345678',
      );
      expect(request.formattedCnic, '42101-1234567-8');
    });

    test('converts to JSON correctly', () {
      final request = VerificationRequest(
        cnicNumber: '1234567890123',
        fullName: 'Test User',
        dateOfBirth: '1990-01-01',
      );

      final json = request.toJson();
      expect(json['citizen_number'], '1234567890123');
      expect(json['full_name'], 'Test User');
      expect(json['date_of_birth'], '1990-01-01');
    });
  });

  group('VerificationResponse', () {
    test('parses JSON correctly', () {
      final json = {
        'status': 'verified',
        'message': 'Verification successful',
        'transaction_id': 'TXN123',
        'data': {
          'cnic_number': '1234567890123',
          'full_name': 'Test User',
          'father_name': 'Test Father',
          'date_of_birth': '1990-01-01',
          'gender': 'M',
        }
      };

      final response = VerificationResponse.fromJson(json);
      expect(response.status, VerificationStatus.verified);
      expect(response.message, 'Verification successful');
      expect(response.transactionId, 'TXN123');
      expect(response.isVerified, true);
      expect(response.citizenData?.fullName, 'Test User');
    });

    test('handles different status values', () {
      final verifiedJson = {'status': 'verified', 'message': 'Success'};
      expect(VerificationResponse.fromJson(verifiedJson).status,
          VerificationStatus.verified);

      final failedJson = {'status': 'failed', 'message': 'Failed'};
      expect(VerificationResponse.fromJson(failedJson).status,
          VerificationStatus.failed);

      final notFoundJson = {'status': 'not_found', 'message': 'Not found'};
      expect(VerificationResponse.fromJson(notFoundJson).status,
          VerificationStatus.notFound);

      final errorJson = {'status': 'unknown', 'message': 'Error'};
      expect(VerificationResponse.fromJson(errorJson).status,
          VerificationStatus.error);
    });
  });

  group('CitizenData', () {
    test('parses from JSON correctly', () {
      final json = {
        'cnic_number': '1234567890123',
        'full_name': 'Test User',
        'father_name': 'Test Father',
        'date_of_birth': '1990-01-01',
        'gender': 'M',
        'present_address': 'Test Address',
      };

      final citizenData = CitizenData.fromJson(json);
      expect(citizenData.cnicNumber, '1234567890123');
      expect(citizenData.fullName, 'Test User');
      expect(citizenData.fatherName, 'Test Father');
      expect(citizenData.dateOfBirth, '1990-01-01');
      expect(citizenData.gender, 'M');
      expect(citizenData.presentAddress, 'Test Address');
    });

    test('converts to JSON correctly', () {
      final citizenData = CitizenData(
        cnicNumber: '1234567890123',
        fullName: 'Test User',
        fatherName: 'Test Father',
        gender: 'M',
      );

      final json = citizenData.toJson();
      expect(json['cnic_number'], '1234567890123');
      expect(json['full_name'], 'Test User');
      expect(json['father_name'], 'Test Father');
      expect(json['gender'], 'M');
    });
  });

  group('VerisysException', () {
    test('creates exception with message', () {
      final exception = VerisysException(message: 'Test error');
      expect(exception.message, 'Test error');
      expect(exception.toString(), 'VerisysException: Test error');
    });

    test('creates exception with status code', () {
      final exception = VerisysException(
        message: 'Authentication failed',
        statusCode: 401,
      );
      expect(exception.statusCode, 401);
      expect(exception.toString(),
          'VerisysException [401]: Authentication failed');
    });
  });

  group('VerisysClient', () {
    test('initializes with correct URLs', () {
      // Sandbox mode
      final sandboxClient = VerisysClient(
        apiKey: 'test-key',
        useSandbox: true,
      );
      expect(sandboxClient.baseUrl,
          'https://sandbox.verisys.nadra.gov.pk/api');
      expect(sandboxClient.useSandbox, true);

      // Production mode
      final prodClient = VerisysClient(
        apiKey: 'test-key',
        useSandbox: false,
      );
      expect(prodClient.baseUrl, 'https://verisys.nadra.gov.pk/api');
      expect(prodClient.useSandbox, false);
    });

    test('accepts custom base URL', () {
      final client = VerisysClient(
        apiKey: 'test-key',
        baseUrl: 'https://custom.api.url',
      );
      expect(client.baseUrl, 'https://custom.api.url');
    });

    test('throws exception for invalid CNIC', () async {
      final client = VerisysClient(
        apiKey: 'test-key',
        useSandbox: true,
      );

      final request = VerificationRequest(
        cnicNumber: '123', // Invalid CNIC
      );

      expect(
        () => client.verifyCnic(request),
        throwsA(isA<VerisysException>()),
      );
    });
  });
}
