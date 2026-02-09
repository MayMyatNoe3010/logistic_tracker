import 'dart:async';

import '../../domain/entities/pending_update_entity.dart';
import '../../domain/repositories/sync_repository.dart';
import '../datasources/pending_updates_local_datasource.dart';
import '../models/pending_update_model.dart';

class SyncRepositoryImpl implements SyncRepository {
  SyncRepositoryImpl(this._local);
  final PendingUpdatesLocalDatasource _local;

  final _countController = StreamController<int>.broadcast();

  @override
  Future<List<PendingUpdateEntity>> getPendingUpdates() async {
    return _local.getAll();
  }

  @override
  Future<void> addPendingUpdate(PendingUpdateEntity update) async {
    await _local.add(PendingUpdateModel(
      id: update.id,
      type: update.type,
      payload: update.payload,
      createdAt: update.createdAt,
    ));
    _countController.add((await getPendingUpdates()).length);
  }

  @override
  Future<void> removePendingUpdate(String id) async {
    await _local.remove(id);
    _countController.add((await getPendingUpdates()).length);
  }

  @override
  Future<void> syncPendingUpdates() async {
    final pending = _local.getAll();
    for (final p in pending) {
      await _local.remove(p.id);
    }
    _countController.add(0);
  }

  @override
  Stream<int> watchPendingCount() async* {
    yield (await getPendingUpdates()).length;
    yield* _countController.stream;
  }
}
