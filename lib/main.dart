import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'src/app.dart';
import 'src/data/chat_repository.dart';
import 'src/data/firestore_chat_repository.dart';
import 'src/data/local_chat_repository.dart';
import 'src/data/offline_message_cache.dart';
import 'src/notifications/fcm_service.dart';
import 'src/theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  ChatRepository repository;
  var firebaseReady = false;
  String? fcmToken;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    repository = FirestoreChatRepository(
      cache: await OfflineMessageCache.open(),
    );
    fcmToken = await FcmService().configure();
    firebaseReady = true;
  } catch (_) {
    repository = await LocalChatRepository.create();
  }

  runApp(
    RumourApp(
      repository: repository,
      firebaseReady: firebaseReady,
      themeController: await ThemeController.create(),
      fcmToken: fcmToken,
    ),
  );
}
