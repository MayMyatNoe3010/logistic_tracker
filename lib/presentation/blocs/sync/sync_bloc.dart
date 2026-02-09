import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/repositories/sync_repository.dart';
import '../../../domain/usecases/sync_pending.dart';

part 'sync_event.dart';
part 'sync_state.dart';

/// When online, syncs pending offline updates. Watches connectivity (injected) and pending count.
class SyncBloc extends Bloc<SyncEvent, SyncState> {
  SyncBloc({
    required SyncPending syncPendingUseCase,
    required SyncRepository syncRepository,
    required Stream<bool> onlineStream,
  })  : _syncPending = syncPendingUseCase,
        _syncRepository = syncRepository,
        _onlineStream = onlineStream,
        super(const SyncInitial()) {
    on<SyncTriggerRequested>(_onSyncTriggered);
    on<SyncOnlineStatusChanged>(_onOnlineStatusChanged);
    on<SyncPendingCountChanged>(_onPendingCountChanged);
    _watchPendingAndOnline();
  }

  final SyncPending _syncPending;
  final SyncRepository _syncRepository;
  final Stream<bool> _onlineStream;
  StreamSubscription<bool>? _onlineSub;
  StreamSubscription<int>? _pendingSub;

  void _watchPendingAndOnline() {
    _pendingSub = _syncRepository.watchPendingCount().listen((count) {
      add(SyncPendingCountChanged(count));
    });
    _onlineSub = _onlineStream.listen((online) {
      add(SyncOnlineStatusChanged(online));
    });
  }

  int _pendingCount = 0;

  Future<void> _onSyncTriggered(SyncTriggerRequested event, Emitter<SyncState> emit) async {
    if (!event.isOnline) {
      emit(SyncOffline(pendingCount: _pendingCount));
      return;
    }
    emit(SyncSyncing(pendingCount: _pendingCount));
    try {
      await _syncPending();
      _pendingCount = 0;
      emit(const SyncSynced());
    } catch (e) {
      emit(SyncError(e.toString(), pendingCount: _pendingCount));
    }
  }

  void _onOnlineStatusChanged(SyncOnlineStatusChanged event, Emitter<SyncState> emit) {
    if (event.isOnline) {
      add(const SyncTriggerRequested(isOnline: true));
    } else {
      emit(SyncOffline(pendingCount: _pendingCount));
    }
  }

  void _onPendingCountChanged(SyncPendingCountChanged event, Emitter<SyncState> emit) {
    _pendingCount = event.count;
    final current = state;
    if (current is SyncOffline) {
      emit(SyncOffline(pendingCount: event.count));
    } else if (current is SyncSynced || current is SyncInitial) {
      emit(SyncSynced(pendingCount: event.count));
    }
  }

  @override
  Future<void> close() {
    _onlineSub?.cancel();
    _pendingSub?.cancel();
    return super.close();
  }
}
