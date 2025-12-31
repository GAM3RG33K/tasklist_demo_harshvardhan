import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:tasklist_demo_harshvardhan/data/models/task_model.dart';

@module
abstract class RegisterModule {
  @lazySingleton
  Dio get dio {
    final dio = Dio();
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true),
      );
    }
    return dio;
  }

  @lazySingleton
  InternetConnectionChecker get internetConnectionChecker =>
      InternetConnectionChecker.createInstance();

  @preResolve
  @lazySingleton
  Future<Box<TaskModel>> get taskBox async {
    await Hive.initFlutter();
    Hive.registerAdapter(TaskModelAdapter());
    return await Hive.openBox<TaskModel>('tasks');
  }
}
