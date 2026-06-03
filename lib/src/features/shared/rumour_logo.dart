import 'package:flutter/material.dart';

class RumourLogo extends StatelessWidget {
  const RumourLogo({super.key, this.size = 68});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
    );
  }
}
