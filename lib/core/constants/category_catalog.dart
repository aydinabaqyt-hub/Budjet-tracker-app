import 'package:flutter/material.dart';

import '../../data/models/category_model.dart';
import '../../data/models/transaction_model.dart';

class CategoryCatalog {
  CategoryCatalog._();

  static const List<CategoryModel> _items = [
    CategoryModel(
      id: 'food',
      label: 'Тамақ',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFEF5350),
      usage: CategoryUsage.expense,
    ),
    CategoryModel(
      id: 'transport',
      label: 'Көлік',
      icon: Icons.directions_bus_rounded,
      color: Color(0xFF42A5F5),
      usage: CategoryUsage.expense,
    ),
    CategoryModel(
      id: 'shopping',
      label: 'Сауда',
      icon: Icons.shopping_bag_rounded,
      color: Color(0xFFAB47BC),
      usage: CategoryUsage.expense,
    ),
    CategoryModel(
      id: 'bills',
      label: 'Төлемдер',
      icon: Icons.receipt_long_rounded,
      color: Color(0xFFFF7043),
      usage: CategoryUsage.expense,
    ),
    CategoryModel(
      id: 'entertainment',
      label: 'Ойын-сауық',
      icon: Icons.movie_rounded,
      color: Color(0xFF5C6BC0),
      usage: CategoryUsage.expense,
    ),
    CategoryModel(
      id: 'health',
      label: 'Денсаулық',
      icon: Icons.health_and_safety_rounded,
      color: Color(0xFF26A69A),
      usage: CategoryUsage.expense,
    ),
    CategoryModel(
      id: 'education',
      label: 'Білім',
      icon: Icons.school_rounded,
      color: Color(0xFF7E57C2),
      usage: CategoryUsage.expense,
    ),
    CategoryModel(
      id: 'travel',
      label: 'Саяхат',
      icon: Icons.flight_takeoff_rounded,
      color: Color(0xFF29B6F6),
      usage: CategoryUsage.expense,
    ),
    CategoryModel(
      id: 'expense_other',
      label: 'Басқа',
      icon: Icons.more_horiz_rounded,
      color: Color(0xFF8D6E63),
      usage: CategoryUsage.expense,
    ),
    CategoryModel(
      id: 'salary',
      label: 'Жалақы',
      icon: Icons.payments_rounded,
      color: Color(0xFF66BB6A),
      usage: CategoryUsage.income,
    ),
    CategoryModel(
      id: 'gift',
      label: 'Сыйлық',
      icon: Icons.card_giftcard_rounded,
      color: Color(0xFF26C6DA),
      usage: CategoryUsage.income,
    ),
    CategoryModel(
      id: 'freelance',
      label: 'Фриланс',
      icon: Icons.computer_rounded,
      color: Color(0xFF9CCC65),
      usage: CategoryUsage.income,
    ),
    CategoryModel(
      id: 'business',
      label: 'Бизнес',
      icon: Icons.business_center_rounded,
      color: Color(0xFF26A69A),
      usage: CategoryUsage.income,
    ),
    CategoryModel(
      id: 'bonus',
      label: 'Бонус',
      icon: Icons.stars_rounded,
      color: Color(0xFF66BB6A),
      usage: CategoryUsage.income,
    ),
    CategoryModel(
      id: 'income_other',
      label: 'Басқа',
      icon: Icons.more_horiz_rounded,
      color: Color(0xFF78909C),
      usage: CategoryUsage.income,
    ),
  ];

  static List<CategoryModel> forType(TransactionType type) {
    return _items.where((item) => item.supports(type)).toList(growable: false);
  }

  static List<CategoryModel> get all => List.unmodifiable(_items);

  static CategoryModel byId(String id) {
    return _items.firstWhere(
      (item) => item.id == id,
      orElse: () => const CategoryModel(
        id: 'unknown',
        label: 'Белгісіз',
        icon: Icons.category_rounded,
        color: Color(0xFF90A4AE),
        usage: CategoryUsage.both,
      ),
    );
  }
}
