import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasklist_demo_harshvardhan/core/theme/app_theme.dart';
import 'package:tasklist_demo_harshvardhan/injection_container.dart';
import 'package:tasklist_demo_harshvardhan/presentation/blocs/task/task_bloc.dart';
import 'package:tasklist_demo_harshvardhan/presentation/blocs/task/task_state.dart';
import 'package:tasklist_demo_harshvardhan/presentation/blocs/auth/auth_bloc.dart';
import 'package:tasklist_demo_harshvardhan/presentation/blocs/auth/auth_state.dart';
import 'package:tasklist_demo_harshvardhan/presentation/screens/home_screen.dart';
import 'package:tasklist_demo_harshvardhan/presentation/screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kDebugMode) {
    Bloc.observer = SimpleBlocObserver();
  }
  await configureDependencies();
  runApp(const MyApp());
}

class SimpleBlocObserver extends BlocObserver {
  @override
  void onTransition(Bloc bloc, Transition transition) {
    super.onTransition(bloc, transition);
    if (kDebugMode) {
      print('${bloc.runtimeType} $transition');
    }
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    if (kDebugMode) {
      print('${bloc.runtimeType} $error');
    }
    super.onError(bloc, error, stackTrace);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<TaskBloc>()..add(LoadTasks())),
        BlocProvider(create: (context) => getIt<AuthBloc>()),
      ],
      child: MaterialApp(
        title: 'Task Manager',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is Authenticated) {
              return const HomeScreen();
            }
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}
