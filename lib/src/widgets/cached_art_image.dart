import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class CachedArtImage extends StatelessWidget {
  const CachedArtImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  final String url;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      alignment: alignment,
      fadeInDuration: const Duration(milliseconds: 280),
      placeholder:
          (context, _) => const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.turquoiseDark, AppColors.wood],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
      errorWidget:
          (context, _, __) => const ColoredBox(
            color: AppColors.turquoiseDark,
            child: Center(
              child: Icon(
                Icons.image_not_supported_rounded,
                color: AppColors.cream,
              ),
            ),
          ),
    );
  }
}
