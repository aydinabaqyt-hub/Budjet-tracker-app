import 'package:flutter/material.dart';

class RoundedOptionTile extends StatelessWidget {
  const RoundedOptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.dark = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final bg = dark
        ? (selected ? const Color(0xFF2C3443) : const Color(0xFF292B33))
        : (selected ? const Color(0xFFFFE9EE) : const Color(0xFFF4F4F4));

    final textColor = dark
        ? Colors.white
        : (selected ? const Color(0xFFCF2F59) : Colors.black);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: selected ? const Color(0xFFFF3B61) : Colors.transparent,
          width: 1.2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 24 * 0.8,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
