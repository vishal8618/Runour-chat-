import 'dart:convert';

class AnonymousIdentity {
  const AnonymousIdentity({
    required this.id,
    required this.name,
    required this.avatarUrl,
  });

  final String id;
  final String name;
  final String avatarUrl;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'avatarUrl': avatarUrl,
  };

  factory AnonymousIdentity.fromJson(Map<String, dynamic> json) {
    return AnonymousIdentity(
      id: json['id'] as String,
      name: json['name'] as String,
      avatarUrl: json['avatarUrl'] as String,
    );
  }

  String encode() => jsonEncode(toJson());

  factory AnonymousIdentity.decode(String value) {
    return AnonymousIdentity.fromJson(
      jsonDecode(value) as Map<String, dynamic>,
    );
  }
}
