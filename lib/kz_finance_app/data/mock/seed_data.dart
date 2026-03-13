import '../models/category_model.dart';
import '../models/goal_model.dart';
import '../models/transaction_model.dart';
import '../models/wallet_model.dart';

class SeedData {
  SeedData._();

  static List<FinanceWallet> defaultWallets() {
    return const [
      FinanceWallet(
        id: 'wallet_cash',
        name: 'Қолма-қол',
        balance: 120000,
        iconKey: 'wallet',
        colorValue: 0xFF79B5E8,
      ),
      FinanceWallet(
        id: 'wallet_card',
        name: 'Карта',
        balance: 80000,
        iconKey: 'card',
        colorValue: 0xFFF15A4A,
      ),
    ];
  }

  static List<FinanceCategory> defaultCategories() {
    return const [
      FinanceCategory(
        id: 'housing',
        name: 'Тұрғын үй',
        iconKey: 'bank',
        colorValue: 0xFFF46A35,
        selected: true,
      ),
      FinanceCategory(
        id: 'home',
        name: 'Үйге арналған',
        iconKey: 'home',
        colorValue: 0xFF42444E,
      ),
      FinanceCategory(
        id: 'pocket',
        name: 'Қалта шығындары',
        iconKey: 'soda',
        colorValue: 0xFF42444E,
      ),
      FinanceCategory(
        id: 'food',
        name: 'Азық-түлік',
        iconKey: 'cart',
        colorValue: 0xFF74B8E9,
      ),
      FinanceCategory(
        id: 'transport',
        name: 'Көлік',
        iconKey: 'taxi',
        colorValue: 0xFFF2C84A,
        selected: true,
      ),
      FinanceCategory(
        id: 'meal',
        name: 'Тамақ',
        iconKey: 'burger',
        colorValue: 0xFFB9E74C,
      ),
      FinanceCategory(
        id: 'fun',
        name: 'Ойын-сауық',
        iconKey: 'palm',
        colorValue: 0xFFE43A7B,
      ),
      FinanceCategory(
        id: 'connection',
        name: 'Байланыс',
        iconKey: 'phone',
        colorValue: 0xFF2D53B7,
      ),
      FinanceCategory(
        id: 'health',
        name: 'Денсаулық',
        iconKey: 'med',
        colorValue: 0xFF42444E,
      ),
      FinanceCategory(
        id: 'auto',
        name: 'Авто',
        iconKey: 'car',
        colorValue: 0xFF42444E,
      ),
      FinanceCategory(
        id: 'sport',
        name: 'Спорт',
        iconKey: 'shoe',
        colorValue: 0xFF42444E,
      ),
      FinanceCategory(
        id: 'kids',
        name: 'Балалар',
        iconKey: 'baby',
        colorValue: 0xFF42444E,
      ),
      FinanceCategory(
        id: 'travel',
        name: 'Саяхат',
        iconKey: 'plane',
        colorValue: 0xFF42444E,
      ),
      FinanceCategory(
        id: 'clothes',
        name: 'Киім',
        iconKey: 'shirt',
        colorValue: 0xFF42444E,
      ),
      FinanceCategory(
        id: 'beauty',
        name: 'Сұлулық',
        iconKey: 'apple',
        colorValue: 0xFF42444E,
      ),
      FinanceCategory(
        id: 'gifts',
        name: 'Сыйлықтар',
        iconKey: 'cake',
        colorValue: 0xFF42444E,
      ),
    ];
  }

  static List<FinanceGoal> defaultGoals() {
    return const [
      FinanceGoal(id: 'goal_big_buy', title: 'Үлкен сатып алуға ақша жинау'),
      FinanceGoal(id: 'goal_loans', title: 'Кредиттерді тез жабу'),
      FinanceGoal(id: 'goal_invest', title: 'Инвестиция жасауды бастау'),
      FinanceGoal(id: 'goal_daily', title: 'Күнделікті шығындарды бақылау'),
      FinanceGoal(id: 'goal_safety', title: 'Қаржылық қауіпсіздік қорын құру'),
    ];
  }

  static List<FinanceTransaction> defaultTransactions() {
    final now = DateTime.now();

    return [
      FinanceTransaction(
        id: 'txn_salary_cash',
        title: 'Жалақы',
        amount: 120000,
        type: FinanceTransactionType.income,
        walletId: 'wallet_cash',
        categoryId: 'salary',
        date: DateTime(now.year, now.month, now.day),
      ),
      FinanceTransaction(
        id: 'txn_salary_card',
        title: 'Жалақы',
        amount: 80000,
        type: FinanceTransactionType.income,
        walletId: 'wallet_card',
        categoryId: 'salary',
        date: DateTime(now.year, now.month, now.day),
      ),
    ];
  }
}
