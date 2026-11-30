import 'dart:io';
import 'dart:typed_data';

import 'package:fieldops_mobile/core/camera/camera_provider.dart';
import 'package:fieldops_mobile/core/security/evidence_storage_service.dart';
import 'package:fieldops_mobile/core/storage/secure_storage.dart';
import 'package:fieldops_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:fieldops_mobile/features/attendance/presentation/pages/selfie_capture_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../helpers/test_fakes.dart';

Uint8List _makeSampleJpegBytes() {
  final image = img.Image(width: 64, height: 64);
  img.fill(image, color: img.ColorRgb8(40, 120, 200));
  return Uint8List.fromList(img.encodeJpg(image, quality: 90));
}

class _FakeCameraSession implements CameraSession {
  _FakeCameraSession({
    required this.onCapture,
    this.onDispose,
  });

  final Future<Uint8List> Function() onCapture;
  final VoidCallback? onDispose;

  bool disposed = false;
  int captureCount = 0;

  @override
  bool get isInitialized => !disposed;

  @override
  Widget buildPreview() => const ColoredBox(
        key: Key('fake_camera_preview'),
        color: Colors.blueGrey,
        child: Center(child: Text('LIVE_CAMERA_PREVIEW')),
      );

  @override
  Future<Uint8List> takePictureBytes() async {
    captureCount++;
    return onCapture();
  }

  @override
  Future<void> dispose() async {
    if (!disposed) {
      disposed = true;
      onDispose?.call();
    }
  }
}

class _FakeCameraProvider implements CameraProvider {
  int initCallCount = 0;
  int disposeCallCount = 0;
  bool openSettingsCalled = false;
  CameraCaptureException? initError;
  CameraCaptureException? captureError;
  Uint8List captureBytes = _makeSampleJpegBytes();
  final List<_FakeCameraSession> sessions = [];

  @override
  Future<List<CameraDescriptor>> getAvailableCameras() async => const [
        CameraDescriptor(name: 'front', isFrontFacing: true),
        CameraDescriptor(name: 'back', isFrontFacing: false),
      ];

  @override
  Future<CameraSession> initializeFrontCamera() async {
    initCallCount++;
    if (initError != null) {
      throw initError!;
    }
    final session = _FakeCameraSession(
      onCapture: () async {
        if (captureError != null) throw captureError!;
        return captureBytes;
      },
      onDispose: () => disposeCallCount++,
    );
    sessions.add(session);
    return session;
  }

  @override
  Future<bool> openAppSettings() async {
    openSettingsCalled = true;
    return true;
  }
}

class _SyncTestEvidenceStorageService extends EvidenceStorageService {
  _SyncTestEvidenceStorageService({
    required super.secureStorage,
    required this.rootDir,
  }) : super(baseDirectoryProvider: () async => rootDir);

  final Directory rootDir;
  int deleteCount = 0;

  @override
  Future<SelfieEvidenceAttachment> saveCapturedSelfie({
    required String organizationId,
    required String employeeId,
    required Uint8List rawImageBytes,
    DateTime? capturedAt,
  }) async {
    final sep = Platform.pathSeparator;
    final dir = Directory('${rootDir.path}${sep}evidence$sep${organizationId}_$employeeId');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final file = File('${dir.path}${sep}test_selfie.enc');
    file.writeAsBytesSync(rawImageBytes, flush: true);
    return SelfieEvidenceAttachment(
      localFilePath: file.path,
      mimeType: 'image/jpeg',
      byteLength: rawImageBytes.length,
      sha256Hex: 'test-sha256',
      capturedAt: (capturedAt ?? DateTime.now()).toUtc(),
    );
  }

  @override
  Future<void> deleteLocalEvidence(String? localFilePath) async {
    deleteCount++;
    if (localFilePath == null || localFilePath.isEmpty) return;
    final f = File(localFilePath);
    if (f.existsSync()) f.deleteSync();
  }
}

