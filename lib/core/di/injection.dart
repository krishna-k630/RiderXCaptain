import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/approval/data/datasources/approval_local_datasource.dart';
import '../../features/approval/data/repositories/approval_repository_impl.dart';
import '../../features/approval/domain/repositories/approval_repository.dart';
import '../../features/approval/presentation/bloc/approval_bloc.dart';
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/logout.dart';
import '../../features/auth/domain/usecases/restore_session.dart';
import '../../features/auth/domain/usecases/send_otp.dart';
import '../../features/auth/domain/usecases/verify_otp.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/availability/data/repositories/availability_repository_impl.dart';
import '../../features/availability/domain/repositories/availability_repository.dart';
import '../../features/availability/presentation/bloc/availability_bloc.dart';
import '../../features/bank_details/data/repositories/bank_details_repository_impl.dart';
import '../../features/bank_details/domain/repositories/bank_details_repository.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../features/dashboard/presentation/cubit/map_cubit.dart';
import '../../features/earnings/data/repositories/earnings_repository_impl.dart';
import '../../features/earnings/domain/repositories/earnings_repository.dart';
import '../../features/earnings/presentation/cubit/earnings_summary_cubit.dart';
import '../../features/kyc/data/repositories/kyc_repository_impl.dart';
import '../../features/kyc/domain/repositories/kyc_repository.dart';
import '../../features/location/data/repositories/location_repository_impl.dart';
import '../../features/location/domain/repositories/location_repository.dart';
import '../../features/location/presentation/bloc/location_tracking_bloc.dart';
import '../../features/onboarding/presentation/bloc/onboarding_cubit.dart';
import '../../features/registration/data/datasources/registration_local_datasource.dart';
import '../../features/registration/data/datasources/registration_remote_datasource.dart';
import '../../features/registration/data/repositories/registration_repository_impl.dart';
import '../../features/registration/domain/repositories/registration_repository.dart';
import '../../features/registration/presentation/bloc/registration_bloc.dart';
import '../../features/rides/data/repositories/ride_request_repository_impl.dart';
import '../../features/rides/data/repositories/route_repository_impl.dart';
import '../../features/rides/domain/repositories/ride_request_repository.dart';
import '../../features/rides/domain/repositories/route_repository.dart';
import '../../features/rides/presentation/bloc/active_ride_bloc.dart';
import '../../features/rides/presentation/bloc/ride_request_bloc.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../../features/vehicle/data/repositories/vehicle_repository_impl.dart';
import '../../features/vehicle/domain/repositories/vehicle_repository.dart';
import '../../services/location/location_tracking_service.dart';
import '../../services/media/image_pick_service.dart';
import '../../services/realtime/delivery_location_tracker.dart';
import '../../services/realtime/realtime_service.dart';
import '../../services/rides/ride_alert_service.dart';
import '../../services/storage/local_storage_service.dart';
import '../../services/storage/secure_storage_service.dart';
import '../config/app_config.dart';
import '../network/api_client.dart';
import '../network/network_info.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  sl
    ..registerLazySingleton(() => Connectivity())
    ..registerLazySingleton(() => prefs);

  sl
    ..registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()))
    ..registerLazySingleton(() => ApiClient())
    ..registerLazySingleton(() => ImagePickService());

  sl
    ..registerLazySingleton<SecureStorageService>(
      () => SecureStorageServiceImpl(),
    )
    ..registerLazySingleton<LocalStorageService>(
      () => LocalStorageServiceImpl(sl()),
    );

  // Location + realtime
  sl
    ..registerLazySingleton<LocationTrackingService>(
      () => GeolocatorLocationTrackingService(),
    )
    ..registerLazySingleton<LocationRepository>(
      () => LocationRepositoryImpl(sl()),
    )
    ..registerLazySingleton<RealtimeService>(
      () => AppConfig.hasSocketUrl
          ? SocketRealtimeService(socketUrl: AppConfig.socketUrl)
          : MockRealtimeService(),
    )
    ..registerLazySingleton(
      () => DeliveryLocationTracker(
        realtimeService: sl(),
        locationTrackingService: sl(),
        connectivity: sl(),
      ),
    );

  // Auth
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => DemoAuthRemoteDataSource(),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(
        secureStorage: sl(),
        localStorage: sl(),
      ),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteDataSource: sl(),
        localDataSource: sl(),
        networkInfo: sl(),
        apiClient: sl(),
      ),
    )
    ..registerLazySingleton(() => SendOtp(sl()))
    ..registerLazySingleton(() => VerifyOtp(sl()))
    ..registerLazySingleton(() => RestoreSession(sl()))
    ..registerLazySingleton(() => Logout(sl()));

  // Registration / KYC / Vehicle / Bank / Approval
  sl
    ..registerLazySingleton<RegistrationLocalDataSource>(
      () => RegistrationLocalDataSourceImpl(
        localStorage: sl(),
        secureStorage: sl(),
      ),
    )
    ..registerLazySingleton<RegistrationRemoteDataSource>(
      () => DemoRegistrationRemoteDataSource(),
    )
    ..registerLazySingleton<RegistrationRepository>(
      () => RegistrationRepositoryImpl(
        local: sl(),
        remote: sl(),
        networkInfo: sl(),
      ),
    )
    ..registerLazySingleton<KycRepository>(() => KycRepositoryImpl())
    ..registerLazySingleton<VehicleRepository>(() => VehicleRepositoryImpl())
    ..registerLazySingleton<BankDetailsRepository>(
      () => BankDetailsRepositoryImpl(),
    )
    ..registerLazySingleton<ApprovalLocalDataSource>(
      () => ApprovalLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<ApprovalRepository>(
      () => ApprovalRepositoryImpl(sl()),
    );

  // Dashboard / availability / earnings
  sl
    ..registerLazySingleton<AvailabilityRepository>(
      () => AvailabilityRepositoryImpl(sl()),
    )
    ..registerLazySingleton<EarningsRepository>(() => EarningsRepositoryImpl())
    ..registerLazySingleton<DashboardRepository>(
      () => DashboardRepositoryImpl(
        earningsRepository: sl(),
        registrationRepository: sl(),
      ),
    );

  // Rides / routes
  sl
    ..registerLazySingleton(() => RideAlertService())
    ..registerLazySingleton<RouteRepository>(() => RouteRepositoryImpl(sl()))
    ..registerLazySingleton<RideRequestRepository>(
      () => RideRequestRepositoryImpl(
        realtimeService: sl(),
        locationTrackingService: sl(),
        localStorage: sl(),
      ),
    );

  // Presentation
  sl
    ..registerFactory(
      () => AuthBloc(
        restoreSession: sl(),
        sendOtp: sl(),
        verifyOtp: sl(),
        logout: sl(),
        authRepository: sl(),
        deliveryLocationTracker: sl(),
      ),
    )
    ..registerLazySingleton(() => OnboardingCubit(sl()))
    ..registerLazySingleton(() => SettingsCubit(sl()))
    ..registerFactory(
      () => RegistrationBloc(
        registrationRepository: sl(),
        approvalRepository: sl(),
        vehicleRepository: sl(),
        bankDetailsRepository: sl(),
      ),
    )
    ..registerFactory(() => ApprovalBloc(sl()))
    ..registerFactory(() => DashboardBloc(sl()))
    ..registerFactory(
      () => AvailabilityBloc(
        availabilityRepository: sl(),
        locationRepository: sl(),
        networkInfo: sl(),
        realtimeService: sl(),
      ),
    )
    ..registerFactory(
      () => LocationTrackingBloc(
        locationRepository: sl(),
      ),
    )
    ..registerFactory(MapCubit.new)
    ..registerFactory(() => EarningsSummaryCubit(sl()))
    ..registerFactory(
      () => RideRequestBloc(
        rideRequestRepository: sl(),
        routeRepository: sl(),
        locationTrackingService: sl(),
        rideAlertService: sl(),
      ),
    )
    ..registerFactory(
      () => ActiveRideBloc(
        rideRequestRepository: sl(),
        routeRepository: sl(),
        locationTrackingService: sl(),
        deliveryLocationTracker: sl(),
      ),
    );
}
