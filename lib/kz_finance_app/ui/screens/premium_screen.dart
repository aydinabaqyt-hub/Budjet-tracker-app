import 'package:flutter/material.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Color(0xFFB7BCC8),
                            size: 42,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Сатып алулар қалпына келтірілді.'),
                              ),
                            );
                          },
                          child: const Text(
                            'Сатып алуды қалпына келтіру',
                            style: TextStyle(
                              color: Color(0xFF3E86FF),
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Көбірек мүмкіндік',
                      style: TextStyle(
                        fontSize: 50 * 0.8,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      color: const Color(0xFFF4DC4F),
                      child: const Text(
                        'қосымша жеңілдікпен',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 52 * 0.7,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _PremiumFeature(
                      icon: Icons.all_inclusive_rounded,
                      color: const Color(0xFFFF5B4D),
                      text: 'Басты панельде шексіз әмиян, түсім және шығыс',
                    ),
                    _PremiumFeature(
                      icon: Icons.format_list_numbered_rounded,
                      color: const Color(0xFFF8C14E),
                      text: 'Ішкі санаттарды қолданыңыз',
                    ),
                    _PremiumFeature(
                      icon: Icons.lock_rounded,
                      color: const Color(0xFF9CDD57),
                      text: 'Деректерді құпиясөзбен қорғаңыз',
                    ),
                    _PremiumFeature(
                      icon: Icons.groups_rounded,
                      color: const Color(0xFF6BB0FF),
                      text: 'Қарыздарды шектеусіз жүргізіңіз',
                    ),
                    _PremiumFeature(
                      icon: Icons.group_work_rounded,
                      color: const Color(0xFFD97DCB),
                      text: 'Жеке және бизнес үшін бөлек профильдер',
                    ),
                    _PremiumFeature(
                      icon: Icons.cloud_sync_rounded,
                      color: const Color(0xFF7A72FF),
                      text: 'Барлық құрылғыда автоматты синхрондау',
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFF090B10),
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  14,
                  16,
                  14,
                  12 + MediaQuery.of(context).padding.bottom,
                ),
                child: Column(
                  children: const [
                    _PlanTile(
                      title: 'Мәңгілік',
                      oldPrice: '29 990 ₸',
                      price: '19 990 ₸',
                      badge: '34% жеңілдік',
                    ),
                    SizedBox(height: 10),
                    _PlanTile(
                      title: '12 ай',
                      price: '10 990 ₸',
                      badge: '7 күн тегін сынақ',
                    ),
                    SizedBox(height: 10),
                    _PlanTile(title: '1 ай', price: '1 850 ₸'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumFeature extends StatelessWidget {
  const _PremiumFeature({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 42),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFFE8EBF3),
                fontSize: 20,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.title,
    required this.price,
    this.oldPrice,
    this.badge,
  });

  final String title;
  final String price;
  final String? oldPrice;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF3E86FF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (oldPrice != null)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Text(
                    oldPrice!,
                    style: const TextStyle(
                      color: Color(0xFFD8E3FF),
                      fontSize: 22,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: Color(0xFFD8E3FF),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              Text(
                price,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        if (badge != null)
          Positioned(
            right: 10,
            top: -10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF4D646),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge!,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
