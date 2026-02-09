import '../repositories/sync_repository.dart';

class SyncPending {
  SyncPending(this._repository);
  final SyncRepository _repository;

  Future<void> call() => _repository.syncPendingUpdates();
}