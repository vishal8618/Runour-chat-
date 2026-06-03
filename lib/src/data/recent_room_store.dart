import 'package:shared_preferences/shared_preferences.dart';

import '../domain/anonymous_identity.dart';
import '../domain/recent_room.dart';

class RecentRoomStore {
  RecentRoomStore(this._prefs);

  static const _key = 'recent_rooms';

  final SharedPreferences _prefs;

  List<RecentRoom> load() {
    final rooms = RecentRoom.decodeList(_prefs.getString(_key));
    rooms.sort((a, b) => b.lastOpenedAt.compareTo(a.lastOpenedAt));
    return rooms;
  }

  Future<List<RecentRoom>> touch({
    required String roomCode,
    required AnonymousIdentity identity,
  }) async {
    final normalized = roomCode.toUpperCase();
    final rooms = load()
        .where((room) => room.code.toUpperCase() != normalized)
        .toList();

    rooms.insert(
      0,
      RecentRoom(
        code: normalized,
        identityName: identity.name,
        avatarUrl: identity.avatarUrl,
        lastOpenedAt: DateTime.now(),
      ),
    );

    final trimmed = rooms.take(12).toList();
    await _prefs.setString(_key, RecentRoom.encodeList(trimmed));
    return trimmed;
  }
}
