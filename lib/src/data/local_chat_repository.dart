import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../domain/anonymous_identity.dart';
import '../domain/chat_message.dart';
import 'chat_repository.dart';

class LocalChatRepository implements ChatRepository {
  LocalChatRepository._(this._prefs);

  final SharedPreferences _prefs;
  final _uuid = const Uuid();
  final Map<String, StreamController<List<ChatMessage>>> _controllers = {};

  static Future<LocalChatRepository> create() async {
    return LocalChatRepository._(await SharedPreferences.getInstance());
  }

  @override
  Future<void> ensureRoom(String roomCode) async {
    final key = _roomKey(roomCode);
    if (!_prefs.containsKey(key)) {
      await _save(roomCode, const []);
    }
  }

  @override
  Future<bool> hasCachedRoom(String roomCode) async {
    return _load(roomCode).isNotEmpty;
  }

  @override
  Future<void> joinRoom({
    required String roomCode,
    required AnonymousIdentity identity,
  }) async {
    await ensureRoom(roomCode);
    final key = _membersKey(roomCode);
    final members = _prefs.getStringList(key) ?? <String>[];
    if (!members.contains(identity.id)) {
      members.add(identity.id);
      await _prefs.setStringList(key, members);
    }
  }

  @override
  Future<void> registerDeviceToken({
    required String roomCode,
    required AnonymousIdentity identity,
    required String token,
  }) async {}

  @override
  Stream<int> watchMemberCount(String roomCode) async* {
    await ensureRoom(roomCode);
    yield (_prefs.getStringList(_membersKey(roomCode)) ?? const <String>[])
        .length;
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String roomCode, {int limit = 30}) {
    final normalized = roomCode.toUpperCase();
    final controller = _controllers.putIfAbsent(
      normalized,
      () => StreamController<List<ChatMessage>>.broadcast(
        onListen: () async {
          await ensureRoom(normalized);
          _emit(normalized, limit: limit);
        },
      ),
    );
    return controller.stream;
  }

  @override
  Future<List<ChatMessage>> loadOlderMessages(
    String roomCode, {
    required DateTime before,
    int limit = 20,
  }) async {
    final messages = _load(
      roomCode,
    ).where((message) => message.createdAt.isBefore(before)).toList();
    final start = messages.length > limit ? messages.length - limit : 0;
    return messages.sublist(start);
  }

  @override
  Future<void> sendMessage({
    required String roomCode,
    required AnonymousIdentity sender,
    required String text,
  }) async {
    await joinRoom(roomCode: roomCode, identity: sender);
    final messages = _load(roomCode);
    messages.add(
      ChatMessage(
        id: _uuid.v4(),
        senderId: sender.id,
        senderName: sender.name,
        avatarUrl: sender.avatarUrl,
        text: text,
        createdAt: DateTime.now(),
      ),
    );
    await _save(roomCode, messages);
    _emit(roomCode);
  }

  List<ChatMessage> _load(String roomCode) {
    final raw = _prefs.getString(_roomKey(roomCode));
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => ChatMessage.fromJson(item as Map<String, dynamic>))
        .where((message) => !_isLegacyStarterMessage(message))
        .toList();
  }

  bool _isLegacyStarterMessage(ChatMessage message) {
    return message.senderId == 'system' || message.senderId == 'system-2';
  }

  Future<void> _save(String roomCode, List<ChatMessage> messages) {
    final raw = jsonEncode(
      messages.map((message) => message.toJson()).toList(),
    );
    return _prefs.setString(_roomKey(roomCode), raw);
  }

  void _emit(String roomCode, {int limit = 30}) {
    final normalized = roomCode.toUpperCase();
    final messages = _load(normalized);
    final start = messages.length > limit ? messages.length - limit : 0;
    _controllers[normalized]?.add(messages.sublist(start));
  }

  String _roomKey(String roomCode) => 'room:${roomCode.toUpperCase()}';

  String _membersKey(String roomCode) => 'members:${roomCode.toUpperCase()}';
}
