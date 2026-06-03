import 'package:flutter/material.dart';

import '../../../domain/recent_room.dart';
import '../../../theme/app_theme.dart';
import '../../shared/avatar_chip.dart';

class RecentRoomTile extends StatelessWidget {
  const RecentRoomTile({
    super.key,
    required this.room,
    required this.enabled,
    required this.onTap,
  });

  final RecentRoom room;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            AvatarChip(
              name: room.identityName,
              avatarUrl: room.avatarUrl,
              size: 38,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Room #${room.code}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    room.identityName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 15,
              color: AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}
