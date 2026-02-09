import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../core/network/fake_api_service.dart';
import '../../core/services/connectivity_service.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/datasources/driver_remote_datasource.dart';
import '../../data/datasources/location_remote_datasource.dart';
import '../../data/datasources/order_local_datasource.dart';
import '../../data/datasources/order_remote_datasource.dart';
import '../../data/datasources/pending_updates_local_datasource.dart';
import '../../data/datasources/route_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/driver_repository_impl.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../../data/repositories/route_repository_impl.dart';
import '../../data/repositories/sync_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/driver_repository.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/repositories/order_repository.dart';
import '../../domain/repositories/route_repository.dart';
import '../../domain/repositories/sync_repository.dart';
import '../../domain/usecases/auth_get_current_user.dart';
import '../../domain/usecases/auth_login.dart';
import '../../domain/usecases/auth_logout.dart';
import '../../domain/usecases/order_assign.dart';
import '../../domain/usecases/orders_get.dart';
import '../../domain/usecases/order_update_status.dart';
import '../../domain/usecases/route_optimize.dart';
import '../../domain/usecases/sync_pending.dart';
import '../../presentation/blocs/auth/auth_bloc.dart';
import '../../presentation/blocs/order/order_bloc.dart';
import '../../presentation/blocs/tracking/tracking_bloc.dart';
import '../../presentation/blocs/location/location_bloc.dart';
import '../../presentation/blocs/battery/battery_bloc.dart';
import '../../presentation/blocs/sync/sync_bloc.dart';

/// Simple service locator. For larger apps, use get_it or injectable.
class Injection {
  static late FakeApiService fakeApi;
  static late ConnectivityService connectivity;
  static late Box<dynamic> boxOrders;
  static late Box<dynamic> boxPreferences;

  static late AuthRepository authRepository;
  static late OrderRepository orderRepository;
  static late LocationRepository locationRepository;
  static late RouteRepository routeRepository;
  static late SyncRepository syncRepository;

  static Future<void> init() async {
    await Hive.initFlutter();
    boxOrders = await Hive.openBox(AppConstants.boxOrders);
    boxPreferences = await Hive.openBox(AppConstants.boxPreferences);
    final boxPending = await Hive.openBox('pending_updates');

    connectivity = ConnectivityService();
    fakeApi = FakeApiService(isOnline: true);
    fakeApi.isOnline = connectivity.isOnline;
    connectivity.onlineStream.listen((online) {
      fakeApi.isOnline = online;
    });

    final authRemote = AuthRemoteDatasource(fakeApi);
    final orderRemote = OrderRemoteDatasource(fakeApi);
    final orderLocal = OrderLocalDatasource(boxOrders);
    final locationRemote = LocationRemoteDatasource(fakeApi);
    final routeRemote = RouteRemoteDatasource(fakeApi);
    final driverRemote = DriverRemoteDatasource(fakeApi);
    final pendingLocal = PendingUpdatesLocalDatasource(boxPending);

    authRepository = AuthRepositoryImpl(authRemote, boxPreferences);
    orderRepository = OrderRepositoryImpl(orderRemote, orderLocal);
    locationRepository = LocationRepositoryImpl(locationRemote);
    routeRepository = RouteRepositoryImpl(routeRemote);
    syncRepository = SyncRepositoryImpl(pendingLocal);
  }

  static AuthBloc createAuthBloc() {
    return AuthBloc(
      loginUseCase: AuthLogin(authRepository),
      logoutUseCase: AuthLogout(authRepository),
      getCurrentUserUseCase: AuthGetCurrentUser(authRepository),
    );
  }

  static OrderBloc createOrderBloc() {
    return OrderBloc(
      getOrdersUseCase: OrdersGet(orderRepository),
      updateStatusUseCase: OrderUpdateStatus(orderRepository),
      assignOrderUseCase: OrderAssign(orderRepository),
    );
  }

  static TrackingBloc createTrackingBloc() {
    return TrackingBloc(routeOptimizeUseCase: RouteOptimize(routeRepository));
  }

  static LocationBloc createLocationBloc() {
    return LocationBloc(locationRepository);
  }

  static BatteryBloc createBatteryBloc() {
    return BatteryBloc();
  }

  static SyncBloc createSyncBloc() {
    return SyncBloc(
      syncPendingUseCase: SyncPending(syncRepository),
      syncRepository: syncRepository,
      onlineStream: connectivity.onlineStream,
    );
  }
}
