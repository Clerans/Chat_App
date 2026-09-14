import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class CustomAvatar extends StatelessWidget {
  final String? uri;
  final String? name;
  final double size;
  final bool isOnline;
  final VoidCallback? onTap;

  const CustomAvatar({
    super.key,
    this.uri,
    this.name,
    this.size = 50,
    this.isOnline = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasValidUri = uri != null && uri!.isNotEmpty;
    final initial = (name != null && name!.isNotEmpty) ? name![0].toUpperCase() : '?';

    Widget avatarContent;
    if (hasValidUri) {
      avatarContent = CachedNetworkImage(
        imageUrl: uri!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          width: size,
          height: size,
          color: AppColors.darkSurface,
          child: Center(
            child: Text(
              initial,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: size * 0.4,
              ),
            ),
          ),
        ),
        errorWidget: (context, url, error) => Container(
          width: size,
          height: size,
          color: AppColors.darkPrimary,
          child: Center(
            child: Text(
              initial,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: size * 0.4,
              ),
            ),
          ),
        ),
      );
    } else {
      avatarContent = Container(
        width: size,
        height: size,
        color: AppColors.darkPrimary,
        child: Center(
          child: Text(
            initial,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: size * 0.4,
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
            ),
            child: ClipOval(child: avatarContent),
          ),
          if (isOnline)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.darkOnline,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.darkBackground,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
