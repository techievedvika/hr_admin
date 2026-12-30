import 'package:flutter/material.dart';

class DropdownLoader extends StatelessWidget {
  final Color accentColor; // NEW PARAMETER

  const DropdownLoader({
    super.key,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.08), // Light tint background
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accentColor.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: accentColor, // MATCH COLOR
            ),
          ),
          const SizedBox(width: 14),

          Text(
            "Loading...",
            style: TextStyle(
              fontSize: 15,
              color: accentColor.withOpacity(0.9), // MATCH COLOR
              fontWeight: FontWeight.w600,
            ),
          ),

          const Spacer(),

          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 26,
            color: accentColor.withOpacity(0.7), // MATCH COLOR
          ),
        ],
      ),
    );
  }
}
