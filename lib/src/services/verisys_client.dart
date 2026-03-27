import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/verification_request.dart';
import '../models/verification_response.dart';
import '../models/verisys_exception.dart';

/// NADRA Verisys API client for identity verification
class VerisysClient {
  /// API base URL (production or sandbox)
  final String baseUrl;

  /// API access token/key
  final String apiKey;

  /// API secret (if required)
  final String? apiSecret;

  /// HTTP client for making requests
  final http.Client _httpClient;

  /// Request timeout duration
  final Duration timeout;

  /// Whether to use sandbox environment
  final bool useSandbox;

  VerisysClient({
    required this.apiKey,
    this.apiSecret,
    String? baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 30),
    this.useSandbox = false,
  })  : baseUrl = baseUrl ??
            (useSandbox
                ? 'https://sandbox.verisys.nadra.gov.pk/api'
                : 'https://verisys.nadra.gov.pk/api'),
        _httpClient = httpClient ?? http.Client();

  /// Verifies a CNIC with NADRA database
  ///
  /// [request] The verification request containing CNIC and optional data
  /// Returns [VerificationResponse] with verification result
  /// Throws [VerisysException] on error
  Future<VerificationResponse> verifyCnic(VerificationRequest request) async {
    // Validate CNIC format
    if (!request.isValidCnic) {
      throw VerisysException(
        message: 'Invalid CNIC format. Must be 13 digits.',
      );
    }

    try {
      final response = await _httpClient
          .post(
            Uri.parse('$baseUrl/verify'),
            headers: _buildHeaders(),
            body: jsonEncode(request.toJson()),
          )
          .timeout(timeout);

      return _handleResponse(response);
    } on http.ClientException catch (e) {
      throw VerisysException(
        message: 'Network error: ${e.message}',
        originalError: e,
      );
    } catch (e) {
      throw VerisysException(
        message: 'Verification failed: $e',
        originalError: e,
      );
    }
  }

  /// Verifies CNIC with biometric data
  ///
  /// [cnicNumber] The CNIC number to verify
  /// [fingerprint] Base64 encoded fingerprint data
  /// Returns [VerificationResponse] with verification result
  Future<VerificationResponse> verifyWithBiometric({
    required String cnicNumber,
    required String fingerprint,
  }) async {
    try {
      final response = await _httpClient
          .post(
            Uri.parse('$baseUrl/verify-biometric'),
            headers: _buildHeaders(),
            body: jsonEncode({
              'citizen_number': cnicNumber,
              'fingerprint': fingerprint,
            }),
          )
          .timeout(timeout);

      return _handleResponse(response);
    } catch (e) {
      throw VerisysException(
        message: 'Biometric verification failed: $e',
        originalError: e,
      );
    }
  }

  /// Gets verification history for a transaction
  ///
  /// [transactionId] The transaction ID to query
  /// Returns [VerificationResponse] with transaction details
  Future<VerificationResponse> getVerificationHistory(
      String transactionId) async {
    try {
      final response = await _httpClient
          .get(
            Uri.parse('$baseUrl/verification/$transactionId'),
            headers: _buildHeaders(),
          )
          .timeout(timeout);

      return _handleResponse(response);
    } catch (e) {
      throw VerisysException(
        message: 'Failed to fetch verification history: $e',
        originalError: e,
      );
    }
  }

  /// Builds HTTP headers with authentication
  Map<String, String> _buildHeaders() {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $apiKey',
    };

    if (apiSecret != null) {
      headers['X-API-Secret'] = apiSecret!;
    }

    return headers;
  }

  /// Handles HTTP response and converts to VerificationResponse
  VerificationResponse _handleResponse(http.Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return VerificationResponse.fromJson(data);
    } else if (response.statusCode == 401) {
      throw VerisysException(
        message: 'Authentication failed. Check your API credentials.',
        statusCode: response.statusCode,
      );
    } else if (response.statusCode == 403) {
      throw VerisysException(
        message: 'Access forbidden. Check your API permissions.',
        statusCode: response.statusCode,
      );
    } else if (response.statusCode == 429) {
      throw VerisysException(
        message: 'Rate limit exceeded. Please try again later.',
        statusCode: response.statusCode,
      );
    } else if (response.statusCode >= 500) {
      throw VerisysException(
        message: 'Server error. Please try again later.',
        statusCode: response.statusCode,
      );
    } else {
      // Try to parse error message from response
      try {
        final Map<String, dynamic> error = jsonDecode(response.body);
        throw VerisysException(
          message: error['message'] ?? 'Verification failed',
          statusCode: response.statusCode,
        );
      } catch (_) {
        throw VerisysException(
          message: 'Verification failed with status ${response.statusCode}',
          statusCode: response.statusCode,
        );
      }
    }
  }

  /// Closes the HTTP client
  void dispose() {
    _httpClient.close();
  }
}
