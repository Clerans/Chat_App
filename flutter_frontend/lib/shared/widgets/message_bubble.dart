import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_frontend/app/theme/app_colors.dart';
import 'package:flutter_frontend/app/theme/app_icons.dart';
import 'package:flutter_frontend/app/theme/app_spacing.dart';
import 'package:flutter_frontend/app/theme/app_typography.dart';
import 'package:flutter_frontend/features/chat/data/models/message_model.dart';

class MessageBubbleWidget extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final VoidCallback? onRetry;

  const MessageBubbleWidget({
    super.key,
    required this.message,
    required this.isMe,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.of(context).size.width * 0.78;

    final bubbleRadius = BorderRadius.only(
      topLeft: const Radius.circular(AppSpacing.radiusL),
      topRight: const Radius.circular(AppSpacing.radiusL),
      bottomLeft: isMe ? const Radius.circular(AppSpacing.radiusL) : Radius.zero,
      bottomRight: isMe ? Radius.zero : const Radius.circular(AppSpacing.radiusL),
    );

    final String timeStr = DateFormat('h:mm a').format(message.createdAt);
    final mediaUrl = message.formattedMediaUrl;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.l,
          vertical: AppSpacing.xs + 2,
        ),
        constraints: BoxConstraints(maxWidth: maxWidth),
        decoration: BoxDecoration(
          color: message.isFailed
              ? AppColors.darkDanger.withValues(alpha: 0.25)
              : (isMe ? AppColors.darkBubbleSent : AppColors.darkSurface),
          borderRadius: message.isImage ? BorderRadius.circular(AppSpacing.radiusL) : bubbleRadius,
          border: message.isFailed ? Border.all(color: AppColors.darkDanger, width: 1) : null,
        ),
        padding: message.isImage
            ? const EdgeInsets.all(6)
            : const EdgeInsets.symmetric(horizontal: AppSpacing.l, vertical: AppSpacing.s + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.isImage && mediaUrl != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusM),
                child: CachedNetworkImage(
                  imageUrl: mediaUrl,
                  width: 220,
                  height: 220,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    width: 220,
                    height: 220,
                    color: AppColors.darkSurface,
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.darkPrimary),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    width: 220,
                    height: 220,
                    color: AppColors.darkSurface,
                    child: const Icon(AppIcons.image, color: AppColors.darkTextSecondary),
                  ),
                ),
              ),
              if (message.content.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  message.content,
                  style: TextStyle(
                    color: isMe ? Colors.white : AppColors.darkText,
                    fontSize: AppTypography.sizeM,
                  ),
                ),
              ],
            ] else if (message.content.isNotEmpty) ...[
              Text(
                message.content,
                style: TextStyle(
                  color: isMe ? Colors.white : AppColors.darkText,
                  fontSize: AppTypography.sizeM,
                  height: 1.35,
                ),
              ),
            ],
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  timeStr,
                  style: TextStyle(
                    color: isMe ? Colors.white.withValues(alpha: 0.7) : AppColors.darkTextSecondary,
                    fontSize: 10,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  _buildStatusIndicator(),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator() {
    if (message.isFailed) {
      return GestureDetector(
        onTap: onRetry,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.error_outline, size: 14, color: AppColors.darkDanger),
            SizedBox(width: 2),
            Text(
              'Retry',
              style: TextStyle(color: AppColors.darkDanger, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    if (message.isSending) {
      return const Icon(
        Icons.access_time_rounded,
        size: 13,
        color: Colors.white70,
      );
    }

    if (message.status == 'read' || message.isRead) {
      return const Icon(
        AppIcons.checkCheck,
        size: 15,
        color: AppColors.readTick,
      );
    }

    if (message.isDelivered) {
      return const Icon(
        AppIcons.checkCheck,
        size: 15,
        color: Colors.white70,
      );
    }

    // Default: 'sent' single check
    return const Icon(
      AppIcons.check,
      size: 14,
      color: Colors.white70,
    );
  }
}
