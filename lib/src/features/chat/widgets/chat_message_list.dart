import 'package:flutter/material.dart';

import '../../../domain/chat_message.dart';
import '../../../theme/app_theme.dart';
import 'date_separator.dart';
import 'message_bubble.dart';

class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
    required this.messages,
    required this.currentUserId,
    required this.loadingOlder,
    required this.controller,
  });

  final List<ChatMessage> messages;
  final String currentUserId;
  final bool loadingOlder;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: controller,
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
      itemCount: messages.length + (loadingOlder ? 1 : 0),
      itemBuilder: (context, index) {
        if (loadingOlder && index == messages.length) {
          return const _PaginationLoader();
        }

        final effectiveIndex = messages.length - 1 - index;
        final message = messages[effectiveIndex];
        final previous = effectiveIndex == 0
            ? null
            : messages[effectiveIndex - 1];
        final showDate =
            previous == null ||
            !_sameDay(previous.createdAt, message.createdAt);

        return Column(
          key: ValueKey(message.id),
          children: [
            if (showDate) DateSeparator(date: message.createdAt),
            MessageBubble(
              message: message,
              mine: message.senderId == currentUserId,
            ),
          ],
        );
      },
    );
  }

  bool _sameDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}

class _PaginationLoader extends StatelessWidget {
  const _PaginationLoader();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 12),
      child: Center(
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.lime,
          ),
        ),
      ),
    );
  }
}
