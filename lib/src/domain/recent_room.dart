import 'dart:convert';

class RecentRoom {
  const RecentRoom({
    required this.code,
    required this.identityName,
    required this.avatarUrl,
    required this.lastOpenedAt,
  });

  final String code;
  final String identityName;
  final String avatarUrl;
  final DateTime lastOpenedAt;

  Map<String, dynamic> toJson() => {
    'code': code,
    'identityName': identityName,
    'avatarUrl': avatarUrl,
    'lastOpenedAt': lastOpenedAt.toIso8601String(),
  };

  factory RecentRoom.fromJson(Map<String, dynamic> json) {
    return RecentRoom(
      code: json['code'] as String,
      identityName: json['identityName'] as String,
      avatarUrl: json['avatarUrl'] as String? ?? '',
      lastOpenedAt: DateTime.parse(json['lastOpenedAt'] as String),
    );
  }

  static List<RecentRoom> decodeList(String? value) {
    if (value == null || value.isEmpty) return [];
    final items = jsonDecode(value) as List<dynamic>;
    return items
        .map((item) => RecentRoom.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static String encodeList(List<RecentRoom> rooms) {
    return jsonEncode(rooms.map((room) => room.toJson()).toList());
  }
}
