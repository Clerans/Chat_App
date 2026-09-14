import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

class OfflineBanner extends StatelessWidget {
  final bool isReconnecting;
  final VoidCallback? onRetry;

  const OfflineBanner({
    super.key,
    this.isReconnecting = false,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.warning.withValues(alpha: 0.15),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.xs + 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isReconnecting ? Icons.sync_rounded : Icons.wifi_off_rounded,
            size: 16,
            color: AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.s),
          Text(
            isReconnecting ? 'Reconnecting to network...' : 'Offline mode — waiting for network',
            style: const TextStyle(
              color: AppColors.warning,
              fontSize: AppTypography.sizeXs,
              fontWeight: AppTypography.medium,
            ),
          ),
          if (!isReconnecting && onRetry != null) ...[
            const SizedBox(width: AppSpacing.m),
            GestureDetector(
              onTap: onRetry,
              child: const Text(
                'Retry',
                style: TextStyle(
                  color: AppColors.darkPrimary,
                  fontSize: AppTypography.sizeXs,
                  fontWeight: AppTypography.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
