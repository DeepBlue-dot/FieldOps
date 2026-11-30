import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart' as cam;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart' show Geolocator;

/// Exception thrown by [CameraProvider] / [CameraSession] without leaking
/// raw plugin types across feature boundaries.
class CameraCaptureException implements Exception {
  const CameraCaptureException({
    required this.message,
    required this.code,
  });

  final String message;
  final String code;

  bool get isPermissionDenied =>
      code == 'CAMERA_PERMISSION_DENIED' ||
      code == 'CAMERA_PERMISSION_PERMANENTLY_DENIED';

  bool get isPermanentlyDenied =>
      code == 'CAMERA_PERMISSION_PERMANENTLY_DENIED';

  @override
  String toString() => 'CameraCaptureException($code): $message';
}

class CameraDescriptor {
  const CameraDescriptor({
    required this.name,
    required this.isFrontFacing,
  });

  final String name;
  final bool isFrontFacing;
}

abstract interface class CameraSession {
  bool get isInitialized;
  Widget buildPreview();
  Future<Uint8List> takePictureBytes();
  Future<void> dispose();
}

abstract interface class CameraProvider {
  Future<List<CameraDescriptor>> getAvailableCameras();
  Future<CameraSession> initializeFrontCamera();
  Future<bool> openAppSettings();
}

/// Production [CameraProvider] backed by Flutter's official `camera` plugin.
class FlutterCameraProvider implements CameraProvider {
  FlutterCameraProvider({
    Future<List<cam.CameraDescription>> Function()? availableCamerasFn,
    cam.CameraController Function(cam.CameraDescription description)?
        controllerFactory,
    Future<bool> Function()? openAppSettingsFn,
  })  : _availableCamerasFn = availableCamerasFn ?? cam.availableCameras,
        _controllerFactory = controllerFactory ??
            ((description) => cam.CameraController(
                  description,
                  cam.ResolutionPreset.medium,
                  enableAudio: false,
                  imageFormatGroup: cam.ImageFormatGroup.jpeg,
                )),
        _openAppSettingsFn = openAppSettingsFn ?? Geolocator.openAppSettings;

  final Future<List<cam.CameraDescription>> Function() _availableCamerasFn;
  final cam.CameraController Function(cam.CameraDescription description)
      _controllerFactory;
  final Future<bool> Function() _openAppSettingsFn;

  @override
  Future<List<CameraDescriptor>> getAvailableCameras() async {
    try {
      final cameras = await _availableCamerasFn();
      return cameras
          .map(
            (c) => CameraDescriptor(
              name: c.name,
              isFrontFacing: c.lensDirection == cam.CameraLensDirection.front,
            ),
          )
          .toList();
    } on cam.CameraException catch (e) {
      throw _mapCameraException(e);
    } catch (e) {
      throw CameraCaptureException(
        message: 'Unable to enumerate device cameras: $e',
        code: 'CAMERA_DISCOVERY_FAILED',
      );
    }
  }

  @override
  Future<CameraSession> initializeFrontCamera() async {
    final List<cam.CameraDescription> cameras;
    try {
      cameras = await _availableCamerasFn();
    } on cam.CameraException catch (e) {
      throw _mapCameraException(e);
    } catch (e) {
      throw CameraCaptureException(
        message: 'Unable to query device cameras: $e',
        code: 'CAMERA_DISCOVERY_FAILED',
      );
    }

    final front = cameras.cast<cam.CameraDescription?>().firstWhere(
          (c) => c?.lensDirection == cam.CameraLensDirection.front,
          orElse: () => null,
        );
    if (front == null) {
      throw const CameraCaptureException(
        message: 'No front-facing camera is available on this device.',
        code: 'NO_FRONT_CAMERA',
      );
    }

    final controller = _controllerFactory(front);
    try {
      await controller.initialize();
      return _FlutterCameraSession(controller);
    } on cam.CameraException catch (e) {
      await _safeDisposeController(controller);
      throw _mapCameraException(e);
    } catch (e) {
      await _safeDisposeController(controller);
      throw CameraCaptureException(
        message: 'Failed to start front camera: $e',
        code: 'CAMERA_INIT_FAILED',
      );
    }
  }

  @override
  Future<bool> openAppSettings() => _openAppSettingsFn();

  static Future<void> _safeDisposeController(
    cam.CameraController controller,
  ) async {
    try {
      await controller.dispose();
    } catch (_) {
      // Ignore disposal cleanup errors during failed initialization.
    }
  }

  static CameraCaptureException _mapCameraException(cam.CameraException e) {
    switch (e.code) {
      case 'CameraAccessDenied':
      case 'CameraAccessDeniedWithoutPrompt':
        return CameraCaptureException(
          message:
              'Camera permission is required to capture attendance selfie evidence.',
          code: 'CAMERA_PERMISSION_DENIED',
        );
      case 'CameraAccessRestricted':
        return CameraCaptureException(
          message:
              'Camera access is restricted or permanently denied. Enable Camera permission in app settings.',
          code: 'CAMERA_PERMISSION_PERMANENTLY_DENIED',
        );
      default:
        return CameraCaptureException(
          message: e.description ?? 'Camera error (${e.code}).',
          code: e.code,
        );
    }
  }
}

class _FlutterCameraSession implements CameraSession {
  _FlutterCameraSession(this._controller);

  final cam.CameraController _controller;
  bool _disposed = false;

  @override
  bool get isInitialized => !_disposed && _controller.value.isInitialized;

  @override
  Widget buildPreview() {
    if (_disposed || !_controller.value.isInitialized) {
      return const SizedBox.shrink();
    }
    return cam.CameraPreview(_controller);
  }

  @override
  Future<Uint8List> takePictureBytes() async {
    if (!isInitialized) {
      throw const CameraCaptureException(
        message: 'Camera session is not initialized.',
        code: 'CAMERA_NOT_INITIALIZED',
      );
    }
    cam.XFile? rawFile;
    try {
      rawFile = await _controller.takePicture();
      final bytes = await rawFile.readAsBytes();
      if (bytes.isEmpty) {
        throw const CameraCaptureException(
          message: 'Captured image was empty. Please try again.',
          code: 'EMPTY_CAPTURE',
        );
      }
      return bytes;
    } on cam.CameraException catch (e) {
      throw FlutterCameraProvider._mapCameraException(e);
    } finally {
      // Immediately remove raw plugin temp file so unstripped/unencrypted images are never retained.
      if (rawFile != null && rawFile.path.isNotEmpty) {
        try {
          final f = File(rawFile.path);
          if (await f.exists()) {
            await f.delete();
          }
        } catch (_) {
          // Best-effort cleanup of plugin temp file.
        }
      }
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _controller.dispose();
  }
}
