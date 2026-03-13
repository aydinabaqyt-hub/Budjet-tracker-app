import 'package:flutter/material.dart';

class FinanceIconOption {
  const FinanceIconOption({required this.key, required this.icon});

  final String key;
  final IconData icon;
}

const Map<String, IconData> _iconByKey = {
  'wallet': Icons.account_balance_wallet_rounded,
  'card': Icons.credit_card_rounded,
  'mastercard': Icons.credit_card_rounded,
  'visa': Icons.payment_rounded,
  'maestro': Icons.payment_outlined,
  'bag_money': Icons.savings_rounded,
  'bank': Icons.account_balance_rounded,
  'cash': Icons.payments_rounded,
  'coins': Icons.toll_rounded,
  'bitcoin': Icons.currency_bitcoin_rounded,
  'id_card': Icons.badge_rounded,
  'home': Icons.home_rounded,
  'soda': Icons.local_drink_rounded,
  'cart': Icons.shopping_cart_rounded,
  'taxi': Icons.local_taxi_rounded,
  'burger': Icons.lunch_dining_rounded,
  'palm': Icons.beach_access_rounded,
  'phone': Icons.smartphone_rounded,
  'med': Icons.medical_services_rounded,
  'car': Icons.directions_car_rounded,
  'shoe': Icons.sports_gymnastics_rounded,
  'baby': Icons.child_friendly_rounded,
  'plane': Icons.flight_rounded,
  'shirt': Icons.checkroom_rounded,
  'apple': Icons.spa_rounded,
  'cake': Icons.cake_rounded,
  'bowling': Icons.sports_baseball_rounded,
  'bike': Icons.pedal_bike_rounded,
  'dumbbell': Icons.fitness_center_rounded,
  'soccer': Icons.sports_soccer_rounded,
  'hockey': Icons.sports_hockey_rounded,
  'biceps': Icons.sports_handball_rounded,
  'tennis': Icons.sports_tennis_rounded,
  'volley': Icons.sports_volleyball_rounded,
  'ice_skate': Icons.ice_skating_rounded,
  'camel': Icons.pets_rounded,
  'tooth': Icons.health_and_safety_rounded,
  'fish': Icons.set_meal_rounded,
  'dog': Icons.pets_rounded,
  'briefcase': Icons.work_rounded,
  'skull': Icons.warning_rounded,
  'drill': Icons.construction_rounded,
  'trowel': Icons.handyman_rounded,
  'watch': Icons.watch_rounded,
  'monitor': Icons.monitor_rounded,
  'laptop': Icons.laptop_rounded,
  'console': Icons.sports_esports_rounded,
  'gamepad': Icons.games_rounded,
  'banana': Icons.eco_rounded,
  'pizza': Icons.local_pizza_rounded,
  'chicken': Icons.set_meal_rounded,
  'fries': Icons.fastfood_rounded,
  'cocktail': Icons.local_bar_rounded,
  'coffee': Icons.coffee_rounded,
  'sushi': Icons.ramen_dining_rounded,
  'suitcase': Icons.luggage_rounded,
  'hat': Icons.workspace_premium_rounded,
  'salary': Icons.savings_rounded,
  'transfer': Icons.swap_horiz_rounded,
};

