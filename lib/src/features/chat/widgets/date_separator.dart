import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../theme/app_theme.dart';

class DateSeparator extends StatelessWidget {
  const DateSeparator({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final label = _labelFor(date);

    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF1E2938),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Roboto',
              color: AppColors.text.withValues(alpha: 0.72),
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  String _labelFor(DateTime value) {
    final dateOnly = DateTime(value.year, value.month, value.day);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (dateOnly == today) return 'Today';
    if (dateOnly == yesterday) return 'Yesterday';
    return DateFormat('MMM d, yyyy').format(value);
  }
}
