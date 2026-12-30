import 'package:flutter/material.dart';
import '../components/color_const.dart';

/// Callback for picking an image
typedef ImageSourceCallback = void Function();

class ImageSourceSheet extends StatelessWidget {
  final ImageSourceCallback? onCameraTap;
  final ImageSourceCallback? onGalleryTap;

  /// Control visibility of buttons
  final bool showCamera;
  final bool showGallery;

  const ImageSourceSheet({
    super.key,
    this.onCameraTap,
    this.onGalleryTap,
    this.showCamera = true,
    this.showGallery = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Center(
            child: Text(
              "Select Image",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (showCamera)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 12),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    if (onCameraTap != null) onCameraTap!();
                  },
                  child: const Text(
                    "Camera",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              if (showGallery)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 12),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    if (onGalleryTap != null) onGalleryTap!();
                  },
                  child: const Text(
                    "Gallery",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
