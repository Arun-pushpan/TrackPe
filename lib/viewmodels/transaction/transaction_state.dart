import 'package:equatable/equatable.dart';
import '../../models/transaction.dart';

abstract class TransactionState extends Equatable {
  const TransactionState();

  @override
  List<Object?> get props => [];
}

class TransactionLoading extends TransactionState {}

class TransactionLoaded extends TransactionState {
  final List<Transaction> transactions;
  final List<Transaction> recentTransactions;
  final double totalIncome;
  final double totalExpense;
  final double monthlyExpense; // Current calendar month debit total
  final double budgetLimit; // The set budget limit (default ₹1000)

  const TransactionLoaded({
    required this.transactions,
    required this.recentTransactions,
    required this.totalIncome,
    required this.totalExpense,
    required this.monthlyExpense,
    required this.budgetLimit,
  });

  // Calculate percentage of budget used
  double get budgetUsedPercentage {
    if (budgetLimit <= 0) return 0.0;
    final percent = monthlyExpense / budgetLimit;
    return percent > 1.0 ? 1.0 : percent;
  }

  // Check if monthly expense exceeded threshold
  bool get isLimitExceeded => monthlyExpense > budgetLimit;

  // Remaining budget
  double get remainingBudget => budgetLimit - monthlyExpense;

  // Remaining percentage string
  String get remainingPercentageString {
    final remaining = budgetLimit - monthlyExpense;
    if (remaining <= 0) return 'Limit Exceeded';
    final double pct = (remaining / budgetLimit) * 100;
    return '${pct.toStringAsFixed(0)}% Remaining';
  }

  @override
  List<Object?> get props => [
    transactions,
    recentTransactions,
    totalIncome,
    totalExpense,
    monthlyExpense,
    budgetLimit,
  ];
}

class TransactionFailure extends TransactionState {
  final String error;

  const TransactionFailure(this.error);

  @override
  List<Object?> get props => [error];
}
