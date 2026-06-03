import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/chat_repository.dart';
import '../../data/identity_service.dart';
import '../../data/recent_room_store.dart';
import '../../domain/anonymous_identity.dart';
import '../../domain/recent_room.dart';
import '../../theme/app_theme.dart';
import '../chat/chat_screen.dart';
import 'identity_screen.dart';
import 'widgets/recent_room_tile.dart';
import 'widgets/room_entry_content.dart';

class RoomEntryScreen extends StatefulWidget {
  const RoomEntryScreen({
    super.key,
    required this.repository,
    required this.firebaseReady,
    required this.fcmToken,
  });

  final ChatRepository repository;
  final bool firebaseReady;
  final String? fcmToken;

  @override
  State<RoomEntryScreen> createState() => _RoomEntryScreenState();
}

class _RoomEntryScreenState extends State<RoomEntryScreen> {
  final _roomController = TextEditingController();
  final _focusNode = FocusNode();
  List<RecentRoom> _recentRooms = const [];
  var _busy = false;
  String? _autoJoinedCode;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChanged);
    _loadRecentRooms();
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChanged);
    _roomController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    if (mounted) setState(() {});
  }

  void _handleRoomCodeChanged(String value) {
    if (value.length < 6) {
      _autoJoinedCode = null;
      return;
    }
    if (_busy || value.length != 6 || _autoJoinedCode == value) return;
    _autoJoinedCode = value;
    _joinRoom();
  }

  Future<void> _createRoom() async {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    final code = List.generate(
      6,
      (_) => alphabet[random.nextInt(alphabet.length)],
    ).join();
    _roomController.text = code;
    await _joinRoom(showIdentity: true);
  }

  Future<void> _joinRoom({bool showIdentity = true}) async {
    final code = _roomController.text.trim().replaceAll(RegExp(r'\s+'), '');
    if (code.length < 4) {
      _showError('Enter a room code.');
      return;
    }

    setState(() => _busy = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final service = IdentityService(prefs);
      final recentStore = RecentRoomStore(prefs);
      final normalizedCode = code.toUpperCase();
      final hasRecentRoom = recentStore.load().any(
        (room) => room.code.toUpperCase() == normalizedCode,
      );
      final canOpenOffline =
          hasRecentRoom ||
          service.hasIdentityForRoom(code) ||
          await widget.repository.hasCachedRoom(code);

      if (!canOpenOffline) {
        await widget.repository
            .ensureRoom(code)
            .timeout(const Duration(seconds: 8));
      }

      final identity = await service.identityForRoom(code);

      if (canOpenOffline) {
        _syncJoinInBackground(code, identity);
      } else {
        await widget.repository
            .joinRoom(roomCode: code, identity: identity)
            .timeout(const Duration(seconds: 8));
      }
      _registerNotifications(code, identity);

      final rooms = await recentStore.touch(roomCode: code, identity: identity);
      if (!mounted) return;
      setState(() => _recentRooms = rooms);

      final route = showIdentity
          ? IdentityScreen(
              roomCode: code.toUpperCase(),
              identity: identity,
              repository: widget.repository,
              firebaseReady: widget.firebaseReady,
              fcmToken: widget.fcmToken,
            )
          : ChatScreen(
              roomCode: code.toUpperCase(),
              identity: identity,
              repository: widget.repository,
              firebaseReady: widget.firebaseReady,
              fcmToken: widget.fcmToken,
            );

      _focusNode.unfocus();
      _roomController.clear();
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => route));
    } catch (_) {
      _showError('Could not join this room. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openRecentRoom(RecentRoom room) async {
    _roomController.text = room.code;
    await _joinRoom(showIdentity: false);
  }

  void _syncJoinInBackground(String roomCode, AnonymousIdentity identity) {
    widget.repository
        .joinRoom(roomCode: roomCode, identity: identity)
        .timeout(const Duration(seconds: 8))
        .catchError((_) {});
  }

  void _registerNotifications(String roomCode, AnonymousIdentity identity) {
    final token = widget.fcmToken;
    if (token == null || token.isEmpty) return;
    widget.repository
        .registerDeviceToken(
          roomCode: roomCode,
          identity: identity,
          token: token,
        )
        .timeout(const Duration(seconds: 8))
        .catchError((_) {});
  }

  Future<void> _loadRecentRooms() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _recentRooms = RecentRoomStore(prefs).load());
  }

  void _showRecentRooms() {
    if (_recentRooms.isEmpty) {
      _createRoom();
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.appPanel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recent rooms',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              for (final room in _recentRooms.take(6))
                RecentRoomTile(
                  room: room,
                  enabled: !_busy,
                  onTap: () {
                    Navigator.of(context).pop();
                    _openRecentRoom(room);
                  },
                ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _createRoom();
                },
                child: const Text('Create new room'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: RoomEntryContent(
          controller: _roomController,
          focusNode: _focusNode,
          busy: _busy,
          onCodeChanged: _handleRoomCodeChanged,
          onJoin: () => _joinRoom(),
          onLogoLongPress: _showRecentRooms,
        ),
      ),
    );
  }
}
