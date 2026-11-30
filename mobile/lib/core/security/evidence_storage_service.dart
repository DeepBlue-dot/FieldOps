import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../features/attendance/domain/entities/attendance_entities.dart';
import '../storage/secure_storage.dart';

/// Privacy-conscious encrypted local storage for attendance selfie evidence.
///
/// Design guarantees:
/// - Stores files inside private app-support storage (never public gallery/MediaStore).
/// - Decodes and re-encodes as compressed JPEG, stripping EXIF/GPS metadata.
/// - Encrypts payloads using AES-256-GCM with an account-scoped key stored in
///   [SecureStorageService], binding ciphertext AAD to `(organizationId, employeeId)`.
/// - Deletes unconfirmed temporary/discarded artifacts immediately.
class EvidenceStorageService {
  EvidenceStorageService({
    required SecureStorageService secureStorage,
    Future<Directory> Function()? baseDirectoryProvider,
    Uuid? uuid,
    this.maxDimensionPx = 960,
    this.jpegQuality = 82,
  })  : _secureStorage = secureStorage,
        _baseDirectoryProvider =
            baseDirectoryProvider ?? getApplicationSupportDirectory,
        _uuid = uuid ?? const Uuid();

  final SecureStorageService _secureStorage;
  final Future<Directory> Function() _baseDirectoryProvider;
  final Uuid _uuid;
  final int maxDimensionPx;
  final int jpegQuality;

  static const _magicHeader = <int>[0x46, 0x4F, 0x50, 0x53]; // "FOPS"
  static const int _ivLength = 12;

  /// Normalizes, resizes, strips EXIF/location metadata, encrypts, and writes a
  /// captured selfie to private account-scoped application storage.
  Future<SelfieEvidenceAttachment> saveCapturedSelfie({
    required String organizationId,
    required String employeeId,
    required Uint8List rawImageBytes,
    DateTime? capturedAt,
  }) async {
    final sanitizedJpeg = _sanitizeAndCompressJpeg(rawImageBytes);
    final digestHex = sha256.convert(sanitizedJpeg).toString();
    final keyBase64 = await _secureStorage.getOrCreateEvidenceKeyBase64(
      organizationId: organizationId,
      employeeId: employeeId,
    );

    final encryptedPayload = _encryptBytes(
      plaintext: sanitizedJpeg,
      keyBase64: keyBase64,
      organizationId: organizationId,
      employeeId: employeeId,
    );

    final baseDir = await _baseDirectoryProvider();
    final sep = Platform.pathSeparator;
    final accountDir = Directory(
      '${baseDir.path}${sep}evidence$sep${_sanitizeSegment(organizationId)}$sep${_sanitizeSegment(employeeId)}',
    );
    if (!await accountDir.exists()) {
      await accountDir.create(recursive: true);
    }

    final fileName = '${_uuid.v4()}.enc';
    final file = File('${accountDir.path}$sep$fileName');
    await file.writeAsBytes(encryptedPayload, flush: true);

    return SelfieEvidenceAttachment(
      localFilePath: file.path,
      mimeType: 'image/jpeg',
      byteLength: sanitizedJpeg.length,
      sha256Hex: digestHex,
      capturedAt: (capturedAt ?? DateTime.now()).toUtc(),
    );
  }

  /// Reads and decrypts local evidence ONLY for the owning `(organizationId, employeeId)`.
  Future<Uint8List> readDecryptedSelfie({
    required String organizationId,
    required String employeeId,
    required String localFilePath,
  }) async {
    await _assertPathBelongsToAccount(
      organizationId: organizationId,
      employeeId: employeeId,
      localFilePath: localFilePath,
    );

    final file = File(localFilePath);
    if (!await file.exists()) {
      throw StateError('Encrypted evidence file not found.');
    }

    final keyBase64 = await _secureStorage.getEvidenceKeyBase64(
      organizationId: organizationId,
      employeeId: employeeId,
    );
    if (keyBase64 == null || keyBase64.isEmpty) {
      throw StateError('Encryption key unavailable for account evidence.');
    }

    final payload = await file.readAsBytes();
    return _decryptBytes(
      payload: payload,
      keyBase64: keyBase64,
      organizationId: organizationId,
      employeeId: employeeId,
    );
  }

