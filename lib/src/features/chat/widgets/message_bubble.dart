import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../domain/chat_message.dart';
import '../../../theme/app_theme.dart';

class _BubbleMetrics {
  static const maxWidth = 317.0;
  static const horizontalScreenPadding = 72.0;
  static const fallbackMinWidth = 260.0;
  static const bottomGap = 28.0;
}

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message, required this.mine});

  final ChatMessage message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final maxWidth = _maxBubbleWidth(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: _BubbleMetrics.bottomGap),
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          _SenderLabel(label: mine ? 'You' : _senderHandle(message.senderName)),
          Align(
            alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
            child: IntrinsicWidth(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: _BubbleBody(message: message, mine: mine),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _senderHandle(String senderName) {
    final compact = senderName.replaceAll(RegExp(r'\s+'), '');
    if (compact.isEmpty) return '@Anonymous';
    return '@$compact';
  }

  double _maxBubbleWidth(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    if (screenWidth > 430) return _BubbleMetrics.maxWidth;
    return (screenWidth - _BubbleMetrics.horizontalScreenPadding).clamp(
      _BubbleMetrics.fallbackMinWidth,
      _BubbleMetrics.maxWidth,
    );
  }
}

class _SenderLabel extends StatelessWidget {
  const _SenderLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 1, right: 1, bottom: 7),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Roboto',
          color: AppColors.text,
          fontSize: 13.23,
          height: 1,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _BubbleBody extends StatelessWidget {
  const _BubbleBody({required this.message, required this.mine});

  final ChatMessage message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: mine ? AppColors.bubbleMine : AppColors.bubble,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: GoogleFonts.inter(
                color: mine ? Colors.black : AppColors.text,
                height: 1.38,
                fontSize: 13.23,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                DateFormat('HH:mm').format(message.createdAt),
                style: GoogleFonts.inter(
                  color: mine
                      ? Colors.black.withValues(alpha: 0.54)
                      : AppColors.muted,
                  fontSize: 11.34,
                  height: 1,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
