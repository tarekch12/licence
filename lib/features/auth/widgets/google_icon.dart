import 'package:flutter/material.dart';

class GoogleIcon extends StatelessWidget {
  const GoogleIcon({super.key, this.size = 15});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      "assets/icons/google_logo.png",
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
