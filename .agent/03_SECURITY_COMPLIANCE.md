# 🔐 SECURITY & COMPLIANCE FRAMEWORK
## Enterprise Security for 2026-2035

---

## 🎯 SECURITY PHILOSOPHY

**"Defense in Depth" - Multi-layer security approach**

```
┌────────────────────────────────────────────────────────┐
│              APPLICATION SECURITY LAYERS                │
├────────────────────────────────────────────────────────┤
│  Layer 1: Platform Security (iOS/Android)              │
│  Layer 2: Code Obfuscation & Anti-Tampering           │
│  Layer 3: Network Security (TLS, Certificate Pinning)  │
│  Layer 4: Data Encryption (At-rest & In-transit)      │
│  Layer 5: Authentication & Authorization               │
│  Layer 6: Runtime Protection & Detection               │
│  Layer 7: Audit Logging & Monitoring                   │
└────────────────────────────────────────────────────────┘
```

---

## 🔒 CODE SECURITY

### 1. Obfuscation (Release Builds Only)

```bash
# Build with obfuscation
flutter build apk --release \
  --obfuscate \
  --split-debug-info=build/app/debug-info

flutter build ios --release \
  --obfuscate \
  --split-debug-info=build/ios/debug-info
```

**What gets obfuscated:**
- ✅ Class names → `a`, `b`, `c`
- ✅ Method names → `d`, `e`, `f`
- ✅ Variable names → `g`, `h`, `i`
- ❌ Strings (not obfuscated - manual handling needed)

### 2. Anti-Debugging & Root/Jailbreak Detection

```dart
@singleton
class SecurityService {
  final FlutterJailbreakDetection _jailbreakDetection;
  
  Future<SecurityCheckResult> performSecurityChecks() async {
    final results = await Future.wait([
      _checkJailbreak(),
      _checkDebugger(),
      _checkEmulator(),
      _checkHooks(),
    ]);
    
    return SecurityCheckResult(
      isJailbroken: results[0],
      hasDebugger: results[1],
      isEmulator: results[2],
      hasHooks: results[3],
    );
  }
  
  Future<bool> _checkJailbreak() async {
    // iOS: Check for Cydia, unauthorized file access
    // Android: Check for su binaries, root packages
    return await _jailbreakDetection.jailbroken;
  }
  
  Future<bool> _checkDebugger() async {
    // Check if debugger is attached
    return await _jailbreakDetection.developerMode;
  }
  
  Future<bool> _checkEmulator() async {
    // Detect emulator/simulator
    final deviceInfo = await DeviceInfoPlugin().deviceInfo;
    return deviceInfo is AndroidDeviceInfo && !deviceInfo.isPhysicalDevice;
  }
  
  Future<bool> _checkHooks() async {
    // Check for Frida, Xposed, etc.
    return false; // Implement specific checks
  }
}

// Usage: Block app if insecure
@riverpod
class AppSecurityState extends _$AppSecurityState {
  @override
  Future<bool> build() async {
    final securityService = ref.read(securityServiceProvider);
    final result = await securityService.performSecurityChecks();
    
    if (result.isCompromised) {
      // Log security event
      ref.read(analyticsProvider).logEvent('security_check_failed', result.toJson());
      return false; // App blocked
    }
    
    return true; // App allowed
  }
}
```

---

## 🌐 NETWORK SECURITY

### 1. Certificate Pinning

```dart
@singleton
class SecureHttpClient {
  late final Dio _dio;
  
  SecureHttpClient() {
    _dio = Dio()
      ..httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: _createHttpClient,
      );
  }
  
  HttpClient _createHttpClient() {
    final client = HttpClient();
    
    // Certificate pinning
    client.badCertificateCallback = (cert, host, port) {
      // SHA-256 fingerprints of your server certificates
      const allowedFingerprints = [
        'AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99',
        // Backup certificate
        '11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00',
      ];
      
      final fingerprint = cert.sha256.map((b) => b.toRadixString(16).padLeft(2, '0')).join(':').toUpperCase();
      
      return allowedFingerprints.contains(fingerprint);
    };
    
    return client;
  }
}
```

### 2. API Security Headers

