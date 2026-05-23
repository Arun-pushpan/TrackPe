import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/local_storage.dart';
import '../../models/transaction.dart';
import '../../repositories/transaction_repository.dart';
import 'transaction_event.dart';
import 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionRepository _transactionRepository;
  final LocalStorage _localStorage = LocalStorage();

  TransactionBloc({required TransactionRepository transactionRepository})
    : _transactionRepository = transactionRepository,
      super(TransactionLoading()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<AddTransaction>(_onAddTransaction);
    on<DeleteTransaction>(_onDeleteTransaction);
  }

  Future<void> _onLoadTransactions(
    LoadTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    emit(TransactionLoading());
    await _fetchAndEmitData(emit);
  }

  Future<void> _onAddTransaction(
    AddTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      await _transactionRepository.createTransaction(
        amount: event.amount,
        note: event.note,
        type: event.type,
        categoryId: event.categoryId,
      );
      // Refresh transactions and balances
      await _fetchAndEmitData(emit);
    } catch (e) {
      emit(TransactionFailure(e.toString()));
    }
  }

  Future<void> _onDeleteTransaction(
    DeleteTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      await _transactionRepository.deleteTransaction(event.id);
      // Refresh transactions and balances
      await _fetchAndEmitData(emit);
    } catch (e) {
      emit(TransactionFailure(e.toString()));
    }
  }

  // Helper method to consolidate all relational DB queries into a single unified loaded state
  Future<void> _fetchAndEmitData(Emitter<TransactionState> emit) async {
    try {
      // Execute database queries in parallel for peak performance
      final results = await Future.wait([
        _transactionRepository.getTransactions(),
        _transactionRepository.getRecentTransactions(),
        _transactionRepository.getTotalIncome(),
        _transactionRepository.getTotalExpense(),
        _transactionRepository.getCurrentMonthDebitTotal(),
      ]);

      await _localStorage.init();
      final double limit = _localStorage.budgetLimit;

      emit(
        TransactionLoaded(
          transactions: (results[0] as List).cast<Transaction>(),
          recentTransactions: (results[1] as List).cast<Transaction>(),
          totalIncome: results[2] as double,
          totalExpense: results[3] as double,
          monthlyExpense: results[4] as double,
          budgetLimit: limit,
        ),
      );
    } catch (e) {
      emit(TransactionFailure(e.toString()));
    }
  }
}
