import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/chat_repository.dart';
import '../../domain/anonymous_identity.dart';
import '../../theme/app_theme.dart';
import '../chat/chat_screen.dart';
import 'widgets/identity_card.dart';
import 'widgets/room_header.dart';

class IdentityScreen extends StatelessWidget {
  const IdentityScreen({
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
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLandscape = constraints.maxWidth > constraints.maxHeight;
            final topGap = isLandscape ? 18.0 : 32.0;
            final cardGap = isLandscape ? 18.0 : constraints.maxHeight * 0.34;
            final bottomGap = isLandscape ? 24.0 : 48.0;

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 29),
                  child: Column(
                    children: [
                      SizedBox(height: topGap),
                      RoomHeader(
                        roomCode: roomCode,
                        repository: repository,
                        onBack: () => Navigator.of(context).pop(),
                      ),
                      SizedBox(height: cardGap),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 462),
                        child: IdentityCard(identity: identity),
                      ),
                      const SizedBox(height: 32),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 462),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.lime.withValues(alpha: 0.22),
                                blurRadius: 24,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: () => _openChat(context),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(60),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              'Acknowledge and continue',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: bottomGap),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openChat(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          roomCode: roomCode,
          identity: identity,
          repository: repository,
          firebaseReady: firebaseReady,
          fcmToken: fcmToken,
        ),
      ),
    );
  }
}
