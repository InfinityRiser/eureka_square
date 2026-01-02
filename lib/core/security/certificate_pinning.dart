import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';

/// Certificate Pinning Service for enhanced security
/// Prevents man-in-the-middle attacks by validating server certificates
class CertificatePinningService {
  static final CertificatePinningService _instance = CertificatePinningService._internal();
  factory CertificatePinningService() => _instance;
  CertificatePinningService._internal();

  /// SHA-256 fingerprints of trusted certificates
  /// Generate with: openssl s_client -servername YOUR_DOMAIN -connect YOUR_DOMAIN:443 | openssl x509 -pubkey -noout | openssl pkey -pubin -outform der | openssl dgst -sha256 -binary | openssl enc -base64
  static const Map<String, List<String>> _trustedFingerprints = {
    // Your production API domain
    'api.yourdomain.com': [
      'YOUR_PRIMARY_CERTIFICATE_SHA256_FINGERPRINT',
      'YOUR_BACKUP_CERTIFICATE_SHA256_FINGERPRINT', // Backup for rotation
    ],

    // Firebase domains (examples - get actual fingerprints)
    'firebaseapp.com': ['FIREBASE_CERTIFICATE_FINGERPRINT'],
  };

  /// Create HTTP client with certificate pinning
  HttpClient createSecureHttpClient() {
    final client = HttpClient();

    client.badCertificateCallback = (cert, host, port) {
      if (!kReleaseMode) {
        // Skip pinning in debug mode
        debugPrint('⚠️ Certificate pinning disabled in debug mode');
        return true;
      }

      return _validateCertificate(cert, host);
    };

    return client;
  }

  /// Validate certificate against pinned fingerprints
  bool _validateCertificate(X509Certificate cert, String host) {
    try {
      // Get trusted fingerprints for this host
      final trustedFingerprints = _getTrustedFingerprints(host);

      if (trustedFingerprints.isEmpty) {
        debugPrint('⚠️ No pinned certificates for host: $host');
        return false; // Strict: deny if no pins configured
      }

      // Calculate certificate fingerprint
      final certFingerprint = _calculateFingerprint(cert);

      // Check if fingerprint matches any trusted fingerprint
      final isValid = trustedFingerprints.contains(certFingerprint);

      if (!isValid) {
        debugPrint('❌ Certificate pinning failed for $host');
        debugPrint('   Expected one of: $trustedFingerprints');
        debugPrint('   Got: $certFingerprint');
      } else {
        debugPrint('✅ Certificate pinning validated for $host');
      }

      return isValid;
    } catch (e) {
      debugPrint('❌ Certificate validation error: $e');
      return false;
    }
  }

  /// Calculate SHA-256 fingerprint of certificate
  String _calculateFingerprint(X509Certificate cert) {
    final bytes = cert.der;
    final digest = sha256.convert(bytes);
    return base64.encode(digest.bytes);
  }

  /// Get trusted fingerprints for a host
  List<String> _getTrustedFingerprints(String host) {
    // Check exact match
    if (_trustedFingerprints.containsKey(host)) {
      return _trustedFingerprints[host]!;
    }

    // Check wildcard match (e.g., *.domain.com)
    for (final entry in _trustedFingerprints.entries) {
      if (_matchesWildcard(host, entry.key)) {
        return entry.value;
      }
    }

    return [];
  }

  /// Check if host matches wildcard pattern
  bool _matchesWildcard(String host, String pattern) {
    if (pattern.startsWith('*.')) {
      final domain = pattern.substring(2);
      return host.endsWith(domain);
    }
    return false;
  }

  /// Configure Dio with certificate pinning
  void configureDio(Dio dio) {
    if (kReleaseMode) {
      (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
        return createSecureHttpClient();
      };
      debugPrint('✅ Certificate pinning enabled for Dio');
    } else {
      debugPrint('⚠️ Certificate pinning disabled in debug mode');
    }
  }
}

/// Extension to easily use certificate pinning
extension SecureDio on Dio {
  /// Enable certificate pinning for this Dio instance
  void enableCertificatePinning() {
    CertificatePinningService().configureDio(this);
  }
}

/// Usage Examples:
/// 
/// ```dart
/// // In your API client initialization:
/// final dio = Dio();
/// dio.enableCertificatePinning();
/// 
/// // Or manually:
/// final dio = Dio();
/// CertificatePinningService().configureDio(dio);
/// 
/// // Generate fingerprints:
/// // openssl s_client -servername api.yourdomain.com -connect api.yourdomain.com:443 | \
/// // openssl x509 -pubkey -noout | \
/// // openssl pkey -pubin -outform der | \
/// // openssl dgst -sha256 -binary | \
/// // openssl enc -base64
/// ```
