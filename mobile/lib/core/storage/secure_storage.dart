import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';
import '../config/app_config.dart';

class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  final FlutterSecureStorage _storage;
  final _uuid = const Uuid();

  // ── Tokens (account-session scoped, cleared on logout) ────────────────────
  Future<void> saveAccessToken(String token) =>
      _storage.write(key: AppConfig.accessTokenKey, value: token);

  Future<String?> getAccessToken() =>
      _storage.read(key: AppConfig.accessTokenKey);

  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: AppConfig.refreshTokenKey, value: token);

  Future<String?> getRefreshToken() =>
      _storage.read(key: AppConfig.refreshTokenKey);

  Future<void> clearTokens() async {
    await _storage.delete(key: AppConfig.accessTokenKey);
    await _storage.delete(key: AppConfig.refreshTokenKey);
  }

  // ── Context token (scoped by employeeId + JTI) ────────────────────────────
  static String _scopedContextKey(String employeeId, String jti) =>
      '${AppConfig.contextTokenPrefix}${employeeId}_$jti';

  static String _legacyContextKey(String jti) =>
      '${AppConfig.contextTokenPrefix}$jti';

  Future<void> saveContextToken(
    String jti,
    String token, {
    String? employeeId,
  }) {
    final key = employeeId != null
        ? _scopedContextKey(employeeId, jti)
        : _legacyContextKey(jti);
    return _storage.write(key: key, value: token);
  }

  Future<String?> getContextToken(
    String jti, {
    String? employeeId,
  }) async {
    if (employeeId != null) {
      final scoped = await _storage.read(key: _scopedContextKey(employeeId, jti));
      if (scoped != null) return scoped;
    }
    return _storage.read(key: _legacyContextKey(jti));
  }

  Future<void> deleteContextToken(
    String jti, {
    String? employeeId,
  }) async {
    if (employeeId != null) {
      await _storage.delete(key: _scopedContextKey(employeeId, jti));
    }
    await _storage.delete(key: _legacyContextKey(jti));
  }

  // ── Device installation ID (global device identity, preserved on logout) ───
  Future<String> getOrCreateInstallationId() async {
    final existing = await _storage.read(key: AppConfig.deviceInstallationIdKey);
    if (existing != null) return existing;
    final newId = _uuid.v4();
    await _storage.write(key: AppConfig.deviceInstallationIdKey, value: newId);
    return newId;
  }

  Future<String?> getInstallationId() =>
      _storage.read(key: AppConfig.deviceInstallationIdKey);

  // ── Cached employee JSON (for session restore, cleared on logout) ─────────
  static const _cachedEmployeeKey = 'cached_employee_json';

  Future<void> saveEmployeeJson(String jsonStr) =>
      _storage.write(key: _cachedEmployeeKey, value: jsonStr);

  Future<String?> getEmployeeJson() =>
      _storage.read(key: _cachedEmployeeKey);

  // ── Evidence encryption key (account-scoped, survives logout for pending uploads) ──
  static String _evidenceKeyName(String organizationId, String employeeId) =>
      'evidence_aes_key_${organizationId}_$employeeId';

  Future<String> getOrCreateEvidenceKeyBase64({
    required String organizationId,
    required String employeeId,
  }) async {
    final keyName = _evidenceKeyName(organizationId, employeeId);
    final existing = await _storage.read(key: keyName);
    if (existing != null && existing.isNotEmpty) return existing;

    final rng = Random.secure();
    final bytes = Uint8List.fromList(
      List<int>.generate(32, (_) => rng.nextInt(256)),
    );
    final encoded = base64Encode(bytes);
    await _storage.write(key: keyName, value: encoded);
    return encoded;
  }

  Future<String?> getEvidenceKeyBase64({
    required String organizationId,
    required String employeeId,
  }) =>
      _storage.read(key: _evidenceKeyName(organizationId, employeeId));

  // ── Clear account session data (preserves device_installation_id & evidence keys) ──
  Future<void> clearSensitiveData() async {
    await clearTokens();
    await _storage.delete(key: _cachedEmployeeKey);
  }
}
