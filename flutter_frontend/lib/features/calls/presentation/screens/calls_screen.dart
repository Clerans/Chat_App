import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../shared/widgets/custom_avatar.dart';
import '../models/call_model.dart';

class CallsScreen extends StatelessWidget {
  const CallsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Padding(
              padding: EdgeInsets.only(
                left: AppSpacing.l,
                right: AppSpacing.l,
                top: AppSpacing.l,
                bottom: AppSpacing.s,
              ),
              child: Text(
                'Recent',
                style: TextStyle(
                  color: AppColors.darkText,
                  fontSize: 28,
                  fontWeight: AppTypography.bold,
                ),
              ),
            ),

            // Call List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                itemCount: CallModel.mockCalls.length,
                itemBuilder: (context, index) {
                  final call = CallModel.mockCalls[index];
                  return _buildCallItem(context, call);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCallItem(BuildContext context, CallModel call) {
    IconData statusIcon;
    Color statusColor;

    if (call.status == 'outgoing') {
      statusIcon = LucideIcons.arrowUpRight;
      statusColor = AppColors.darkOnline;
    } else if (call.status == 'incoming') {
      statusIcon = LucideIcons.arrowDownLeft;
      statusColor = AppColors.darkOnline;
    } else {
      statusIcon = LucideIcons.arrowDownLeft;
      statusColor = AppColors.darkDanger;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
      child: Row(
        children: [
          CustomAvatar(
            uri: call.avatar,
            name: call.name,
            size: 50,
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  call.name,
                  style: const TextStyle(
                    color: AppColors.darkText,
                    fontSize: AppTypography.sizeM,
                    fontWeight: AppTypography.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(statusIcon, size: 16, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      call.time,
                      style: const TextStyle(
                        color: AppColors.darkTextSecondary,
                        fontSize: AppTypography.sizeS,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              call.type == 'audio' ? LucideIcons.phone : LucideIcons.video,
              color: AppColors.darkPrimary,
              size: 24,
            ),
            onPressed: () {
              context.push('/call', extra: {
                'name': call.name,
                'avatar': call.avatar,
                'type': call.type,
              });
            },
          ),
        ],
      ),
    );
  }
}
