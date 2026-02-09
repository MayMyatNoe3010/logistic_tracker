import '../entities/pending_update_entity.dart';

abstract class SyncRepository {
  Future<List<PendingUpdateEntity>> getPendingUpdates();
  Future<void> addPendingUpdate(PendingUpdateEntity update);
  Future<void> removePendingUpdate(String id);
  Future<void> syncPendingUpdates();
  Stream<int> watchPendingCount();
}
