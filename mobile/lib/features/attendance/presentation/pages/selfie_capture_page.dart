import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/camera/camera_provider.dart';
import '../../../../core/security/evidence_storage_service.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../domain/entities/attendance_entities.dart';

/// Front-camera selfie capture flow for attendance verification.
///
/// Lifecycle guarantees:
/// - Front camera initializes only when this screen opens (never at app startup).
/// - Camera resources are released when the app backgrounds (`inactive`/`paused`/`hidden`)
///   and safely reinitialized upon resume when not reviewing a captured frame.
/// - Disposes camera controller and removes any unconfirmed evidence artifact on cancel/exit.
class SelfieCapturePage extends StatefulWidget {
  const SelfieCapturePage({
    super.key,
    required this.cameraProvider,
    required this.evidenceStorage,
    required this.organizationId,
    required this.employeeId,
  });

  final CameraProvider cameraProvider;
  final EvidenceStorageService evidenceStorage;
  final String organizationId;
  final String employeeId;

  @override
  State<SelfieCapturePage> createState() => _SelfieCapturePageState();
}

class _SelfieCapturePageState extends State<SelfieCapturePage>
    with WidgetsBindingObserver {
  CameraSession? _session;
  bool _initializing = true;
  bool _capturing = false;
  bool _saving = false;
  bool _disposed = false;
  Uint8List? _capturedBytes;
  String? _errorMessage;
  bool _permissionDenied = false;
  bool _permanentlyDenied = false;
  SelfieEvidenceAttachment? _stagedUnconfirmedAttachment;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_disposed) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _releaseCamera();
    } else if (state == AppLifecycleState.resumed) {
      if (_capturedBytes == null && _session == null && !_saving) {
        _initializeCamera();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _disposeSessionSync();
    final unconfirmedPath = _stagedUnconfirmedAttachment?.localFilePath;
    if (unconfirmedPath != null) {
      widget.evidenceStorage.deleteLocalEvidence(unconfirmedPath);
    }
    super.dispose();
  }

  Future<void> _releaseCamera() async {
    final existing = _session;
    _session = null;
    if (existing != null) {
      await existing.dispose();
    }
    if (!_disposed && mounted) {
      setState(() {
        _initializing = false;
      });
    }
  }

  void _disposeSessionSync() {
    final existing = _session;
    _session = null;
    if (existing != null) {
      existing.dispose();
    }
  }

  Future<void> _initializeCamera() async {
    if (_disposed) return;
    await _releaseCamera();
    if (_disposed || !mounted) return;

    setState(() {
      _initializing = true;
      _errorMessage = null;
      _permissionDenied = false;
      _permanentlyDenied = false;
    });

    try {
      final session = await widget.cameraProvider.initializeFrontCamera();
      if (_disposed || !mounted) {
        await session.dispose();
        return;
      }
      setState(() {
        _session = session;
        _initializing = false;
      });
    } on CameraCaptureException catch (e) {
      if (_disposed || !mounted) return;
      setState(() {
        _initializing = false;
        _errorMessage = e.message;
        _permissionDenied = e.isPermissionDenied;
        _permanentlyDenied = e.isPermanentlyDenied;
      });
    } catch (e) {
      if (_disposed || !mounted) return;
      setState(() {
        _initializing = false;
        _errorMessage = 'Could not start camera: $e';
      });
    }
  }

  Future<void> _capturePhoto() async {
    final session = _session;
    if (session == null || !session.isInitialized || _capturing) return;

    setState(() {
      _capturing = true;
      _errorMessage = null;
    });

    try {
      final bytes = await session.takePictureBytes();
      if (_disposed || !mounted) return;
      setState(() {
        _capturedBytes = bytes;
        _capturing = false;
      });
    } on CameraCaptureException catch (e) {
      if (_disposed || !mounted) return;
      setState(() {
        _capturing = false;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (_disposed || !mounted) return;
      setState(() {
        _capturing = false;
        _errorMessage = 'Photo capture failed: $e';
      });
    }
  }

  Future<void> _retake() async {
    final stagedPath = _stagedUnconfirmedAttachment?.localFilePath;
    _stagedUnconfirmedAttachment = null;
    if (stagedPath != null) {
      await widget.evidenceStorage.deleteLocalEvidence(stagedPath);
    }
    if (!mounted) return;
    setState(() {
      _capturedBytes = null;
      _errorMessage = null;
    });
    if (_session == null || !_session!.isInitialized) {
      await _initializeCamera();
    }
  }

  Future<void> _confirmPhoto() async {
    final bytes = _capturedBytes;
    if (bytes == null || _saving) return;

    setState(() {
      _saving = true;
      _errorMessage = null;
    });

    try {
      final attachment = await widget.evidenceStorage.saveCapturedSelfie(
        organizationId: widget.organizationId,
        employeeId: widget.employeeId,
        rawImageBytes: bytes,
      );
      if (_disposed || !mounted) {
        await widget.evidenceStorage.deleteLocalEvidence(
          attachment.localFilePath,
        );
        return;
      }
      _stagedUnconfirmedAttachment = null;
      await _releaseCamera();
      if (!mounted) return;
      Navigator.of(context).pop(attachment);
    } catch (e) {
      if (_disposed || !mounted) return;
      setState(() {
        _saving = false;
        _errorMessage = 'Could not securely save selfie: $e';
      });
    }
  }

  Future<void> _cancel() async {
    final stagedPath = _stagedUnconfirmedAttachment?.localFilePath;
    _stagedUnconfirmedAttachment = null;
    if (stagedPath != null) {
      await widget.evidenceStorage.deleteLocalEvidence(stagedPath);
    }
    _capturedBytes = null;
    await _releaseCamera();
    if (mounted) {
      Navigator.of(context).pop(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          await _cancel();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: const Text('Attendance Selfie'),
          leading: Semantics(
            button: true,
            label: 'Cancel selfie capture',
            child: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: _saving ? null : _cancel,
              tooltip: 'Cancel',
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Text(
                  _capturedBytes != null
                      ? 'Review your selfie before submitting attendance.'
                      : 'Position your face clearly inside the frame for attendance verification.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
              Expanded(
                child: Center(
                  child: _buildStage(),
                ),
              ),
              _buildControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStage() {
    if (_capturedBytes != null) {
      return Semantics(
        label: 'Captured attendance selfie preview',
        image: true,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 3 / 4,
            child: Image.memory(
              _capturedBytes!,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            ),
          ),
        ),
      );
    }

    if (_initializing) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 16),
          Text(
            'Starting front camera...',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _permissionDenied
                    ? Icons.no_photography_rounded
                    : Icons.error_outline_rounded,
                size: 48,
                color: Colors.amber[300],
              ),
              const SizedBox(height: 12),
              Text(
                _permissionDenied
                    ? 'Camera Access Needed'
                    : 'Camera Unavailable',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  if (_permanentlyDenied || _permissionDenied)
                    OutlinedButton.icon(
                      onPressed: () => widget.cameraProvider.openAppSettings(),
                      icon: const Icon(Icons.settings_rounded),
                      label: const Text('Open Settings'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                    ),
                  ElevatedButton.icon(
                    onPressed: _initializeCamera,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Try Again'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final session = _session;
    if (session != null && session.isInitialized) {
      return Semantics(
        label: 'Front camera live preview',
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: 3 / 4,
                child: session.buildPreview(),
              ),
            ),
            IgnorePointer(
              child: Container(
                width: 220,
                height: 280,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(140),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.7),
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildControls() {
    if (_capturedBytes != null) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_errorMessage != null) ...[
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red[300], fontSize: 13),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _saving ? null : _retake,
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Retake'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _saving ? null : _confirmPhoto,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_rounded),
                    label: Text(_saving ? 'Saving...' : 'Confirm'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.clockedIn,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _saving ? null : _cancel,
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      );
    }

    final canCapture =
        !_initializing && !_capturing && _session?.isInitialized == true;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          TextButton(
            onPressed: _cancel,
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70, fontSize: 15),
            ),
          ),
          Semantics(
            button: true,
            label: 'Capture selfie',
            child: GestureDetector(
              onTap: canCapture ? _capturePhoto : null,
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  color: canCapture
                      ? Colors.white.withValues(alpha: 0.25)
                      : Colors.white12,
                ),
                child: Center(
                  child: _capturing
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 64),
        ],
      ),
    );
  }
}
