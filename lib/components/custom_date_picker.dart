import 'package:flutter/material.dart';

class CustomDatePicker extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final Color accentColor;
  final BorderRadius borderRadius;

  /// Callback to notify parent widget
  final Function(String)? onDateSelected;

  /// Allow selecting future dates or not
  final bool allowFutureDates;

  /// NEW: enable or disable picking
  final bool enabled; // ← ADDED

  /// NEW OPTIONAL DATE LIMITS
  final DateTime? firstDate;
  final DateTime? lastDate;

  const CustomDatePicker({
    super.key,
    required this.controller,
    required this.hintText,
    required this.accentColor,
    this.onDateSelected,
    this.allowFutureDates = true,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.firstDate,
    this.lastDate,
    this.enabled = true, // ← NEW DEFAULT
  });

  Future<void> _pickDate(BuildContext context) async {
    if (!enabled) return; // 🔥 Prevent opening picker

    final DateTime now = DateTime.now();

    final DateTime parsedInitial =
    controller.text.isNotEmpty ? (_parseDate(controller.text) ?? now) : now;

    final DateTime safeFirst = firstDate ?? DateTime(2020);
    final DateTime safeLast =
        lastDate ?? (allowFutureDates ? DateTime(2100) : now);

    final DateTime safeInitial =
    parsedInitial.isBefore(safeFirst) ? safeFirst : parsedInitial;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: safeInitial,
      firstDate: safeFirst,
      lastDate: safeLast,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: accentColor,
              onPrimary: Colors.white,
              onSurface: Colors.grey.shade800,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: accentColor),
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final formattedDate = "${picked.day}/${picked.month}/${picked.year}";
      controller.text = formattedDate;

      if (onDateSelected != null) {
        onDateSelected!(formattedDate);
      }
    }
  }

  DateTime? _parseDate(String text) {
    try {
      final parts = text.split('/');
      if (parts.length == 3) {
        return DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      }
    } catch (_) {}
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = controller.text.isNotEmpty;

    return Opacity(
      opacity: enabled ? 1.0 : 0.55, // 🔥 Slight fade when disabled
      child: InkWell(
        onTap: enabled ? () => _pickDate(context) : null, // 🔥 Disable tap
        borderRadius: borderRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: enabled ? Colors.grey.shade50 : Colors.grey.shade200,
            borderRadius: borderRadius,
            border: Border.all(
              color: enabled
                  ? (hasValue
                  ? accentColor.withOpacity(0.3)
                  : Colors.grey.shade300)
                  : Colors.grey.shade400,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: accentColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  controller.text.isEmpty ? hintText : controller.text,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight:
                    controller.text.isEmpty
                        ? FontWeight.w500
                        : FontWeight.w600,
                    color: controller.text.isEmpty
                        ? Colors.grey.shade600
                        : Colors.grey.shade800,
                  ),
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: hasValue ? accentColor : Colors.grey.shade600,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
