// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:hive_flutter/hive_flutter.dart' as _i986;
import 'package:injectable/injectable.dart' as _i526;
import 'package:internet_connection_checker/internet_connection_checker.dart'
    as _i973;

import 'core/module/register_module.dart' as _i690;
import 'data/datasources/task_local_data_source.dart' as _i730;
import 'data/datasources/task_remote_data_source.dart' as _i447;
import 'data/models/task_model.dart' as _i218;
import 'data/repositories/task_repository_impl.dart' as _i221;
import 'domain/repository_interfaces/task_repository.dart' as _i481;
import 'presentation/blocs/auth/auth_bloc.dart' as _i34;
import 'presentation/blocs/task/task_bloc.dart' as _i801;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final registerModule = _$RegisterModule();
    gh.factory<_i34.AuthBloc>(() => _i34.AuthBloc());
    gh.lazySingleton<_i361.Dio>(() => registerModule.dio);
    gh.lazySingleton<_i973.InternetConnectionChecker>(
        () => registerModule.internetConnectionChecker);
    await gh.lazySingletonAsync<_i986.Box<_i218.TaskModel>>(
      () => registerModule.taskBox,
      preResolve: true,
    );
    gh.lazySingleton<_i447.TaskRemoteDataSource>(
        () => _i447.TaskRemoteDataSourceImpl(gh<_i361.Dio>()));
    gh.lazySingleton<_i730.TaskLocalDataSource>(
        () => _i730.TaskLocalDataSourceImpl(gh<_i986.Box<_i218.TaskModel>>()));
    gh.lazySingleton<_i481.TaskRepository>(() => _i221.TaskRepositoryImpl(
          remoteDataSource: gh<_i447.TaskRemoteDataSource>(),
          localDataSource: gh<_i730.TaskLocalDataSource>(),
          connectionChecker: gh<_i973.InternetConnectionChecker>(),
        ));
    gh.factory<_i801.TaskBloc>(
        () => _i801.TaskBloc(gh<_i481.TaskRepository>()));
    return this;
  }
}

class _$RegisterModule extends _i690.RegisterModule {}
