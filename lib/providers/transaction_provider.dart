import 'package:flutter/foundation.dart';

class Transaction {
  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final DateTime timestamp;
  final String category;
  final bool isExpense;
  final String? icon;

  Transaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.timestamp,
    required this.category,
    required this.isExpense,
    this.icon,
  });

  String get formattedAmount {
    final prefix = isExpense ? '-₹' : '+₹';
    return '$prefix${amount.toStringAsFixed(0)}';
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return '${difference.inSeconds} seconds ago';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else {
      return '${difference.inDays} days ago';
    }
  }
}

class TransactionProvider extends ChangeNotifier {
  List<Transaction> _transactions = [];

  List<Transaction> get transactions => _transactions;

  // Get recent transactions (last 4)
  List<Transaction> get recentTransactions => _transactions.take(4).toList();

  TransactionProvider() {
    _loadMockTransactions();
  }

  void _loadMockTransactions() {
    _transactions = [
      Transaction(
        id: '1',
        title: 'Grocery Shopping',
        subtitle: 'Reliance Fresh',
        amount: 2500,
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        category: 'Food',
        isExpense: true,
        icon: 'shopping_cart',
      ),
      Transaction(
        id: '2',
        title: 'Salary Credit',
        subtitle: 'HDFC Bank',
        amount: 75000,
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        category: 'Income',
        isExpense: false,
        icon: 'account_balance',
      ),
      Transaction(
        id: '3',
        title: 'Fuel',
        subtitle: 'Indian Oil',
        amount: 1200,
        timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 6)),
        category: 'Transport',
        isExpense: true,
        icon: 'local_gas_station',
      ),
      Transaction(
        id: '4',
        title: 'SIP Investment',
        subtitle: 'Axis Bluechip Fund',
        amount: 5000,
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        category: 'Investment',
        isExpense: true,
        icon: 'trending_up',
      ),
      Transaction(
        id: '5',
        title: 'Coffee',
        subtitle: 'Starbucks',
        amount: 350,
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
        category: 'Food',
        isExpense: true,
        icon: 'local_cafe',
      ),
      Transaction(
        id: '6',
        title: 'Freelance Payment',
        subtitle: 'Upwork',
        amount: 15000,
        timestamp: DateTime.now().subtract(const Duration(days: 3)),
        category: 'Income',
        isExpense: false,
        icon: 'work',
      ),
    ];
    notifyListeners();
  }

  void addTransaction(Transaction transaction) {
    _transactions.insert(0, transaction);
    notifyListeners();
  }

  void removeTransaction(String id) {
    _transactions.removeWhere((transaction) => transaction.id == id);
    notifyListeners();
  }

  void clearTransactions() {
    _transactions.clear();
    notifyListeners();
  }
}
