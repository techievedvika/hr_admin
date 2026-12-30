import 'package:flutter/material.dart';
import 'package:online17000ft_new/components/responsive_helper.dart';

class FormSectionCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final Widget child;
  final bool isRequired; // <-- NEW PARAM

  const FormSectionCard({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.child,
    this.isRequired = false, // <-- DEFAULT OPTIONAL
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.12),
            spreadRadius: 0,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            spreadRadius: 0,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // -------- Icon Container --------
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: responsive.responsiveValue(
                    small: 22,
                    medium: 24,
                    large: 26,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              // -------- Label + Required Badge --------
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: responsive.responsiveValue(
                            small: 16,
                            medium: 17,
                            large: 18,
                          ),
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),

                    // -------- SHOW ONLY IF REQUIRED --------
                    if (isRequired)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "Required",
                          style: TextStyle(
                            color: Colors.red.shade600,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          Container(height: 1, color: Colors.grey.shade200),
          const SizedBox(height: 16),

          child,
        ],
      ),
    );
  }
}
