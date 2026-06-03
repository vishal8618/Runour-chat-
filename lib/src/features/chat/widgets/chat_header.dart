import 'package:flutter/material.dart';

import '../../../data/chat_repository.dart';
import '../../../theme/app_theme.dart';
import '../../room/widgets/room_header.dart';

class ChatHeader extends StatelessWidget {
  const ChatHeader({
    super.key,
    required this.roomCode,
    required this.repository,
  });

  final String roomCode;
  final ChatRepository repository;

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final height = isLandscape ? 72.0 : 116.0;
    final top = isLandscape ? 12.0 : 25.0;
    final dotTop = isLandscape ? 10.0 : 20.0;

    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned(
            top: top,
            left: 29,
            child: SizedBox(
              width: 39,
              height: 39,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.text,
                  size: 18,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFF1E2938),
                  shape: const CircleBorder(),
                ),
              ),
            ),
          ),
          Positioned(
            top: top,
            left: 96,
            right: 96,
            child: StreamBuilder<int>(
              stream: repository.watchMemberCount(roomCode),
              initialData: 1,
              builder: (context, snapshot) {
                final count = snapshot.data ?? 1;
                return RoomTitle(roomCode: roomCode, memberCount: count);
              },
            ),
          ),
          Positioned(
            top: dotTop,
            right: -4,
            child: const SizedBox(
              width: 56,
              height: 56,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