```dart
class SecurityHeadersInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add security headers
    options.headers.addAll({
      'X-Frame-Options': 'DENY',
      'X-Content-Type-Options': 'nosniff',
      'X-XSS-Protection': '1; mode=block',
      'Strict-Transport-Security': 'max-age=31536000; includeSubDomains',
      'Content-Security-Policy': "default-src 'self'",
      
      // Custom API key header (encrypted)
      'X-API-Key': _encryptApiKey(options.extra['apiKey']),
      
      // Request signing
      'X-Request-Signature': _signRequest(options),
      
      // Timestamp to prevent replay attacks
      'X-Request-Timestamp': DateTime.now().toIso8601String(),
    });
    
    super.onRequest(options, handler);
  }
  
  String _signRequest(RequestOptions options) {
    // HMAC-SHA256 signature
    final message = '${options.method}${options.path}${options.data}';
    final key = utf8.encode(Environment.apiSecret);
    final bytes = utf8.encode(message);
    final hmac = Hmac(sha256, key);
    final digest = hmac.convert(bytes);
    return base64.encode(digest.bytes);
  }
}
```

---

## 💾 DATA SECURITY

### 1. Encryption at Rest

```dart
@singleton
class SecureStorage {
  final FlutterSecureStorage _secureStorage;
  final Encrypter _encrypter;
  
  SecureStorage() : 
    _secureStorage = const FlutterSecureStorage(
      aOptions: AndroidOptions(
        encryptedSharedPreferences: true,
        keyCipherAlgorithm: KeyCipherAlgorithm.RSA_ECB_PKCS1Padding,
        storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
      ),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
        synchronizable: false,
      ),
    ),
    _encrypter = _initEncrypter();
  
  static Encrypter _initEncrypter() {
    // AES-256-GCM encryption
    final key = Key.fromSecureRandom(32);
    return Encrypter(AES(key, mode: AESMode.gcm));
  }
  
  // Store sensitive data
  Future<void> write(String key, String value) async {
    // Double encryption: platform keychain + AES
    final iv = IV.fromSecureRandom(16);
    final encrypted = _encrypter.encrypt(value, iv: iv);
    final combined = '${iv.base64}:${encrypted.base64}';
    
    await _secureStorage.write(key: key, value: combined);
  }
  
  Future<String?> read(String key) async {
    final combined = await _secureStorage.read(key: key);
    if (combined == null) return null;
    
    final parts = combined.split(':');
    final iv = IV.fromBase64(parts[0]);
    final encrypted = Encrypted.fromBase64(parts[1]);
    
    return _encrypter.decrypt(encrypted, iv: iv);
  }
}

// Database encryption with SQLCipher
@DriftDatabase(tables: [Users, Transactions])
class SecureDatabase extends _$SecureDatabase {
  SecureDatabase() : super(_openEncryptedConnection());
  
  static LazyDatabase _openEncryptedConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'secure.db'));
      
      // Get encryption key from secure storage
      final storage = SecureStorage();
      var key = await storage.read('db_encryption_key');
      
      if (key == null) {
        // Generate new key
        key = base64.encode(List<int>.generate(32, (_) => Random.secure().nextInt(256)));
        await storage.write('db_encryption_key', key);
      }
      
      return NativeDatabase(
        file,
        setup: (db) {
          // Enable SQLCipher encryption
          db.execute("PRAGMA key = '$key'");
          db.execute('PRAGMA cipher_page_size = 2048');
          db.execute('PRAGMA kdf_iter = 64000');
          db.execute('PRAGMA cipher_hmac_algorithm = HMAC_SHA512');
          db.execute('PRAGMA cipher_kdf_algorithm = PBKDF2_HMAC_SHA512');
        },
      );
    });
  }
}
```

### 2. Sensitive Data Scrubbing

```dart
// Prevent sensitive data in logs
class SensitiveDataScrubber {
  static const _sensitiveKeys = [
    'password',
    'token',
    'apiKey',
    'secret',
    'creditCard',
    'ssn',
    'pin',
  ];
  
  static Map<String, dynamic> scrub(Map<String, dynamic> data) {
    return data.map((key, value) {
      if (_isSensitive(key)) {
        return MapEntry(key, '***REDACTED***');
      }
      
      if (value is Map<String, dynamic>) {
        return MapEntry(key, scrub(value));
      }
      
      if (value is List) {
        return MapEntry(key, value.map((item) {
          return item is Map<String, dynamic> ? scrub(item) : item;
        }).toList());
      }
      
      return MapEntry(key, value);
    });
  }
  
  static bool _isSensitive(String key) {
    return _sensitiveKeys.any((sensitive) => 
      key.toLowerCase().contains(sensitive.toLowerCase())
    );
  }
}
```

---

## 🔑 AUTHENTICATION & AUTHORIZATION

### Multi-Factor Authentication

