import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../domain/chat_message.dart';

class OfflineMessageCache {
  OfflineMessageCache._(this._db);

  final Database _db;

  static Future<OfflineMessageCache> open() async {
    final dbPath = await getDatabasesPath();
    final db = await openDatabase(
      p.join(dbPath, 'rumour_messages.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE messages (
            roomCode TEXT NOT NULL,
            id TEXT NOT NULL,
            senderId TEXT NOT NULL,
            senderName TEXT NOT NULL,
            avatarUrl TEXT NOT NULL,
            text TEXT NOT NULL,
            createdAtMillis INTEGER NOT NULL,
            PRIMARY KEY (roomCode, id)
          )
        ''');
        await db.execute(
          'CREATE INDEX messages_room_created_idx '
          'ON messages(roomCode, createdAtMillis DESC)',
        );
      },
    );
    return OfflineMessageCache._(db);
  }

  Future<List<ChatMessage>> latest(String roomCode, {int limit = 30}) async {
    final rows = await _db.query(
      'messages',
      where: 'roomCode = ?',
      whereArgs: [_normalize(roomCode)],
      orderBy: 'createdAtMillis DESC',
      limit: limit,
    );
    return rows.map(_fromRow).toList().reversed.toList();
  }

  Future<bool> hasMessages(String roomCode) async {
    final rows = await _db.query(
      'messages',
      columns: const ['id'],
      where: 'roomCode = ?',
      whereArgs: [_normalize(roomCode)],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<List<ChatMessage>> olderThan(
    String roomCode, {
    required DateTime before,
    int limit = 20,
  }) async {
    final rows = await _db.query(
      'messages',
      where: 'roomCode = ? AND createdAtMillis < ?',
      whereArgs: [_normalize(roomCode), before.millisecondsSinceEpoch],
      orderBy: 'createdAtMillis DESC',
      limit: limit,
    );
    return rows.map(_fromRow).toList().reversed.toList();
  }

  Future<void> saveMessages(String roomCode, List<ChatMessage> messages) async {
    if (messages.isEmpty) return;
    final batch = _db.batch();
    final normalized = _normalize(roomCode);
    for (final message in messages) {
      batch.insert(
        'messages',
        _toRow(normalized, message),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Map<String, Object?> _toRow(String roomCode, ChatMessage message) {
    return {
      'roomCode': roomCode,
      'id': message.id,
      'senderId': message.senderId,
      'senderName': message.senderName,
      'avatarUrl': message.avatarUrl,
      'text': message.text,
      'createdAtMillis': message.createdAt.millisecondsSinceEpoch,
    };
  }

  ChatMessage _fromRow(Map<String, Object?> row) {
    return ChatMessage(
      id: row['id']! as String,
      senderId: row['senderId']! as String,
      senderName: row['senderName']! as String,
      avatarUrl: row['avatarUrl']! as String,
      text: row['text']! as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row['createdAtMillis']! as int,
      ),
    );
  }

  String _normalize(String roomCode) => roomCode.toUpperCase();
}
