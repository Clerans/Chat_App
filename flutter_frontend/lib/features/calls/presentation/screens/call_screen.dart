import 'dart:async';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_frontend/app/theme/app_colors.dart';
import 'package:flutter_frontend/app/theme/app_icons.dart';
import 'package:flutter_frontend/app/theme/app_spacing.dart';
import 'package:flutter_frontend/app/theme/app_typography.dart';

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
  int _durationSecs = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _isVideo = widget.type == 'video';
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _durationSecs++;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    final minStr = mins < 10 ? '0$mins' : '$mins';
    final secStr = secs < 10 ? '0$secs' : '$secs';
    return '$minStr:$secStr';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B141F),
      body: Stack(
        children: [
          // Background Image with Blur
          if (widget.avatar.isNotEmpty)
            Positioned.fill(
              child: CachedNetworkImage(
                imageUrl: widget.avatar,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => Container(color: const Color(0xFF0B141F)),
              ),
            ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                color: const Color(0xFF0B141F).withValues(alpha: 0.85),
              ),
            ),
          ),

          SafeArea(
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
                        'End-to-end Encrypted',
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
                    Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.darkPrimary, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.darkPrimary.withValues(alpha: 0.5),
                            blurRadius: 25,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(4),
                      child: ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: widget.avatar,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) => Container(
                            color: AppColors.darkPrimary,
                            child: Center(
                              child: Text(
                                widget.name.isNotEmpty ? widget.name[0].toUpperCase() : '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 60,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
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
                    Text(
                      _formatDuration(_durationSecs),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: AppTypography.sizeL,
                        fontWeight: AppTypography.medium,
                        letterSpacing: 1.0,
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
                              transform: Matrix4.rotationZ(2.356), // ~135 degrees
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
        ],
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
