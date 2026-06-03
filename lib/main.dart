import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'firebase_options.dart';
import 'src/app.dart';
import 'src/data/chat_repository.dart';
import 'src/data/firestore_chat_repository.dart';
import 'src/data/local_chat_repository.dart';
import 'src/data/offline_message_cache.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.black,
      systemNavigationBarColor: Colors.black,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  ChatRepository repository;
  var firebaseReady = false;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    repository = FirestoreChatRepository(
      cache: await OfflineMessageCache.open(),
    );
    firebaseReady = true;
  } catch (_) {
    repository = await LocalChatRepository.create();
  }

  runApp(RumourApp(repository: repository, firebaseReady: firebaseReady));
}
