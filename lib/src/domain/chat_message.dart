import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.avatarUrl,
    required this.text,
    required this.createdAt,
    this.pending = false,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String avatarUrl;
  final String text;
  final DateTime createdAt;
  final bool pending;

  Map<String, dynamic> toJson() => {
    'id': id,
    'senderId': senderId,
    'senderName': senderName,
    'avatarUrl': avatarUrl,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
  };

  Map<String, dynamic> toFirestore() => {
    'senderId': senderId,
    'senderName': senderName,
    'avatarUrl': avatarUrl,
    'text': text,
    'createdAt': FieldValue.serverTimestamp(),
    'clientCreatedAt': createdAt.toIso8601String(),
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      senderId: json['senderId'] as String,
      senderName: json['senderName'] as String,
      avatarUrl: json['avatarUrl'] as String,
      text: json['text'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  factory ChatMessage.fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final timestamp = data['createdAt'];
    final fallback = data['clientCreatedAt'] as String?;

    return ChatMessage(
      id: doc.id,
      senderId: data['senderId'] as String,
      senderName: data['senderName'] as String,
      avatarUrl: data['avatarUrl'] as String? ?? '',
      text: data['text'] as String,
      createdAt: timestamp is Timestamp
          ? timestamp.toDate()
          : DateTime.tryParse(fallback ?? '') ?? DateTime.now(),
      pending: doc.metadata.hasPendingWrites,
    );
  }
}
