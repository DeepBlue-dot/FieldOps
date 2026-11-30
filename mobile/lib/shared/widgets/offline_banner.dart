import 'package:flutter/material.dart';
import '../../core/connectivity/connectivity_service.dart';
import '../../core/di/dependencies.dart';
import '../theme/app_theme.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    this.pendingCount = 0,
    this.connectivityService,
    this.isOnlineOverride,
  });

  final int pendingCount;
  final ConnectivityService? connectivityService;
  final bool? isOnlineOverride;

  @override
  Widget build(BuildContext context) {
    if (isOnlineOverride != null) {
      return _buildBanner(isOnlineOverride!);
    }

    final service = connectivityService ??
        (getIt.isRegistered<ConnectivityService>()
            ? getIt<ConnectivityService>()
            : null);

    if (service == null) {
      return _buildBanner(true);
    }

    return FutureBuilder<bool>(
      future: service.isConnected,
      builder: (context, initialSnap) {
        return StreamBuilder<bool>(
          stream: service.onConnectivityChanged,
          initialData: initialSnap.data ?? true,
          builder: (context, snap) => _buildBanner(snap.data ?? true),
        );
      },
    );
  }

  Widget _buildBanner(bool isOnline) {
    final visible = !(isOnline && pendingCount == 0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
      height: visible ? 40 : 0,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isOnline
            ? AppColors.pending.withAlpha(45)
            : AppColors.offlineBackground,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      clipBehavior: Clip.hardEdge,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Icon(
              isOnline ? Icons.cloud_upload_outlined : Icons.wifi_off,
              size: 16,
              color:
                  isOnline ? Colors.orange[900] : AppColors.offlineForeground,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isOnline
                    ? '$pendingCount event(s) waiting to sync'
                    : 'Offline — events will sync when you reconnect',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isOnline
                      ? Colors.orange[900]
                      : AppColors.offlineForeground,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
