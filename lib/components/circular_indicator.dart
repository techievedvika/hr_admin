// circular_loader.dart
import 'package:flutter/material.dart';

class CircularLoader extends StatelessWidget {
  final double size;
  final Color color;
  final double strokeWidth;

  const CircularLoader({
    super.key,
    this.size = 20.0,
    this.color = Colors.white,
    this.strokeWidth = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      width: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        color: color,
      ),
    );
  }
}
