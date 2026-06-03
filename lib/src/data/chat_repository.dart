import '../domain/anonymous_identity.dart';
import '../domain/chat_message.dart';

abstract class ChatRepository {
  Stream<List<ChatMessage>> watchMessages(String roomCode, {int limit = 30});

  Stream<int> watchMemberCount(String roomCode);

  Future<List<ChatMessage>> loadOlderMessages(
    String roomCode, {
    required DateTime before,
    int limit = 20,
  });

  Future<void> ensureRoom(String roomCode);

  Future<bool> hasCachedRoom(String roomCode);

  Future<void> joinRoom({
    required String roomCode,
    required AnonymousIdentity identity,
  });

  Future<void> registerDeviceToken({
    required String roomCode,
    required AnonymousIdentity identity,
    required String token,
  });

  Future<void> sendMessage({
    required String roomCode,
    required AnonymousIdentity sender,
    required String text,
  });
}
