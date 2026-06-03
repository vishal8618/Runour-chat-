import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../data/chat_repository.dart';
import '../../../theme/app_theme.dart';

class RoomHeader extends StatelessWidget {
  const RoomHeader({
    super.key,
    required this.roomCode,
    required this.repository,
    required this.onBack,
  });

  final String roomCode;
  final ChatRepository repository;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CircleButton(
          icon: Icons.arrow_back_ios_new_rounded,
          onPressed: onBack,
        ),
        Expanded(
          child: StreamBuilder<int>(
            stream: repository.watchMemberCount(roomCode),
            initialData: 1,
            builder: (context, snapshot) {
              final count = snapshot.data ?? 1;
              return RoomTitle(roomCode: roomCode, memberCount: count);
            },
          ),
        ),
        const _BlackDot(),
      ],
    );
  }
}

class RoomTitle extends StatelessWidget {
  const RoomTitle({
    super.key,
    required this.roomCode,
    required this.memberCount,
  });

  final String roomCode;
  final int memberCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Room #$roomCode',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Roboto',
            color: AppColors.text,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          '$memberCount ${memberCount == 1 ? 'member' : 'members'}',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(color: AppColors.muted, fontSize: 14),
        ),
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 39,
      height: 39,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.text, size: 18),
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xFF1E2938),
          shape: const CircleBorder(),
        ),
      ),
    );
  }
}

class _BlackDot extends StatelessWidget {
  const _BlackDot();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 39,
      height: 39,
      child: DecoratedBox(
        decoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle),
      ),
    );
  }
}
