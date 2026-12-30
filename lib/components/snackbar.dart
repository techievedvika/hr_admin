import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'color_const.dart';


// Alternative version with even more polish (optional)
customSnackbarPremium(String title, String subtitle, String type) {
  IconData icon;
  List<Color> gradientColors;
  Color shadowColor;

  switch (type.toLowerCase()) {
    case "error":
      icon = Icons.cancel_rounded;
      gradientColors = [Colors.red.shade400, Colors.red.shade600];
      shadowColor = Colors.red.shade400;
      break;
    case "success":
      icon = Icons.check_circle_rounded;
      gradientColors = [Colors.green.shade400, Colors.green.shade600];
      shadowColor = Colors.green.shade400;
      break;
    case "warning":
      icon = Icons.warning_amber_rounded;
      gradientColors = [Colors.orange.shade400, Colors.orange.shade600];
      shadowColor = Colors.orange.shade400;
      break;
    case "download":
      icon = Icons.cloud_download_rounded;
      gradientColors = [Colors.blue.shade400, Colors.blue.shade600];
      shadowColor = Colors.blue.shade400;
      break;
    default:
      icon = Icons.info_rounded;
      gradientColors = [AppColors.primary, AppColors.primary.withOpacity(0.8)];
      shadowColor = AppColors.primary;
  }

  Get.rawSnackbar(
    messageText: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withOpacity(0.5),
            blurRadius: 24,
            offset: const Offset(0, 8),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Row(
        children: [
          // Animated Icon Container
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withOpacity(0.4),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        offset: Offset(0, 1),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Close Button
          Material(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    snackPosition: SnackPosition.TOP,
    backgroundColor: Colors.transparent,
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    borderRadius: 20,
    duration: const Duration(seconds: 3),
    isDismissible: true,
    dismissDirection: DismissDirection.horizontal,
    animationDuration: const Duration(milliseconds: 500),
    forwardAnimationCurve: Curves.elasticOut,
    reverseAnimationCurve: Curves.easeInCubic,
  );
}