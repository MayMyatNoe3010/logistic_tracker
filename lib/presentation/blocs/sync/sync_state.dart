part of 'sync_bloc.dart';

sealed class SyncState extends Equatable {
  const SyncState({this.pendingCount = 0});
  final int pendingCount;

  @override
  List<Object?> get props => [pendingCount];
}

final class SyncInitial extends SyncState {
  const SyncInitial({super.pendingCount});
}

final class SyncOffline extends SyncState {
  const SyncOffline({super.pendingCount});
}

final class SyncSyncing extends SyncState {
  const SyncSyncing({super.pendingCount});
}

final class SyncSynced extends SyncState {
  const SyncSynced({super.pendingCount});
}

final class SyncError extends SyncState {
  const SyncError(this.message, {super.pendingCount});
  final String message;

  @override
  List<Object?> get props => [message, pendingCount];
}
