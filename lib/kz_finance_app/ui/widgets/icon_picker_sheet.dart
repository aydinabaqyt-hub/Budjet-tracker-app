import 'package:flutter/material.dart';

import 'finance_icon.dart';

class IconPickerResult {
  const IconPickerResult({
    required this.iconKey,
    required this.colorValue,
  });

  final String iconKey;
  final int colorValue;
}

Future<IconPickerResult?> showIconPickerSheet(
  BuildContext context, {
  required String selectedIconKey,
  required int selectedColorValue,
  String title = 'Белгішені таңдау',
}) {
  return showModalBottomSheet<IconPickerResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return _IconPickerSheet(
        initialIconKey: selectedIconKey,
        initialColorValue: selectedColorValue,
        title: title,
      );
    },
  );
}

class _IconPickerSheet extends StatefulWidget {
  const _IconPickerSheet({
    required this.initialIconKey,
    required this.initialColorValue,
    required this.title,
  });

  final String initialIconKey;
  final int initialColorValue;
  final String title;

  @override
  State<_IconPickerSheet> createState() => _IconPickerSheetState();
}

class _IconPickerSheetState extends State<_IconPickerSheet> {
  static const List<List<int>> _colorPages = [
    [
      0xFF2A2F98,
      0xFFF3BE5A,
      0xFFF35A46,
      0xFFF3C057,
      0xFFB4EA5A,
      0xFF74B8E9,
      0xFFE28BD0,
    ],
    [
      0xFFF46A35,
      0xFF2A2D36,
      0xFFF2C84A,
      0xFF1F4BAF,
      0xFF95D14A,
      0xFFD63873,
      0xFF5A63E8,
    ],
    [
      0xFF4D86F0,
      0xFF55C18A,
      0xFF6FAEDF,
      0xFFF15A4A,
      0xFFB47CF2,
      0xFF343A49,
      0xFF7A68EE,
    ],
  ];

  late final PageController _colorPageController;
  late String _iconKey;
  late int _colorValue;
  int _colorPage = 0;

  @override
  void initState() {
    super.initState();
    _iconKey = widget.initialIconKey;
    _colorValue = widget.initialColorValue;
    _colorPageController = PageController();
  }

  @override
  void dispose() {
    _colorPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedColor = Color(_colorValue);
    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: const BoxDecoration(
        color: Color(0xFF3A3C42),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Spacer(),
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 42 * 0.7,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF3E86FF),
                          size: 44,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        color: selectedColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: selectedColor.withValues(alpha: 0.35),
                            blurRadius: 14,
                          ),
                        ],
                      ),
                      child: Icon(
                        financeIconByKey(_iconKey),
                        color: Colors.white,
                        size: 62,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Түс',
                    style: TextStyle(
                      color: Color(0xFFB1B4BD),
                      fontSize: 38 * 0.62,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 58,
                    child: PageView.builder(
                      controller: _colorPageController,
                      itemCount: _colorPages.length,
                      onPageChanged: (value) {
                        setState(() => _colorPage = value);
                      },
                      itemBuilder: (context, index) {
                        final page = _colorPages[index];
                        return Row(
                          children: [
                            for (var i = 0; i < page.length; i++) ...[
                              _ColorChoice(
                                color: Color(page[i]),
                                selected: page[i] == _colorValue,
                                onTap: () {
                                  setState(() => _colorValue = page[i]);
                                },
                              ),
                              if (i != page.length - 1) const SizedBox(width: 10),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < _colorPages.length; i++) ...[
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: i == _colorPage
                                  ? const Color(0xFFD4D8E2)
                                  : const Color(0xFF1F2229),
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (i != _colorPages.length - 1)
                            const SizedBox(width: 10),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Белгіше',
                    style: TextStyle(
                      color: Color(0xFFB1B4BD),
                      fontSize: 38 * 0.62,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: financeIconCatalog.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1,
                    ),
                    itemBuilder: (context, index) {
                      final option = financeIconCatalog[index];
                      final selected = option.key == _iconKey;
                      return InkWell(
                        onTap: () => setState(() => _iconKey = option.key),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFFBFC2CB)
                                : const Color(0xFF171A20),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 1.8,
                            ),
                          ),
                          child: Icon(
                            option.icon,
                            color: selected
                                ? const Color(0xFF1A1D24)
                                : const Color(0xFF9095A3),
                            size: 28,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              10 + MediaQuery.of(context).padding.bottom,
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(
                    IconPickerResult(
                      iconKey: _iconKey,
                      colorValue: _colorValue,
                    ),
                  );
                },
                child: const Text('ДАЙЫН'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          color: const Color(0xFF171A20),
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? Colors.white : const Color(0xFF171A20),
            width: 1.6,
          ),
        ),
        child: Center(
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}
