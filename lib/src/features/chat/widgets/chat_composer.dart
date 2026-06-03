import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/app_theme.dart';

class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.onSend,
  });

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
      color: context.appBackground,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              style: TextStyle(
                fontFamily: 'Roboto',
                color: context.appText,
                fontSize: 13.23,
              ),
              decoration: InputDecoration(
                hintText: 'Type a message',
                hintStyle: GoogleFonts.inter(color: context.appMuted),
                fillColor: context.appPanel,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 12,
                ),
                border: _border,
                enabledBorder: _border,
                focusedBorder: _border,
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 49,
            height: 49,
            child: ElevatedButton(
              onPressed: onSend,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.square(49),
                padding: EdgeInsets.zero,
                shape: const CircleBorder(),
              ),
              child: Image.asset(
                'assets/images/send.png',
                width: 20.44,
                height: 26.44,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder get _border {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.28),
      borderSide: BorderSide.none,
    );
  }
}