const List<FinanceIconOption> financeIconCatalog = [
  FinanceIconOption(key: 'mastercard', icon: Icons.credit_card_rounded),
  FinanceIconOption(key: 'visa', icon: Icons.payment_rounded),
  FinanceIconOption(key: 'maestro', icon: Icons.payment_outlined),
  FinanceIconOption(key: 'bag_money', icon: Icons.savings_rounded),
  FinanceIconOption(key: 'wallet', icon: Icons.account_balance_wallet_rounded),
  FinanceIconOption(key: 'bank', icon: Icons.account_balance_rounded),
  FinanceIconOption(key: 'cash', icon: Icons.payments_rounded),
  FinanceIconOption(key: 'coins', icon: Icons.toll_rounded),
  FinanceIconOption(key: 'bitcoin', icon: Icons.currency_bitcoin_rounded),
  FinanceIconOption(key: 'id_card', icon: Icons.badge_rounded),
  FinanceIconOption(key: 'bowling', icon: Icons.sports_baseball_rounded),
  FinanceIconOption(key: 'volley', icon: Icons.sports_volleyball_rounded),
  FinanceIconOption(key: 'bike', icon: Icons.pedal_bike_rounded),
  FinanceIconOption(key: 'dumbbell', icon: Icons.fitness_center_rounded),
  FinanceIconOption(key: 'soccer', icon: Icons.sports_soccer_rounded),
  FinanceIconOption(key: 'hockey', icon: Icons.sports_hockey_rounded),
  FinanceIconOption(key: 'biceps', icon: Icons.sports_handball_rounded),
  FinanceIconOption(key: 'tennis', icon: Icons.sports_tennis_rounded),
  FinanceIconOption(key: 'ice_skate', icon: Icons.ice_skating_rounded),
  FinanceIconOption(key: 'shoe', icon: Icons.sports_gymnastics_rounded),
  FinanceIconOption(key: 'camel', icon: Icons.pets_rounded),
  FinanceIconOption(key: 'tooth', icon: Icons.health_and_safety_rounded),
  FinanceIconOption(key: 'fish', icon: Icons.set_meal_rounded),
  FinanceIconOption(key: 'dog', icon: Icons.pets_rounded),
  FinanceIconOption(key: 'briefcase', icon: Icons.work_rounded),
  FinanceIconOption(key: 'cart', icon: Icons.shopping_cart_rounded),
  FinanceIconOption(key: 'skull', icon: Icons.warning_rounded),
  FinanceIconOption(key: 'drill', icon: Icons.construction_rounded),
  FinanceIconOption(key: 'trowel', icon: Icons.handyman_rounded),
  FinanceIconOption(key: 'watch', icon: Icons.watch_rounded),
  FinanceIconOption(key: 'phone', icon: Icons.smartphone_rounded),
  FinanceIconOption(key: 'monitor', icon: Icons.monitor_rounded),
  FinanceIconOption(key: 'laptop', icon: Icons.laptop_rounded),
  FinanceIconOption(key: 'console', icon: Icons.sports_esports_rounded),
  FinanceIconOption(key: 'gamepad', icon: Icons.games_rounded),
  FinanceIconOption(key: 'apple', icon: Icons.spa_rounded),
  FinanceIconOption(key: 'banana', icon: Icons.eco_rounded),
  FinanceIconOption(key: 'burger', icon: Icons.lunch_dining_rounded),
  FinanceIconOption(key: 'pizza', icon: Icons.local_pizza_rounded),
  FinanceIconOption(key: 'chicken', icon: Icons.set_meal_rounded),
  FinanceIconOption(key: 'cake', icon: Icons.cake_rounded),
  FinanceIconOption(key: 'fries', icon: Icons.fastfood_rounded),
  FinanceIconOption(key: 'cocktail', icon: Icons.local_bar_rounded),
  FinanceIconOption(key: 'coffee', icon: Icons.coffee_rounded),
  FinanceIconOption(key: 'sushi', icon: Icons.ramen_dining_rounded),
  FinanceIconOption(key: 'home', icon: Icons.home_rounded),
  FinanceIconOption(key: 'taxi', icon: Icons.local_taxi_rounded),
  FinanceIconOption(key: 'car', icon: Icons.directions_car_rounded),
  FinanceIconOption(key: 'plane', icon: Icons.flight_rounded),
  FinanceIconOption(key: 'shirt', icon: Icons.checkroom_rounded),
  FinanceIconOption(key: 'med', icon: Icons.medical_services_rounded),
  FinanceIconOption(key: 'baby', icon: Icons.child_friendly_rounded),
  FinanceIconOption(key: 'suitcase', icon: Icons.luggage_rounded),
  FinanceIconOption(key: 'hat', icon: Icons.workspace_premium_rounded),
];

IconData financeIconByKey(String key) =>
    _iconByKey[key] ?? Icons.category_rounded;

IconData walletIcon(String key) {
  if (key == 'card' || key == 'visa' || key == 'mastercard') {
    return financeIconByKey(key);
  }
  if (key == 'wallet') {
    return Icons.account_balance_wallet_rounded;
  }
  return financeIconByKey(key);
}

IconData categoryIcon(String key) {
  return financeIconByKey(key);
}
