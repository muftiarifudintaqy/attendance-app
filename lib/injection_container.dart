import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:get_it/get_it.dart';
import 'package:checkin/src/data/remote/data_sources/firebase_datasource.dart';
import 'package:checkin/src/data/remote/data_sources/firebase_datasource_implement.dart';
import 'package:checkin/src/data/repositories/firebase_repository_implement.dart';
import 'package:checkin/src/data/service/geolocator.dart';
import 'package:checkin/src/domain/repositories/firebase_repository.dart';
import 'package:checkin/utils/cloudinary_service.dart';
import 'package:checkin/constant/app_config.dart';
import 'package:checkin/src/domain/use_case/add_new_presence_usecase.dart';
import 'package:checkin/src/domain/use_case/get_create_current_user_usecase.dart';
import 'package:checkin/src/domain/use_case/get_current_position_usecase.dart';
import 'package:checkin/src/domain/use_case/get_current_uid_usecase.dart';
import 'package:checkin/src/domain/use_case/get_face_array_usecase.dart';
import 'package:checkin/src/domain/use_case/get_presence_usecase.dart';
import 'package:checkin/src/domain/use_case/get_today_schedule_usecase.dart';
import 'package:checkin/src/domain/use_case/is_already_presence_usecase.dart';
import 'package:checkin/src/domain/use_case/is_sign_in_usecase.dart';
import 'package:checkin/src/domain/use_case/sign_in_usecase.dart';
import 'package:checkin/src/domain/use_case/sign_out_usecase.dart';
import 'package:checkin/src/domain/use_case/sign_up_usecase.dart';
import 'package:checkin/src/presentation/cubit/auth/auth_cubit.dart';
import 'package:checkin/src/presentation/cubit/calendar/calendar_cubit.dart';
import 'package:checkin/src/presentation/cubit/navbar/navbar_cubit.dart';
import 'package:checkin/utils/bloc_observer.dart';
import 'package:checkin/src/presentation/cubit/presence/add_presence/add_presence_cubit.dart';
import 'package:checkin/src/presentation/cubit/user/user_cubit.dart';

import 'src/domain/use_case/add_new_permission_usecase.dart';
import 'src/domain/use_case/get_current_user_usecase.dart';
import 'src/domain/use_case/get_permission_usecase.dart';
import 'src/domain/use_case/store_face_array_usecase.dart';
import 'src/presentation/cubit/presence/load_presence/load_presence_cubit.dart';
import 'src/presentation/cubit/recognition/recognition_cubit.dart';

// Class for dependency injection

GetIt sl = GetIt.instance;

Future<void> init() async {

  //cubit
  sl.registerFactory<AuthCubit>(() => AuthCubit(
      getCurrentUidCase: sl.call(),
      isSignInUseCase: sl.call(),
      signOutUsecase: sl.call(),
      getCurrentUserUsecase: sl.call()
  ));

  sl.registerFactory<UserCubit>(() => UserCubit(
      signUpUseCase: sl.call(),
      signInUseCase: sl.call(),
      getCreateCurrentUseCase: sl.call(),
      getCurrentUserUsecase: sl.call()
  ));


  sl.registerFactory<CalendarCubit>(() => CalendarCubit());

  sl.registerFactory<AddPresenceCubit>(() => AddPresenceCubit(addNewPresenceUseCase: sl.call(), getCurrentPositionUseCase: sl.call(), getFaceArrayUseCase: sl.call()));

  sl.registerFactory<LoadPresenceCubit>(() => LoadPresenceCubit(getPresenceUsecase: sl.call(), isAlreadyPresenceUseCase: sl.call()));



  sl.registerFactory<NavbarCubit>(() => NavbarCubit());

  sl.registerFactory<RecognitionCubit>(() => RecognitionCubit(storeFaceArrayUseCase: sl.call(), getFaceArrayUseCase: sl.call()));

  sl.registerFactory<LogObserver>(() => LogObserver());
  
  //usecase
  sl.registerLazySingleton<SignUpUseCase>(() => SignUpUseCase(repository: sl.call()));
  sl.registerLazySingleton<SignInUseCase>(() => SignInUseCase(repository: sl.call()));
  sl.registerLazySingleton<IsSignInUseCase>(() => IsSignInUseCase(repository: sl.call()));
  sl.registerLazySingleton<SignOutUsecase>(() => SignOutUsecase(repository: sl.call()));
  sl.registerLazySingleton<GetCreateCurrentUseCase>(() => GetCreateCurrentUseCase(repository: sl.call()));
  sl.registerLazySingleton<AddNewPresenceUseCase>(() => AddNewPresenceUseCase(repository: sl.call()));
  sl.registerLazySingleton<AddNewPermissionUseCase>(() => AddNewPermissionUseCase(repository: sl.call()));
  sl.registerLazySingleton<GetCurrentUidUsecase>(() => GetCurrentUidUsecase(repository: sl.call()));
  sl.registerLazySingleton<GetCurrentUserUsecase>(() => GetCurrentUserUsecase(repository: sl.call()));
  sl.registerLazySingleton<GetTodayScheduleUsecase>(() => GetTodayScheduleUsecase(repository: sl.call()));
  sl.registerLazySingleton<GetPresenceUsecase>(() => GetPresenceUsecase(repository: sl.call()));
  sl.registerLazySingleton<GetPermissionUsecase>(() => GetPermissionUsecase(repository: sl.call()));
  sl.registerLazySingleton<GetCurrentPositionUseCase>(() => GetCurrentPositionUseCase(repository: sl.call()));
  sl.registerLazySingleton<IsAlreadyPresenceUseCase>(() => IsAlreadyPresenceUseCase(repository: sl.call()));
  sl.registerLazySingleton<StoreFaceArrayUseCase>(() => StoreFaceArrayUseCase(repository: sl.call()));
  sl.registerLazySingleton<GetFaceArrayUseCase>(() => GetFaceArrayUseCase(repository: sl.call()));

  //repository
  sl.registerLazySingleton<FirebaseRepository>(() => FireBaseRepositoryImplement(dataSource: sl.call(), geoLoc: sl.call()));

  //data source
  sl.registerLazySingleton<FirebaseDataSource>(() => FirebaseDataSourceImplement(auth: sl.call(), firestore: sl.call(), cloudinaryService: sl.call()));

  //service
  sl.registerLazySingleton<GeoLoc>(() => GeoLoc());
  
  //external
  final FirebaseAuth auth = FirebaseAuth.instanceFor(app: Firebase.app());
  final FirebaseFirestore  firestore = FirebaseFirestore.instance;
  final CloudinaryPublic cloudinary = CloudinaryPublic(AppConfig.cloudinaryCloudName, AppConfig.cloudinaryUploadPreset, cache: false);
  final CloudinaryService cloudinaryService = CloudinaryService(cloudinary: cloudinary);

  sl.registerLazySingleton<FirebaseAuth>(() => auth);
  sl.registerLazySingleton<FirebaseFirestore>(() => firestore);
  sl.registerLazySingleton<CloudinaryService>(() => cloudinaryService);
}