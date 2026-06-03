import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/anonymous_identity.dart';
import '../domain/chat_message.dart';
import 'chat_repository.dart';
import 'offline_message_cache.dart';

class FirestoreChatRepository implements ChatRepository {
  FirestoreChatRepository({
    FirebaseFirestore? firestore,
    required OfflineMessageCache cache,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _cache = cache {
    _firestore.settings = const Settings(persistenceEnabled: true);
  }

  final FirebaseFirestore _firestore;
  final OfflineMessageCache _cache;

  @override
  Future<void> ensureRoom(String roomCode) async {
    final ref = _firestore.collection('rooms').doc(roomCode.toUpperCase());
    await ref.set({
      'code': roomCode.toUpperCase(),
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<bool> hasCachedRoom(String roomCode) {
    return _cache.hasMessages(roomCode);
  }

  @override
  Future<void> joinRoom({
    required String roomCode,
    required AnonymousIdentity identity,
  }) async {
    try {
      await ensureRoom(roomCode);
      final memberRef = _firestore
          .collection('rooms')
          .doc(roomCode.toUpperCase())
          .collection('members')
          .doc(identity.id);

      final existing = await memberRef.get();
      if (existing.exists) {
        await memberRef.set({
          'id': identity.id,
          'name': identity.name,
          'avatarUrl': identity.avatarUrl,
          'lastSeenAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } else {
        await memberRef.set({
          'id': identity.id,
          'name': identity.name,
          'avatarUrl': identity.avatarUrl,
          'joinedAt': FieldValue.serverTimestamp(),
          'lastSeenAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (_) {
      // Member count is useful, but it should never block joining or messaging.
    }
  }

  @override
  Future<void> registerDeviceToken({
    required String roomCode,
    required AnonymousIdentity identity,
    required String token,
  }) async {
    if (token.isEmpty) return;
    await _member(roomCode, identity.id).set({
      'id': identity.id,
      'name': identity.name,
      'avatarUrl': identity.avatarUrl,
      'fcmTokens': FieldValue.arrayUnion([token]),
      'notificationsEnabled': true,
      'lastTokenUpdatedAt': FieldValue.serverTimestamp(),
      'lastSeenAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Stream<int> watchMemberCount(String roomCode) {
    return _firestore
        .collection('rooms')
        .doc(roomCode.toUpperCase())
        .collection('members')
        .snapshots()
        .map((snapshot) => snapshot.size);
  }

  @override
  Stream<List<ChatMessage>> watchMessages(
    String roomCode, {
    int limit = 30,
  }) async* {
    final cached = await _cache.latest(roomCode, limit: limit);
    if (cached.isNotEmpty) yield cached;

    try {
      await for (final snapshot
          in _messages(roomCode)
              .orderBy('createdAt', descending: true)
              .limit(limit)
              .snapshots(includeMetadataChanges: true)) {
        final messages = snapshot.docs
            .map(ChatMessage.fromFirestore)
            .toList()
            .reversed
            .toList();
        await _cache.saveMessages(roomCode, messages);
        yield messages;
      }
    } catch (error) {
      if (cached.isEmpty) throw OfflineMessagesUnavailableException();
    }
  }

  @override
  Future<List<ChatMessage>> loadOlderMessages(
    String roomCode, {
    required DateTime before,
    int limit = 20,
  }) async {
    try {
      final snapshot = await _messages(roomCode)
          .orderBy('createdAt', descending: true)
          .startAfter([Timestamp.fromDate(before)])
          .limit(limit)
          .get(const GetOptions(source: Source.serverAndCache));

      final messages = snapshot.docs
          .map(ChatMessage.fromFirestore)
          .toList()
          .reversed
          .toList();
      await _cache.saveMessages(roomCode, messages);
      return messages;
    } catch (_) {
      return _cache.olderThan(roomCode, before: before, limit: limit);
    }
  }

  @override
  Future<void> sendMessage({
    required String roomCode,
    required AnonymousIdentity sender,
    required String text,
  }) async {
    unawaited(joinRoom(roomCode: roomCode, identity: sender));
    final messageRef = _messages(roomCode).doc();
    final message = ChatMessage(
      id: messageRef.id,
      senderId: sender.id,
      senderName: sender.name,
      avatarUrl: sender.avatarUrl,
      text: text,
      createdAt: DateTime.now(),
    );

    await _cache.saveMessages(roomCode, [message]);
    await messageRef.set(message.toFirestore());
    unawaited(
      _firestore.collection('rooms').doc(roomCode.toUpperCase()).set({
        'updatedAt': FieldValue.serverTimestamp(),
        'lastMessagePreview': text,
      }, SetOptions(merge: true)),
    );
  }

  CollectionReference<Map<String, dynamic>> _messages(String roomCode) {
    return _firestore
        .collection('rooms')
        .doc(roomCode.toUpperCase())
        .collection('messages');
  }

  DocumentReference<Map<String, dynamic>> _member(
    String roomCode,
    String memberId,
  ) {
    return _firestore
        .collection('rooms')
        .doc(roomCode.toUpperCase())
        .collection('members')
        .doc(memberId);
  }
}

class OfflineMessagesUnavailableException implements Exception {}
