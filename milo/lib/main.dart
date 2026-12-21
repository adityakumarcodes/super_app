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
import 'package:milo/features/auth/cubit/auth_cubit.dart';
import 'package:milo/features/chat/cubit/chat_cubit.dart';
import 'package:milo/features/home/cubit/word_cubit.dart';
import 'package:milo/features/home/data/word_repository.dart';
import 'package:milo/features/notes/cubit/task_cubit.dart';
import 'package:milo/features/notes/data/task_service.dart';
import 'package:milo/features/settings/cubit/navigation_cubit.dart';
import 'package:milo/features/settings/cubit/theme_cubit.dart';
import 'package:milo/features/shop/cubit/shop_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
            BlocProvider(create: (_) => WordCubit(repository: wordRepository)),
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
}
