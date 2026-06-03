import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rumour_app/src/theme/theme_controller.dart';

import '../../../app.dart';
import '../../../theme/app_theme.dart';
import '../../shared/rumour_logo.dart';
import 'room_code_input.dart';

class RoomEntryContent extends StatefulWidget {
  const RoomEntryContent({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.busy,
    required this.onCodeChanged,
    required this.onJoin,
    required this.onLogoLongPress,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool busy;
  final ValueChanged<String> onCodeChanged;
  final VoidCallback onJoin;
  final VoidCallback onLogoLongPress;

  @override
  State<RoomEntryContent> createState() => _RoomEntryContentState();
}

class _RoomEntryContentState extends State<RoomEntryContent>
    with WidgetsBindingObserver {
  final _scrollController = ScrollController();
  final _inputKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.focusNode.addListener(_handleFocusChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.focusNode.removeListener(_handleFocusChanged);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (widget.focusNode.hasFocus) _ensureInputVisible();
  }

  void _handleFocusChanged() {
    if (widget.focusNode.hasFocus) _ensureInputVisible();
  }

  void _ensureInputVisible() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _inputKey.currentContext;
      if (context == null || !mounted) return;
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        alignment: 0.86,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final keyboardOpen = mediaQuery.viewInsets.bottom > 0;
    final isLandscape = mediaQuery.orientation == Orientation.landscape;
    final safeHeight = mediaQuery.size.height - mediaQuery.padding.vertical;
    final layout = _EntryLayout(isLandscape: isLandscape);

    return Stack(
      alignment: Alignment.center,
      children: [
        // Positioned(bottom: 40, right: 14, child: _ThemeToggle()),
        SingleChildScrollView(
          controller: _scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
            left: layout.horizontalPadding,
            right: layout.horizontalPadding,
            bottom: mediaQuery.viewInsets.bottom + 8,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: safeHeight),
            child: Center(
              child: Column(
                children: [
                  SizedBox(height: layout.topGap(keyboardOpen: keyboardOpen)),
                  GestureDetector(
                    onLongPress: widget.onLogoLongPress,
                    child: RumourLogo(size: layout.logoSize),
                  ),
                  SizedBox(height: layout.titleGap(keyboardOpen: keyboardOpen)),
                  const _JoinCopy(),
                  const SizedBox(height: 25),
                  RoomCodeInput(
                    key: _inputKey,
                    controller: widget.controller,
                    focusNode: widget.focusNode,
                    busy: widget.busy,
                    onDone: widget.onJoin,
                    onChanged: widget.onCodeChanged,
                    onLongPress: widget.onLogoLongPress,
                  ),
                  _JoinButton(
                    controller: widget.controller,
                    busy: widget.busy,
                    onPressed: widget.onJoin,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// class _ThemeToggle extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final controller = ThemeScope.of(context);
//     return ListenableBuilder(
//       listenable: controller,
//       builder: (context, _) {
//         return Tooltip(
//           message: controller.label,
//           child: IconButton(
//             onPressed: controller.cycle,
//             icon: Icon(controller.icon, color: context.appText, size: 20),
//             style: IconButton.styleFrom(
//               backgroundColor: context.appPanel,
//               shape: const CircleBorder(),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

class _ThemeToggle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.of(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (_, __) {
        return Wrap(
          spacing: 8,
          children: [
            _chip(controller, ThemeMode.light, 'Light', Icons.light_mode),
            _chip(
              controller,
              ThemeMode.system,
              'System',
              Icons.brightness_auto,
            ),
            _chip(controller, ThemeMode.dark, 'Dark', Icons.dark_mode),
          ],
        );
      },
    );
  }

  Widget _chip(
    ThemeController controller,
    ThemeMode mode,
    String label,
    IconData icon,
  ) {
    return ChoiceChip(
  label: Text(label),
  selected: controller.mode == mode,
  onSelected: (selected) {
    print('Chip tapped: $mode');
    controller.setThemeMode(mode);
  },
);
  }
}

class _EntryLayout {
  const _EntryLayout({required this.isLandscape});

  final bool isLandscape;

  double get horizontalPadding => isLandscape ? 28 : 49;

  double get logoSize => isLandscape ? 48 : 64;

  double topGap({required bool keyboardOpen}) {
    if (isLandscape) return 18;
    return keyboardOpen ? 34 : 72;
  }

  double titleGap({required bool keyboardOpen}) {
    if (isLandscape) return 28;
    return keyboardOpen ? 18 : 189;
  }
}

class _JoinCopy extends StatelessWidget {
  const _JoinCopy();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'Join A Room',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            color: context.appText,
            fontSize: 28,
            height: 1.05,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Enter the code to join the anon chat\nroom',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: context.appMuted,
            fontSize: 12,
            height: 1.35,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _JoinButton extends StatelessWidget {
  const _JoinButton({
    required this.controller,
    required this.busy,
    required this.onPressed,
  });

  final TextEditingController controller;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final code = value.text.trim();
        if (code.length < 6) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 327),
              child: ElevatedButton(
                onPressed: busy ? null : onPressed,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(busy ? 'Joining...' : 'Join room'),
              ),
            ),
          ),
        );
      },
    );
  }
}
