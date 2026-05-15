import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/data/auth_service.dart';
import 'features/auth/provider/auth_provider.dart';
import 'features/projects/data/project_service.dart';
import 'features/projects/provider/project_provider.dart';
import 'features/tasks/data/task_service.dart';
import 'features/tasks/provider/task_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage: tokenStorage);

  runApp(
    MultiProvider(
      providers: [
        Provider<TokenStorage>.value(value: tokenStorage),
        Provider<ApiClient>.value(value: apiClient),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authService: AuthService(apiClient: apiClient),
            tokenStorage: tokenStorage,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ProjectProvider(
            projectService: ProjectService(apiClient: apiClient),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              TaskProvider(taskService: TaskService(apiClient: apiClient)),
        ),
      ],
      child: const TaskFlowApp(),
    ),
  );
}
