import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_better_auth/flutter_better_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/app/app.dart';
import 'package:milo/app/router.dart';
import 'package:milo/core/config/app_config.dart';
import 'package:milo/core/network/api_client.dart';
import 'package:milo/core/storage/preferences_service.dart';
import 'package:milo/core/theme/app_theme.dart';
import 'package:milo/features/auth/cubit/auth_cubit.dart';
import 'package:milo/features/chat/cubit/chat_cubit.dart';
import 'package:milo/features/home/cubit/word_cubit.dart';
import 'package:milo/features/home/data/word_repository.dart';
import 'package:milo/features/notes/cubit/task_cubit.dart';
import 'package:milo/features/notes/cubit/note_lock_cubit.dart';
import 'package:milo/features/notes/data/task_service.dart';
import 'package:milo/features/settings/cubit/navigation_cubit.dart';
import 'package:milo/features/settings/cubit/theme_cubit.dart';
import 'package:milo/features/shop/cubit/shop_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _bootstrapAndRun();
}

Future<void> _bootstrapAndRun() async {
  try {
    await FlutterBetterAuth.initialize(url: AppConfig.authBaseUrl);
    if (!kIsWeb) {
      FlutterBetterAuth.dioClient.options.headers['origin'] = Uri.parse(
        AppConfig.apiBaseUrl,
      ).origin;
    }

    final preferences = await PreferencesService.load();
    final apiClient = ApiClient();
    final taskService = TaskService(client: apiClient);
    final wordRepository = WordRepository(apiClient);
    final authCubit = AuthCubit(FlutterBetterAuth.client);
    final router = createAppRouter(authCubit);
    unawaited(authCubit.restoreSession());

    runApp(
      BetterAuthProvider(
        child: MultiRepositoryProvider(
          providers: [
            RepositoryProvider.value(value: apiClient),
            RepositoryProvider.value(value: taskService),
            RepositoryProvider.value(value: wordRepository),
          ],
          child: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: authCubit),
              BlocProvider(create: (_) => ChatCubit()),
              BlocProvider(create: (_) => NavigationCubit(preferences)),
              BlocProvider(create: (_) => ThemeCubit(preferences)),
              BlocProvider(
                create: (_) => NoteLockCubit(preferences: preferences),
              ),
              BlocProvider(
                create: (_) => WordCubit(repository: wordRepository),
              ),
              BlocProvider(create: (_) => TaskCubit(taskService: taskService)),
              BlocProvider(create: (_) => ShopCubit()),
            ],
            child: BlocListener<AuthCubit, AuthState>(
              listenWhen: (previous, current) =>
                  previous.isAuthenticated && !current.isAuthenticated,
              listener: (context, _) => context.read<TaskCubit>().clear(),
              child: MyApp(router: router),
            ),
          ),
        ),
      ),
    );
  } catch (error, stackTrace) {
    debugPrint('App initialization failed: $error\n$stackTrace');
    runApp(_StartupErrorApp(onRetry: _bootstrapAndRun));
  }
}

class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Milo',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Unable to start Milo',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Check your network or app configuration and try again.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: onRetry, child: const Text('Retry')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
