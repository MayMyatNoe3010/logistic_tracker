import 'package:hive_flutter/hive_flutter.dart';

import '../models/pending_update_model.dart';

class PendingUpdatesLocalDatasource {
  PendingUpdatesLocalDatasource(this._box);
  final Box<dynamic> _box;

  static const String _keyList = 'pending_updates_list';

  List<PendingUpdateModel> getAll() {
    final list = _box.get(_keyList) as List<dynamic>? ?? [];
    return list
        .map((e) => PendingUpdateModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> add(PendingUpdateModel update) async {
    final list = getAll();
    list.add(update);
    await _box.put(_keyList, list.map((e) => e.toJson()).toList());
  }

  Future<void> remove(String id) async {
    final list = getAll().where((e) => e.id != id).toList();
    await _box.put(_keyList, list.map((e) => e.toJson()).toList());
  }

  Future<void> clear() async {
    await _box.delete(_keyList);
  }
}
