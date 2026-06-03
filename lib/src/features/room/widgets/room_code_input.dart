import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';

class _CodeInputMetrics {
  static const width = 327.0;
  static const height = 76.0;
  static const hiddenFieldWidth = 295.0;
  static const slotWidth = 21.0;
  static const slotHeight = 38.0;
  static const slotSpacing = 9.5;
  static const dashWidth = 20.0;
  static const dashHeight = 3.0;
  static const dashYOffset = 8.0;
}

class RoomCodeInput extends StatelessWidget {
  const RoomCodeInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.busy,
    required this.onDone,
    required this.onChanged,
    required this.onLongPress,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool busy;
  final VoidCallback onDone;
  final ValueChanged<String> onChanged;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => focusNode.requestFocus(),
      onLongPress: onLongPress,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _CodeSlots(controller: controller, focusNode: focusNode, busy: busy),
          _HiddenRoomCodeField(
            controller: controller,
            focusNode: focusNode,
            busy: busy,
            onDone: onDone,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _CodeSlots extends StatelessWidget {
  const _CodeSlots({
    required this.controller,
    required this.focusNode,
    required this.busy,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _CodeInputMetrics.width,
      height: _CodeInputMetrics.height,
      decoration: BoxDecoration(
        color: context.isRumourLight
            ? const Color(0xFFE5E7EC)
            : const Color(0xFF29292C),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final code = value.text.toUpperCase();
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(6, (index) {
              final char = index < code.length ? code[index] : null;
              final active =
                  index < code.length ||
                  (focusNode.hasFocus && !busy && index == code.length);
              return _CodeSlot(character: char, active: active);
            }),
          );
        },
      ),
    );
  }
}

class _CodeSlot extends StatelessWidget {
  const _CodeSlot({required this.character, required this.active});

  final String? character;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: _CodeInputMetrics.slotSpacing,
      ),
      child: SizedBox(
        width: _CodeInputMetrics.slotWidth,
        height: _CodeInputMetrics.slotHeight,
        child: Center(
          child: character == null
              ? Transform.translate(
                  offset: const Offset(0, _CodeInputMetrics.dashYOffset),
                  child: Container(
                    width: _CodeInputMetrics.dashWidth,
                    height: _CodeInputMetrics.dashHeight,
                    decoration: BoxDecoration(
                      color: active ? AppColors.lime : const Color(0xFFA7A7AD),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                )
              : Text(
                  character!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    color: context.appText,
                    fontSize: 24,
                    height: 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }
}

class _HiddenRoomCodeField extends StatelessWidget {
  const _HiddenRoomCodeField({
    required this.controller,
    required this.focusNode,
    required this.busy,
    required this.onDone,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool busy;
  final VoidCallback onDone;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.01,
      child: SizedBox(
        width: _CodeInputMetrics.hiddenFieldWidth,
        height: _CodeInputMetrics.height,
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: !busy,
          showCursor: false,
          enableInteractiveSelection: false,
          cursorColor: Colors.transparent,
          maxLength: 6,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.go,
          keyboardType: TextInputType.visiblePassword,
          onSubmitted: (_) => onDone(),
          onChanged: (value) {
            final normalized = value.toUpperCase().replaceAll(
              RegExp(r'[^A-Z0-9]'),
              '',
            );
            if (normalized != value) {
              controller.value = TextEditingValue(
                text: normalized,
                selection: TextSelection.collapsed(offset: normalized.length),
              );
            }
            onChanged(normalized);
          },
          decoration: const InputDecoration(counterText: ''),
        ),
      ),
    );
  }
}
