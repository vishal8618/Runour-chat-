import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../domain/anonymous_identity.dart';

class IdentityService {
  IdentityService(this._prefs);

  final SharedPreferences _prefs;
  final _uuid = const Uuid();

  Future<AnonymousIdentity> identityForRoom(String roomCode) async {
    final key = _storageKey(roomCode);
    final cached = _prefs.getString(key);
    if (cached != null) {
      return AnonymousIdentity.decode(cached);
    }

    final identity = await _fetchIdentity();
    await _prefs.setString(key, identity.encode());
    return identity;
  }

  bool hasIdentityForRoom(String roomCode) {
    return _prefs.containsKey(_storageKey(roomCode));
  }

  Future<AnonymousIdentity> _fetchIdentity() async {
    try {
      final response = await http
          .get(Uri.parse('https://randomuser.me/api/'))
          .timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final user =
            (body['results'] as List<dynamic>).first as Map<String, dynamic>;
        final picture = user['picture'] as Map<String, dynamic>;
        final login = user['login'] as Map<String, dynamic>;
        final id = login['uuid'] as String? ?? _uuid.v4();
        return AnonymousIdentity(
          id: id,
          name: _aliasFromSeed(id),
          avatarUrl: picture['thumbnail'] as String,
        );
      }
    } catch (_) {
      // A deterministic local fallback keeps the flow usable without network.
    }

    final id = _uuid.v4();
    return AnonymousIdentity(id: id, name: _aliasFromSeed(id), avatarUrl: '');
  }

  String _aliasFromSeed(String seed) {
    const adjectives = [
      'Brave',
      'Quiet',
      'Neon',
      'Velvet',
      'Solar',
      'Swift',
      'Hidden',
      'Lucky',
    ];
    const animals = [
      'Badger',
      'Panther',
      'Falcon',
      'Otter',
      'Raven',
      'Tiger',
      'Koala',
      'Fox',
    ];
    final hash = seed.hashCode.abs();
    return '${adjectives[hash % adjectives.length]} ${animals[(hash ~/ adjectives.length) % animals.length]}';
  }

  String _storageKey(String roomCode) => 'identity:${roomCode.toUpperCase()}';
}
