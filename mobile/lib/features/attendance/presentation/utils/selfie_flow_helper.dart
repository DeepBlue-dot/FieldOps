import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/camera/camera_provider.dart';
import '../../../../core/di/dependencies.dart';
import '../../../../core/security/evidence_storage_service.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/attendance_bloc.dart';
import '../pages/selfie_capture_page.dart';

/// Launches the modal selfie verification flow and dispatches the result back
/// to [AttendanceBloc]. Shared by DashboardPage and AttendancePage.
Future<void> launchSelfieVerification(
  BuildContext context,
  AttendanceSelfieRequired state, {
  CameraProvider? cameraProvider,
  EvidenceStorageService? evidenceStorage,
}) async {
  final camera = cameraProvider ?? getIt<CameraProvider>();
  final storage = evidenceStorage ?? getIt<EvidenceStorageService>();
  final attachment = await Navigator.of(context).push<SelfieEvidenceAttachment?>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => SelfieCapturePage(
        cameraProvider: camera,
        evidenceStorage: storage,
        organizationId: state.organizationId,
        employeeId: state.employeeId,
      ),
    ),
  );
  if (!context.mounted) return;
  final bloc = context.read<AttendanceBloc>();
  if (attachment != null) {
    bloc.add(ClockInSelfieConfirmed(attachment));
  } else {
    bloc.add(const ClockInSelfieCancelled());
  }
}

/// Shows a consistent floating snackbar for attendance action feedback.
void showAttendanceFeedbackSnackBar(
  BuildContext context, {
  required String message,
  bool isError = false,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? AppColors.error : AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}

/// Formats a shift duration cleanly as `Hh MMm` (e.g. `3h 30m`, `0h 00m`).
String formatShiftDuration(Duration d) {
  final totalMinutes = d.inMinutes.clamp(0, 99999);
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
}
