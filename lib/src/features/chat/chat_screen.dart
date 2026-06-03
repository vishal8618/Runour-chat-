import 'package:flutter/material.dart';

import '../../data/chat_repository.dart';
import '../../data/firestore_chat_repository.dart';
import '../../domain/anonymous_identity.dart';
import '../../domain/chat_message.dart';
import '../../theme/app_theme.dart';
import 'widgets/chat_composer.dart';
import 'widgets/chat_empty_state.dart';
import 'widgets/chat_header.dart';
import 'widgets/chat_message_list.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.roomCode,
    required this.identity,
    required this.repository,
    required this.firebaseReady,
    required this.fcmToken,
  });

  final String roomCode;
  final AnonymousIdentity identity;
  final ChatRepository repository;
  final bool firebaseReady;
  final String? fcmToken;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final List<ChatMessage> _olderMessages = [];
  final List<ChatMessage> _localEchoes = [];
  var _loadingOlder = false;
  String? _lastRenderedMessageId;
  var _lastKeyboardInset = 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController.addListener(_loadMoreNearTop);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (!mounted) return;
    final view = View.of(context);
    final keyboardInset = view.viewInsets.bottom / view.devicePixelRatio;
    if (keyboardInset != _lastKeyboardInset) {
      _lastKeyboardInset = keyboardInset;
      _scrollToBottom(animated: false);
    }
  }

  Future<void> _send() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    _messageController.clear();

    final echo = ChatMessage(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      senderId: widget.identity.id,
      senderName: widget.identity.name,
      avatarUrl: widget.identity.avatarUrl,
      text: text,
      createdAt: DateTime.now(),
      pending: true,
    );
    setState(() => _localEchoes.add(echo));
    _scrollToBottom();

    try {
      await widget.repository.sendMessage(
        roomCode: widget.roomCode,
        sender: widget.identity,
        text: text,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Message failed: $error')));
    }
  }

  Future<void> _loadMoreNearTop() async {
    if (!_scrollController.hasClients ||
        _scrollController.position.extentAfter > 120 ||
        _loadingOlder) {
      return;
    }
    final visible = await widget.repository
        .watchMessages(widget.roomCode)
        .first;
    final first = [..._olderMessages, ...visible].firstOrNull;
    if (first == null) return;

    setState(() => _loadingOlder = true);
    final older = await widget.repository.loadOlderMessages(
      widget.roomCode,
      before: first.createdAt,
    );
    if (!mounted) return;
    setState(() {
      final existingIds = _olderMessages.map((message) => message.id).toSet();
      _olderMessages.insertAll(
        0,
        older.where((message) => !existingIds.contains(message.id)),
      );
      _loadingOlder = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            ChatHeader(
              roomCode: widget.roomCode,
              repository: widget.repository,
            ),
            Expanded(
              child: StreamBuilder<List<ChatMessage>>(
                stream: widget.repository.watchMessages(widget.roomCode),
                builder: (context, snapshot) {
                  final liveMessages = snapshot.data ?? const <ChatMessage>[];
                  final localEchoes = _visibleLocalEchoes(liveMessages);
                  final messages = _mergeMessages(
                    _olderMessages,
                    liveMessages,
                    localEchoes,
                  );

                  _removeDeliveredEchoes(liveMessages);
                  _keepLatestMessageVisible(messages);

                  if (messages.isEmpty &&
                      snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.lime),
                    );
                  }

                  if (messages.isEmpty &&
                      snapshot.error is OfflineMessagesUnavailableException) {
                    return const ChatEmptyState(
                      message: 'Connect to the internet to load this room.',
                    );
                  }

                  if (messages.isEmpty) {
                    return const ChatEmptyState(message: 'No messages yet.');
                  }

                  return ChatMessageList(
                    messages: messages,
                    currentUserId: widget.identity.id,
                    loadingOlder: _loadingOlder,
                    controller: _scrollController,
                  );
                },
              ),
            ),
            ChatComposer(controller: _messageController, onSend: _send),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }

  List<ChatMessage> _mergeMessages(
    List<ChatMessage> older,
    List<ChatMessage> live,
    List<ChatMessage> echoes,
  ) {
    final all = <String, ChatMessage>{};
    for (final message in [...older, ...live, ...echoes]) {
      all[message.id] = message;
    }
    final messages = all.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return messages;
  }

  List<ChatMessage> _visibleLocalEchoes(List<ChatMessage> liveMessages) {
    return _localEchoes
        .where((echo) => !_hasMatchingLiveMessage(echo, liveMessages))
        .toList();
  }

  void _removeDeliveredEchoes(List<ChatMessage> liveMessages) {
    if (_localEchoes.isEmpty || liveMessages.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final before = _localEchoes.length;
      _localEchoes.removeWhere(
        (echo) => _hasMatchingLiveMessage(echo, liveMessages),
      );
      if (_localEchoes.length != before) setState(() {});
    });
  }

  bool _hasMatchingLiveMessage(
    ChatMessage echo,
    List<ChatMessage> liveMessages,
  ) {
    return liveMessages.any(
      (message) =>
          message.senderId == echo.senderId &&
          message.text == echo.text &&
          message.createdAt.difference(echo.createdAt).abs() <
              const Duration(seconds: 30),
    );
  }

  void _keepLatestMessageVisible(List<ChatMessage> messages) {
    final latestId = messages.lastOrNull?.id;
    if (latestId == null || latestId == _lastRenderedMessageId) return;

    final shouldAnimate = _lastRenderedMessageId != null;
    _lastRenderedMessageId = latestId;
    _scrollToBottom(animated: shouldAnimate);
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      if (animated) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(0);
      }
    });
  }
}