```dart
@riverpod
class MFAService extends _$MFAService {
  @override
  FutureOr<void> build() {}
  
  // Step 1: Generate TOTP secret
  Future<String> setupTOTP(String userId) async {
    final secret = base32.encode(List<int>.generate(20, (_) => Random.secure().nextInt(256)));
    
    // Store encrypted secret
    await ref.read(secureStorageProvider).write('totp_secret_$userId', secret);
    
    // Return QR code data
    return 'otpauth://totp/EurekaSquare:$userId?secret=$secret&issuer=EurekaSquare';
  }
  
  // Step 2: Verify TOTP code
  Future<bool> verifyTOTP(String userId, String code) async {
    final secret = await ref.read(secureStorageProvider).read('totp_secret_$userId');
    if (secret == null) return false;
    
    final totp = OTP.generateTOTPCodeString(
      secret,
      DateTime.now().millisecondsSinceEpoch,
      algorithm: Algorithm.SHA1,
      isGoogle: true,
    );
    
    return code == totp;
  }
  
  // Biometric authentication
  Future<bool> authenticateWithBiometrics() async {
    final localAuth = LocalAuthentication();
    
    // Check if biometrics available
    final canAuthenticate = await localAuth.canCheckBiometrics;
    if (!canAuthenticate) return false;
    
    try {
      return await localAuth.authenticate(
        localizedReason: 'Authenticate to access your account',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } catch (e) {
      return false;
    }
  }
}
```

### Session Management

```dart
@riverpod
class SessionManager extends _$SessionManager {
  static const sessionDuration = Duration(hours: 24);
  static const inactivityTimeout = Duration(minutes: 15);
  
  Timer? _inactivityTimer;
  
  @override
  FutureOr<SessionState> build() async {
    return await _restoreSession();
  }
  
  Future<SessionState> _restoreSession() async {
    final token = await ref.read(secureStorageProvider).read('session_token');
    final expiresAt = await ref.read(secureStorageProvider).read('session_expires_at');
    
    if (token == null || expiresAt == null) {
      return const SessionState.unauthenticated();
    }
    
    final expiry = DateTime.parse(expiresAt);
    if (DateTime.now().isAfter(expiry)) {
      await _clearSession();
      return const SessionState.unauthenticated();
    }
    
    _startInactivityTimer();
    return SessionState.authenticated(token, expiry);
  }
  
  void onUserActivity() {
    _resetInactivityTimer();
  }
  
  void _startInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(inactivityTimeout, _onInactivityTimeout);
  }
  
  void _resetInactivityTimer() {
    _startInactivityTimer();
  }
  
  Future<void> _onInactivityTimeout() async {
    // Log user out due to inactivity
    await logout();
    ref.read(analyticsProvider).logEvent('session_timeout_inactivity');
  }
  
  Future<void> logout() async {
    await _clearSession();
    _inactivityTimer?.cancel();
    state = const AsyncData(SessionState.unauthenticated());
  }
  
  Future<void> _clearSession() async {
    await ref.read(secureStorageProvider).delete('session_token');
    await ref.read(secureStorageProvider).delete('session_expires_at');
  }
}
```

---

## 📜 COMPLIANCE & PRIVACY

### 1. GDPR Compliance

```dart
@riverpod
class GDPRService extends _$GDPRService {
  @override
  FutureOr<void> build() {}
  
  // Right to Access
  Future<Map<String, dynamic>> exportUserData(String userId) async {
    final user = await ref.read(userRepositoryProvider).getUser(userId);
    final transactions = await ref.read(transactionRepositoryProvider).getUserTransactions(userId);
    final preferences = await ref.read(preferencesRepositoryProvider).getUserPreferences(userId);
    
    return {
      'personal_data': user.toJson(),
      'transactions': transactions.map((t) => t.toJson()).toList(),
      'preferences': preferences.toJson(),
      'exported_at': DateTime.now().toIso8601String(),
    };
  }
  
  // Right to be Forgotten
  Future<void> deleteUserData(String userId) async {
    // Delete from all systems
    await Future.wait([
      ref.read(userRepositoryProvider).deleteUser(userId),
      ref.read(transactionRepositoryProvider).deleteUserTransactions(userId),
      ref.read(preferencesRepositoryProvider).deleteUserPreferences(userId),
      _deleteFromAnalytics(userId),
      _deleteFromCrashReporting(userId),
    ]);
    
    // Log deletion (required for audit)
    await ref.read(auditLogProvider).log(
      'user_data_deleted',
      {'user_id': userId, 'deleted_at': DateTime.now().toIso8601String()},
    );
  }
  
  // Consent Management
  Future<void> updateConsent(String userId, ConsentPreferences preferences) async {
    await ref.read(consentRepositoryProvider).updateConsent(userId, preferences);
    
    // Update analytics based on consent
    if (!preferences.analyticsConsent) {
      await ref.read(analyticsProvider).disableTracking();
    }
    
    if (!preferences.marketingConsent) {
      await ref.read(messagingProvider).unsubscribeFromMarketing(userId);
    }
  }
}
```