  /// Safely deletes a local encrypted evidence file (on cancel or after confirmed upload).
  Future<void> deleteLocalEvidence(String? localFilePath) async {
    if (localFilePath == null || localFilePath.isEmpty) return;
    try {
      final file = File(localFilePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort local file cleanup; caller state remains authoritative.
    }
  }

  /// Strips all EXIF/GPS metadata by decoding pixel data cleanly and re-encoding JPEG.
  Uint8List _sanitizeAndCompressJpeg(Uint8List rawBytes) {
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      throw const FormatException('Unable to decode captured image.');
    }

    final oriented = img.bakeOrientation(decoded);
    final resized = (oriented.width > maxDimensionPx ||
            oriented.height > maxDimensionPx)
        ? img.copyResize(
            oriented,
            width: oriented.width >= oriented.height ? maxDimensionPx : null,
            height: oriented.height > oriented.width ? maxDimensionPx : null,
          )
        : oriented;

    // Create a fresh Image copy without carrying over EXIF metadata blocks.
    final stripped = img.Image.from(resized);
    stripped.exif.clear();

    return Uint8List.fromList(
      img.encodeJpg(stripped, quality: jpegQuality),
    );
  }

  Uint8List _encryptBytes({
    required Uint8List plaintext,
    required String keyBase64,
    required String organizationId,
    required String employeeId,
  }) {
    final key = enc.Key.fromBase64(keyBase64);
    final iv = enc.IV.fromSecureRandom(_ivLength);
    final aes = enc.AES(key, mode: enc.AESMode.gcm, padding: null);
    final aad = Uint8List.fromList(utf8.encode('$organizationId:$employeeId'));

    final encrypted = aes.encrypt(plaintext, iv: iv, associatedData: aad);
    final out = BytesBuilder(copy: false)
      ..add(_magicHeader)
      ..add(iv.bytes)
      ..add(encrypted.bytes);
    return out.toBytes();
  }

  Uint8List _decryptBytes({
    required Uint8List payload,
    required String keyBase64,
    required String organizationId,
    required String employeeId,
  }) {
    const headerLen = 4 + _ivLength;
    if (payload.length <= headerLen) {
      throw const FormatException('Corrupt encrypted evidence payload.');
    }
    for (var i = 0; i < _magicHeader.length; i++) {
      if (payload[i] != _magicHeader[i]) {
        throw const FormatException('Invalid encrypted evidence header.');
      }
    }

    final ivBytes = payload.sublist(4, headerLen);
    final cipherBytes = payload.sublist(headerLen);

    final key = enc.Key.fromBase64(keyBase64);
    final iv = enc.IV(ivBytes);
    final aes = enc.AES(key, mode: enc.AESMode.gcm, padding: null);
    final aad = Uint8List.fromList(utf8.encode('$organizationId:$employeeId'));

    return aes.decrypt(
      enc.Encrypted(cipherBytes),
      iv: iv,
      associatedData: aad,
    );
  }

  Future<void> _assertPathBelongsToAccount({
    required String organizationId,
    required String employeeId,
    required String localFilePath,
  }) async {
    final baseDir = await _baseDirectoryProvider();
    final sep = Platform.pathSeparator;
    final expectedDir = _normalizePath(
      Directory(
        '${baseDir.path}${sep}evidence$sep${_sanitizeSegment(organizationId)}$sep${_sanitizeSegment(employeeId)}',
      ).absolute.path,
    );
    final resolvedFile = _normalizePath(File(localFilePath).absolute.path);
    if (!resolvedFile.startsWith('$expectedDir/')) {
      throw StateError('Evidence path does not belong to active account.');
    }
  }

  static String _normalizePath(String path) =>
      path.replaceAll('\\', '/').replaceAll(RegExp(r'/+$'), '');

  static String _sanitizeSegment(String input) {
    final sanitized = input.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return sanitized.isEmpty ? 'default' : sanitized;
  }
}
