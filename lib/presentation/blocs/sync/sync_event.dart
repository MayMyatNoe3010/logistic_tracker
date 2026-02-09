part of 'sync_bloc.dart';

sealed class SyncEvent extends Equatable {
  const SyncEvent();

  @override
  List<Object?> get props => [];
}

final class SyncTriggerRequested extends SyncEvent {
  const SyncTriggerRequested({required this.isOnline});
  final bool isOnline;

  @override
  List<Object?> get props => [isOnline];
}

final class SyncOnlineStatusChanged extends SyncEvent {
  const SyncOnlineStatusChanged(this.isOnline);
  final bool isOnline;

  @override
  List<Object?> get props => [isOnline];
}

final class SyncPendingCountChanged extends SyncEvent {
  const SyncPendingCountChanged(this.count);
  final int count;

  @override
  List<Object?> get props => [count];
}
