import 'package:flutter/material.dart';

import 'finance_icon.dart';
import 'icon_picker_sheet.dart';

class CreateWalletPayload {
  const CreateWalletPayload({
    required this.name,
    required this.iconKey,
    required this.colorValue,
  });

  final String name;
  final String iconKey;
  final int colorValue;
}

class CreateCategoryPayload {
  const CreateCategoryPayload({
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.subCategories,
  });

  final String name;
  final String iconKey;
  final int colorValue;
  final List<String> subCategories;
}

Future<CreateWalletPayload?> showCreateWalletSheet(
  BuildContext context,
) {
  return showModalBottomSheet<CreateWalletPayload>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _CreateWalletSheet(),
  );
}

Future<CreateCategoryPayload?> showCreateCategorySheet(
  BuildContext context,
) {
  return showModalBottomSheet<CreateCategoryPayload>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _CreateCategorySheet(),
  );
}

class _CreateWalletSheet extends StatefulWidget {
  const _CreateWalletSheet();

  @override
  State<_CreateWalletSheet> createState() => _CreateWalletSheetState();
}

class _CreateWalletSheetState extends State<_CreateWalletSheet> {
  final _nameController = TextEditingController();
  String _iconKey = 'wallet';
  int _colorValue = 0xFF79B5E8;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickIcon() async {
    final picked = await showIconPickerSheet(
      context,
      selectedIconKey: _iconKey,
      selectedColorValue: _colorValue,
      title: 'Белгішені таңдау',
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _iconKey = picked.iconKey;
      _colorValue = picked.colorValue;
    });
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    Navigator.of(context).pop(
      CreateWalletPayload(
        name: name,
        iconKey: _iconKey,
        colorValue: _colorValue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(_colorValue);
    return _CreateBaseSheet(
      title: 'Жаңа әмиян',
      nameController: _nameController,
      iconKey: _iconKey,
      color: color,
      onPickIcon: _pickIcon,
      onSave: _submit,
      showSubCategories: false,
      subCategories: const [],
      onAddSubCategory: null,
      onRemoveSubCategory: null,
    );
  }
}

class _CreateCategorySheet extends StatefulWidget {
  const _CreateCategorySheet();

  @override
  State<_CreateCategorySheet> createState() => _CreateCategorySheetState();
}

class _CreateCategorySheetState extends State<_CreateCategorySheet> {
  final _nameController = TextEditingController();
  String _iconKey = 'bank';
  int _colorValue = 0xFFF46A35;
  final List<String> _subCategories = <String>[];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickIcon() async {
    final picked = await showIconPickerSheet(
      context,
      selectedIconKey: _iconKey,
      selectedColorValue: _colorValue,
      title: 'Белгішені таңдау',
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _iconKey = picked.iconKey;
      _colorValue = picked.colorValue;
    });
  }

  Future<void> _addSubCategory() async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Жаңа ішкі санат'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Атауы'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Болдырмау'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: const Text('Қосу'),
            ),
          ],
        );
      },
    );

    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty || !mounted) {
      return;
    }
    setState(() => _subCategories.add(normalized));
  }

  void _removeSubCategory(String value) {
    setState(() => _subCategories.remove(value));
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    Navigator.of(context).pop(
      CreateCategoryPayload(
        name: name,
        iconKey: _iconKey,
        colorValue: _colorValue,
        subCategories: List<String>.unmodifiable(_subCategories),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(_colorValue);
    return _CreateBaseSheet(
      title: 'Жаңа санат',
      nameController: _nameController,
      iconKey: _iconKey,
      color: color,
      onPickIcon: _pickIcon,
      onSave: _submit,
      showSubCategories: true,
      subCategories: _subCategories,
      onAddSubCategory: _addSubCategory,
      onRemoveSubCategory: _removeSubCategory,
    );
  }
}

class _CreateBaseSheet extends StatelessWidget {
  const _CreateBaseSheet({
    required this.title,
    required this.nameController,
    required this.iconKey,
    required this.color,
    required this.onPickIcon,
    required this.onSave,
    required this.showSubCategories,
    required this.subCategories,
    required this.onAddSubCategory,
    required this.onRemoveSubCategory,
  });

  final String title;
  final TextEditingController nameController;
  final String iconKey;
  final Color color;
  final VoidCallback onPickIcon;
  final VoidCallback onSave;
  final bool showSubCategories;
  final List<String> subCategories;
  final VoidCallback? onAddSubCategory;
  final ValueChanged<String>? onRemoveSubCategory;

  @override
  Widget build(BuildContext context) {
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
                        title,
                        style: const TextStyle(
                          fontSize: 40 * 0.72,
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
                  const SizedBox(height: 10),
                  const Center(
                    child: Text(
                      'Белгіше',
                      style: TextStyle(
                        color: Color(0xFFB1B4BD),
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: InkWell(
                      onTap: onPickIcon,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.35),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        child: Icon(
                          financeIconByKey(iconKey),
                          color: Colors.white,
                          size: 64,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Атауы',
                    style: TextStyle(
                      color: Color(0xFFB1B4BD),
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: TextField(
                      controller: nameController,
                      style: const TextStyle(color: Colors.white, fontSize: 24),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  if (showSubCategories) ...[
                    const SizedBox(height: 18),
                    const Text(
                      'Ішкі санаттар',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: onAddSubCategory,
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                        child: Text(
                          'Қосу',
                          style: TextStyle(
                            color: Color(0xFF3E86FF),
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (subCategories.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final sub in subCategories)
                            InputChip(
                              label: Text(sub),
                              onDeleted: () => onRemoveSubCategory?.call(sub),
                            ),
                        ],
                      ),
                    ],
                  ],
                  const SizedBox(height: 30),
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
                onPressed: onSave,
                child: const Text('Сақтау'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
