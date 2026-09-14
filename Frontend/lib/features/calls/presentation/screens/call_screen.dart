import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_frontend/app/theme/app_colors.dart';
import 'package:flutter_frontend/app/theme/app_icons.dart';
import 'package:flutter_frontend/app/theme/app_spacing.dart';
import 'package:flutter_frontend/app/theme/app_typography.dart';
import 'package:flutter_frontend/shared/widgets/custom_avatar.dart';

class CallScreen extends StatefulWidget {
  final String name;
  final String avatar;
  final String type; // 'audio' or 'video'

  const CallScreen({
    super.key,
    required this.name,
    required this.avatar,
    this.type = 'audio',
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  bool _isMuted = false;
  late bool _isVideo;
  bool _isSpeaker = false;

  @override
  void initState() {
    super.initState();
    _isVideo = widget.type == 'video';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B141F),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top Header
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.l,
                vertical: AppSpacing.m,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(AppIcons.arrowLeft, color: Colors.white),
                    onPressed: () => context.pop(),
                  ),
                  const Text(
                    'Calling (Feature Preview)',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: AppTypography.sizeS,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // User Info
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomAvatar(
                  uri: widget.avatar,
                  name: widget.name,
                  size: 120,
                ),
                const SizedBox(height: AppSpacing.l),
                Text(
                  widget.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: AppTypography.sizeXxl,
                    fontWeight: AppTypography.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.s),
                const Text(
                  'WebRTC signaling in preview...',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: AppTypography.sizeM,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),

            // Controls
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Mute Button
                      _buildControlButton(
                        isActive: _isMuted,
                        activeIcon: AppIcons.micOff,
                        inactiveIcon: AppIcons.mic,
                        onTap: () {
                          setState(() => _isMuted = !_isMuted);
                        },
                      ),

                      // Video Button
                      _buildControlButton(
                        isActive: _isVideo,
                        activeIcon: AppIcons.video,
                        inactiveIcon: AppIcons.videoOff,
                        onTap: () {
                          setState(() => _isVideo = !_isVideo);
                        },
                      ),

                      // Speaker Button
                      _buildControlButton(
                        isActive: _isSpeaker,
                        activeIcon: AppIcons.volume2,
                        inactiveIcon: AppIcons.volume2,
                        onTap: () {
                          setState(() => _isSpeaker = !_isSpeaker);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // End Call Button
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.darkDanger,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.darkDanger.withValues(alpha: 0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.rotationZ(2.356),
                          child: const Icon(
                            AppIcons.phoneFilled,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required bool isActive,
    required IconData activeIcon,
    required IconData inactiveIcon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Icon(
            isActive ? activeIcon : inactiveIcon,
            color: isActive ? Colors.black : Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }
}
