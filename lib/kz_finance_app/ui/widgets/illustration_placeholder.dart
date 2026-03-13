import 'package:flutter/material.dart';

class IllustrationPlaceholder extends StatelessWidget {
  const IllustrationPlaceholder({
    super.key,
    required this.icon,
    this.color = const Color(0xFFFFFFFF),
    this.background = const Color(0x44FFFFFF),
    this.height = 250,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(36),
      ),
      child: Center(
        child: Icon(icon, size: 124, color: color),
      ),
    );
  }
}