void main() {
  late Directory tempDir;
  late SecureStorageService secureStorage;
  late _SyncTestEvidenceStorageService evidenceStorage;
  late _FakeCameraProvider cameraProvider;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('fieldops_camera_test_');
    secureStorage = SecureStorageService(InMemorySecureStorage());
    evidenceStorage = _SyncTestEvidenceStorageService(
      secureStorage: secureStorage,
      rootDir: tempDir,
    );
    cameraProvider = _FakeCameraProvider();
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<void> pumpCaptureHost(
    WidgetTester tester, {
    void Function(SelfieEvidenceAttachment?)? onResult,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  final res = await Navigator.of(context)
                      .push<SelfieEvidenceAttachment?>(
                    MaterialPageRoute(
                      builder: (_) => SelfieCapturePage(
                        cameraProvider: cameraProvider,
                        evidenceStorage: evidenceStorage,
                        organizationId: 'org-1',
                        employeeId: 'emp-1',
                      ),
                    ),
                  );
                  onResult?.call(res);
                },
                child: const Text('OPEN_SELFIE'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('OPEN_SELFIE'));
    await tester.pumpAndSettle();
  }

  group('Phase E — Camera & SelfieCapturePage tests', () {
    testWidgets('21 & 22. Front camera initializes when permission granted', (tester) async {
      await pumpCaptureHost(tester);

      expect(cameraProvider.initCallCount, 1);
      expect(find.text('LIVE_CAMERA_PREVIEW'), findsOneWidget);
      expect(find.bySemanticsLabel('Capture selfie'), findsOneWidget);
    });

    testWidgets('23. Camera permission denied displays clear explanation & settings action', (tester) async {
      cameraProvider.initError = const CameraCaptureException(
        message: 'Camera permission is required.',
        code: 'CAMERA_PERMISSION_DENIED',
      );
      await pumpCaptureHost(tester);

      expect(find.text('Camera Access Needed'), findsOneWidget);
      expect(find.text('Open Settings'), findsOneWidget);

      await tester.tap(find.text('Open Settings'));
      await tester.pump();
      expect(cameraProvider.openSettingsCalled, isTrue);
    });

    testWidgets('24. Capture succeeds and Confirm encrypts/returns attachment', (tester) async {
      SelfieEvidenceAttachment? result;
      await pumpCaptureHost(tester, onResult: (r) => result = r);

      await tester.tap(find.bySemanticsLabel('Capture selfie'));
      await tester.pumpAndSettle();

      expect(find.text('Retake'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(File(result!.localFilePath).existsSync(), isTrue);
      expect(cameraProvider.disposeCallCount, greaterThanOrEqualTo(1));
    });

    testWidgets('25. Capture fails and displays actionable error without crashing', (tester) async {
      cameraProvider.captureError = const CameraCaptureException(
        message: 'Sensor busy',
        code: 'CAPTURE_FAILED',
      );
      await pumpCaptureHost(tester);

      await tester.tap(find.bySemanticsLabel('Capture selfie'));
      await tester.pumpAndSettle();

      expect(find.text('Sensor busy'), findsOneWidget);
      expect(find.text('Camera Unavailable'), findsOneWidget);
    });

    testWidgets('26. Retake discards captured preview and restores live camera', (tester) async {
      await pumpCaptureHost(tester);

      await tester.tap(find.bySemanticsLabel('Capture selfie'));
      await tester.pumpAndSettle();
      expect(find.text('Retake'), findsOneWidget);

      await tester.tap(find.text('Retake'));
      await tester.pumpAndSettle();

      expect(find.text('LIVE_CAMERA_PREVIEW'), findsOneWidget);
    });

    testWidgets('27. Cancel returns null and leaves no evidence files on disk', (tester) async {
      SelfieEvidenceAttachment? result = SelfieEvidenceAttachment(
        localFilePath: 'sentinel',
        mimeType: 'image/jpeg',
        byteLength: 0,
        sha256Hex: '',
        capturedAt: DateTime(2026),
      );
      await pumpCaptureHost(tester, onResult: (r) => result = r);

      await tester.tap(find.bySemanticsLabel('Capture selfie'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(result, isNull);
      final files = tempDir
          .listSync(recursive: true)
          .whereType<File>()
          .toList();
      expect(files, isEmpty);
    });

    testWidgets('28 & 29. App backgrounding releases camera and resuming reinitializes it', (tester) async {
      await pumpCaptureHost(tester);

      expect(cameraProvider.initCallCount, 1);
      expect(cameraProvider.sessions.single.disposed, isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pumpAndSettle();
      expect(cameraProvider.sessions.single.disposed, isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(cameraProvider.initCallCount, 2);
      expect(cameraProvider.sessions.last.disposed, isFalse);
      expect(find.text('LIVE_CAMERA_PREVIEW'), findsOneWidget);
    });

    testWidgets('30. Camera controller is disposed when widget unmounts', (tester) async {
      await pumpCaptureHost(tester);
      expect(cameraProvider.sessions.single.disposed, isFalse);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      expect(cameraProvider.sessions.single.disposed, isTrue);
    });
  });
}
