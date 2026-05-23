import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/category_repository.dart';
import '../../repositories/transaction_repository.dart';
import 'sync_event.dart';
import 'sync_state.dart';

class SyncBloc extends Bloc<SyncEvent, SyncState> {
  final CategoryRepository _categoryRepository;
  final TransactionRepository _transactionRepository;

  SyncBloc({
    required CategoryRepository categoryRepository,
    required TransactionRepository transactionRepository,
  }) : _categoryRepository = categoryRepository,
       _transactionRepository = transactionRepository,
       super(SyncIdle()) {
    on<TriggerSync>(_onTriggerSync);
  }

  Future<void> _onTriggerSync(
    TriggerSync event,
    Emitter<SyncState> emit,
  ) async {
    emit(SyncInProgress());
    try {
      // 1. Sync categories first for database relational integrity (foreign keys)
      await _categoryRepository.syncWithCloud();

      // 2. Sync transactions
      await _transactionRepository.syncWithCloud();

      // Emit success state with timestamp
      emit(SyncSuccess(lastSynced: DateTime.now()));
    } catch (e) {
      emit(SyncFailure(e.toString()));
    }
  }
}
