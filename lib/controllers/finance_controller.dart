import 'package:get/get.dart';

import '../models/transaction_model.dart';

// Owns the RxList and all the transaction actions
class FinanceController extends GetxController {
  var transactions = <TransactionModel>[].obs; // RxList (starts empty)
  var filter = 'All'.obs; // All / Income / Expense

  final List<String> expenseCategories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Health',
    'Entertainment',
    'Other',
  ];

  final List<String> incomeCategories = [
    'Salary',
    'Business',
    'Gift',
    'Other',
  ];

  // ---------- totals ----------
  double get totalIncome {
    return transactions
        .where((t) => t.type == 'Income')
        .fold<double>(0, (sum, t) => sum + t.amount);
  }

  double get totalExpense {
    return transactions
        .where((t) => t.type == 'Expense')
        .fold<double>(0, (sum, t) => sum + t.amount);
  }

  double get balance => totalIncome - totalExpense;

  // ---------- list shown on the Transactions tab ----------
  List<TransactionModel> get filteredTransactions {
    List<TransactionModel> list;

    if (filter.value == 'Income') {
      list = transactions.where((t) => t.type == 'Income').toList();
    } else if (filter.value == 'Expense') {
      list = transactions.where((t) => t.type == 'Expense').toList();
    } else {
      list = transactions.toList();
    }

    // newest first
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  // transactions grouped by category: {'Food': [..], 'Bills': [..]}
  Map<String, List<TransactionModel>> get groupedTransactions {
    Map<String, List<TransactionModel>> groups = {};

    for (var t in filteredTransactions) {
      if (!groups.containsKey(t.category)) {
        groups[t.category] = [];
      }
      groups[t.category]!.add(t);
    }
    return groups;
  }

  // ---------- data for the charts ----------

  // total expense of each category: {'Food': 1200.0, 'Bills': 3000.0}
  Map<String, double> get expenseByCategory {
    Map<String, double> data = {};

    for (var t in transactions) {
      if (t.type == 'Expense') {
        data[t.category] = (data[t.category] ?? 0) + t.amount;
      }
    }
    return data;
  }

  // expense of each of the last 7 days (oldest first, today last)
  List<double> get last7DaysExpense {
    List<double> result = [];
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);

    for (int i = 6; i >= 0; i--) {
      DateTime day = today.subtract(Duration(days: i));
      double total = 0;

      for (var t in transactions) {
        if (t.type == 'Expense' &&
            t.date.year == day.year &&
            t.date.month == day.month &&
            t.date.day == day.day) {
          total += t.amount;
        }
      }
      result.add(total);
    }
    return result;
  }

  // ---------- actions ----------
  void addTransaction(TransactionModel transaction) {
    transactions.add(transaction);
    update(['summary']);
  }

  void updateTransaction(TransactionModel transaction) {
    int index = transactions.indexWhere((t) => t.id == transaction.id);

    if (index != -1) {
      transactions[index] = transaction;
      update(['summary']);
    }
  }

  void deleteTransaction(TransactionModel transaction) {
    transactions.removeWhere((t) => t.id == transaction.id);
    update(['summary']);
  }

  void setFilter(String value) {
    filter.value = value;
  }
}