import 'package:equatable/equatable.dart';

abstract class SyncState extends Equatable {
  const SyncState();

  @override
  List<Object?> get props => [];
}

class SyncIdle extends SyncState {}

class SyncInProgress extends SyncState {}

class SyncSuccess extends SyncState {
  final DateTime lastSynced;

  const SyncSuccess({required this.lastSynced});

  @override
  List<Object?> get props => [lastSynced];
}

class SyncFailure extends SyncState {
  final String error;

  const SyncFailure(this.error);

  @override
  List<Object?> get props => [error];
}