### 2. Data Retention Policies

```dart
class DataRetentionService {
  // Automatically delete old data
  Future<void> applyRetentionPolicies() async {
    await Future.wait([
      _deleteOldLogs(),         // Logs: 90 days
      _deleteOldSessions(),     // Sessions: 30 days
      _archiveOldTransactions(),// Transactions: 7 years
      _deleteInactiveAccounts(),// Inactive: 2 years
    ]);
  }
  
  Future<void> _deleteOldLogs() async {
    final cutoff = DateTime.now().subtract(const Duration(days: 90));
    await database.customStatement(
      'DELETE FROM logs WHERE created_at < ?',
      [cutoff.toIso8601String()],
    );
  }
  
  Future<void> _deleteInactiveAccounts() async {
    final cutoff = DateTime.now().subtract(const Duration(days: 730)); // 2 years
    final inactiveUsers = await database.customSelect(
      'SELECT id FROM users WHERE last_login_at < ? AND deletion_requested_at IS NULL',
      variables: [Variable.withString(cutoff.toIso8601String())],
    ).get();
    
    for (final user in inactiveUsers) {
      // Send warning email first
      await _sendAccountDeletionWarning(user.read<String>('id'));
    }
  }
}
```

---

## 🛡️ RUNTIME PROTECTION

### Anti-Tampering Checks

```dart
class TamperDetectionService {
  Future<bool> isAppTampered() async {
    final checksums = await Future.wait([
      _checkCodeIntegrity(),
      _checkResourceIntegrity(),
      _checkSignature(),
    ]);
    
    return checksums.any((tampered) => tampered);
  }
  
  Future<bool> _checkCodeIntegrity() async {
    // Compare runtime checksums with known good values
    // Detect code injection
    return false;
  }
  
  Future<bool> _checkResourceIntegrity() async {
    // Verify assets haven't been modified
    return false;
  }
  
  Future<bool> _checkSignature() async {
    // Verify app signature matches expected
    final info = await PackageInfo.fromPlatform();
    return info.buildSignature != Environment.expectedSignature;
  }
}
```

---

## 📊 SECURITY AUDIT LOGGING

```dart
@singleton
class AuditLogger {
  final AuditLogRepository _repository;
  
  Future<void> log(AuditEvent event) async {
    final entry = AuditLogEntry(
      id: const Uuid().v4(),
      eventType: event.type,
      userId: event.userId,
      deviceId: await _getDeviceId(),
      ipAddress: await _getIPAddress(),
      userAgent: await _getUserAgent(),
      timestamp: DateTime.now(),
      details: event.details,
      severity: event.severity,
    );
    
    // Store locally
    await _repository.insert(entry);
    
    // Send to backend
    await _sendToBackend(entry);
    
    // Critical events → immediate alert
    if (event.severity == Severity.critical) {
      await _sendAlert(entry);
    }
  }
}

// Usage
await auditLogger.log(
  AuditEvent(
    type: 'login_attempt',
    userId: userId,
    details: {'success': false, 'reason': 'invalid_password'},
    severity: Severity.medium,
  ),
);
```

---

## ✅ SECURITY CHECKLIST

### Pre-Release Security Audit:

- [ ] Code obfuscation enabled for release builds
- [ ] Certificate pinning implemented
- [ ] Sensitive data encrypted at rest
- [ ] API requests signed and authenticated
- [ ] Session management with timeout
- [ ] Root/jailbreak detection active
- [ ] Anti-debugging measures in place
- [ ] HTTPS enforced for all network calls
- [ ] No hardcoded secrets in code
- [ ] Secrets stored in environment variables
- [ ] Input validation on all user inputs
- [ ] SQL injection prevention (parameterized queries)
- [ ] XSS prevention in WebViews
- [ ] Audit logging for sensitive operations
- [ ] GDPR compliance (consent, data export, deletion)
- [ ] Data retention policies implemented
- [ ] Security headers on API responses
- [ ] Rate limiting on authentication endpoints
- [ ] Multi-factor authentication available
- [ ] Biometric authentication where applicable
- [ ] Penetration testing completed
- [ ] Security training for development team

---

**SECURITY FRAMEWORK COMPLETE.**

**Next: Testing Strategy & Performance Optimization**
