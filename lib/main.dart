import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/order/order_bloc.dart';
import 'presentation/blocs/tracking/tracking_bloc.dart';
import 'presentation/blocs/location/location_bloc.dart';
import 'presentation/blocs/battery/battery_bloc.dart';
import 'presentation/blocs/sync/sync_bloc.dart';
import 'presentation/routes/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Injection.init();
  runApp(const LogisticApp());
}

class LogisticApp extends StatelessWidget {
  const LogisticApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => Injection.createAuthBloc()..add(const AuthCheckRequested())),
        BlocProvider<OrderBloc>(create: (_) => Injection.createOrderBloc()),
        BlocProvider<TrackingBloc>(create: (_) => Injection.createTrackingBloc()),
        BlocProvider<LocationBloc>(create: (_) => Injection.createLocationBloc()),
        BlocProvider<BatteryBloc>(create: (_) => Injection.createBatteryBloc()),
        BlocProvider<SyncBloc>(create: (_) => Injection.createSyncBloc()),
      ],
      child: MaterialApp(
        title: 'Logistics Tracking',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.light),
          useMaterial3: true,
        ),
        onGenerateRoute: AppRouter.onGenerateRoute,
        initialRoute: AppRouter.login,
      ),
    );
  }
}
