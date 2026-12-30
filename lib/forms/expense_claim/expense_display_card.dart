import 'dart:io';
import 'package:flutter/material.dart';
import 'package:online17000ft_new/components/responsive_helper.dart';

class ExpenseDisplayCard extends StatelessWidget {
  final String date;
  final String head;
  final String amount;
  final String description;
  final List<String> images;
  final VoidCallback onDelete;
  final Color color;

  const ExpenseDisplayCard({
    super.key,
    required this.date,
    required this.head,
    required this.amount,
    required this.description,
    required this.images,
    required this.onDelete,
    this.color = Colors.teal,
  });

  bool isPdf(String path) {
    return path.toLowerCase().endsWith('.pdf');
  }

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
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  color: color,
                  size: responsive.responsiveValue(
                    small: 22,
                    medium: 24,
                    large: 26,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Text(
                  head,
                  style: TextStyle(
                    fontSize: responsive.responsiveValue(
                      small: 16,
                      medium: 17,
                      large: 18,
                    ),
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),

              IconButton(
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_rounded,
                  color: Colors.red,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          Divider(color: Colors.grey.shade200, height: 1),
          const SizedBox(height: 16),

          /// DATE + AMOUNT
          Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 18,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 6),

              Text(
                date,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
              ),

              const SizedBox(width: 18),

              Icon(
                Icons.currency_rupee_rounded,
                size: 18,
                color: Colors.grey.shade600,
              ),

              Text(
                amount,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          /// DESCRIPTION
          Text(
            description,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade800,
            ),
          ),

          /// FILES
          if (images.isNotEmpty) ...[
            const SizedBox(height: 14),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: images.map((path) {
                final pdf = isPdf(path);

                return Container(
                  height: 75,
                  width: 75,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.grey.shade300,
                    ),
                    color: pdf
                        ? Colors.red.shade50
                        : Colors.grey.shade100,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: pdf
                        ? Column(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.picture_as_pdf,
                          color: Colors.red,
                          size: 30,
                        ),
                        SizedBox(height: 2),
                        Text(
                          "PDF",
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    )
                        : Image.file(
                      File(path),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}