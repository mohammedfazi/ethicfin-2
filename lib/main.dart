import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ethinfin/core/theme/app_theme.dart';
import 'package:ethinfin/data/local/task_local_storage.dart';
import 'package:ethinfin/data/remote/task_firestore_service.dart';
import 'package:ethinfin/data/repositories/task_repository.dart';
import 'package:ethinfin/firebase_options.dart';
import 'package:ethinfin/providers/auth_provider.dart';
import 'package:ethinfin/providers/task_provider.dart';
import 'package:ethinfin/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TaskLocalStorage.init();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    try {
      await Firebase.initializeApp();
    } catch (_) {}
  }

  runApp(const TaskApp());
}

class TaskApp extends StatelessWidget {
  const TaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProvider(
          create: (_) => TaskProvider(
            repository: TaskRepository(
              local: TaskLocalStorage(),
              remote: TaskFirestoreService(),
            ),
          )..init(),
        ),
      ],
      child: MaterialApp(
        title: 'Task Manager',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SplashScreen(),
      ),
    );
  }
}
