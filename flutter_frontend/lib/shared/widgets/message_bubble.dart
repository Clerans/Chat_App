import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_frontend/app/theme/app_colors.dart';
import 'package:flutter_frontend/app/theme/app_icons.dart';
import 'package:flutter_frontend/app/theme/app_spacing.dart';
import 'package:flutter_frontend/app/theme/app_typography.dart';
import 'package:flutter_frontend/features/chat/data/models/message_model.dart';

class MessageBubbleWidget extends StatelessWidget {
  final MessageModel message;
  final bool isMe;

  const MessageBubbleWidget({
    super.key,
    required this.message,
    required this.isMe,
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

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.l,
          vertical: AppSpacing.xs + 2,
        ),
        constraints: BoxConstraints(maxWidth: maxWidth),
        decoration: BoxDecoration(
          color: isMe ? AppColors.darkBubbleSent : AppColors.darkSurface,
          borderRadius: message.isImage ? BorderRadius.circular(AppSpacing.radiusL) : bubbleRadius,
        ),
        padding: message.isImage
            ? const EdgeInsets.all(6)
            : const EdgeInsets.symmetric(horizontal: AppSpacing.l, vertical: AppSpacing.s + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.isImage) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusM),
                child: CachedNetworkImage(
                  imageUrl: message.fileUrl!,
                  width: 220,
                  height: 220,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    width: 220,
                    height: 220,
                    color: AppColors.darkSurface,
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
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
              const SizedBox(height: 4),
            ] else ...[
              Text(
                message.content,
                style: TextStyle(
                  color: isMe ? Colors.white : AppColors.darkText,
                  fontSize: AppTypography.sizeM,
                  height: 1.35,
                ),
              ),
            ],
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Spacer(),
                Text(
                  message.formattedTime,
                  style: TextStyle(
                    color: isMe ? Colors.white.withValues(alpha: 0.7) : AppColors.darkTextSecondary,
                    fontSize: 10,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    AppIcons.checkCheck,
                    size: 15,
                    color: AppColors.readTick,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
