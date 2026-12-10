import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    required this.imageUrl,
    this.height = 220,
    this.borderRadius = 16,
    super.key,
  });

  final String imageUrl;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          height: height,
          color: AppConstants.line,
          alignment: Alignment.center,
          child: const Icon(Icons.image_outlined, color: AppConstants.mutedInk),
        ),
        errorWidget: (context, url, error) => Container(
          height: height,
          color: AppConstants.line,
          alignment: Alignment.center,
          child: const Icon(
            Icons.local_cafe_outlined,
            color: AppConstants.primary,
            size: 40,
          ),
        ),
      ),
    );
  }
}
