import 'package:flutter/material.dart';

import 'data/chat_repository.dart';
import 'features/room/room_entry_screen.dart';
import 'theme/app_theme.dart';

class RumourApp extends StatelessWidget {
  const RumourApp({
    super.key,
    required this.repository,
    required this.firebaseReady,
  });

  final ChatRepository repository;
  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rumour',
      theme: AppTheme.dark(),
      home: RoomEntryScreen(
        repository: repository,
        firebaseReady: firebaseReady,
      ),
    );
  }
}
