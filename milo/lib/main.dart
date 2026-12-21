// ignore_for_file: non_constant_identifier_names

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_better_auth/flutter_better_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:milo/features/notes/screens/folder_list_screen.dart';
import 'package:milo/core/network/api_client.dart';
import 'package:milo/core/routing/cubit_router_refresh.dart';
import 'package:milo/features/auth/cubit/auth_cubit.dart';
import 'package:milo/features/chat/cubit/chat_cubit.dart';
import 'package:milo/features/chat/data/chat_models.dart';
import 'package:milo/features/home/cubit/word_cubit.dart';
import 'package:milo/features/home/data/word_repository.dart';
import 'package:milo/features/notes/cubit/task_cubit.dart';
import 'package:milo/features/notes/data/task_service.dart';
import 'package:milo/features/settings/cubit/navigation_cubit.dart';
import 'package:milo/features/settings/cubit/theme_cubit.dart';
import 'package:milo/core/config/app_config.dart';
import 'package:milo/features/notes/data/task.dart';
import 'package:milo/features/notes/screens/add_task_screen.dart';
import 'package:milo/features/calendar/screens/calendar_screen.dart';
import 'package:milo/features/chat/screens/chat_screen.dart';
import 'package:milo/features/chat/screens/contacts_screen.dart';
import 'package:milo/features/chat/screens/chat_details_screen.dart';
import 'package:milo/app/not_found.dart';
import 'package:milo/features/home/screens/home_screen.dart';
import 'package:milo/features/auth/screens/login_screen.dart';
import 'package:milo/features/notes/screens/note_details_screen.dart';
import 'package:milo/features/notes/screens/notebook_screen.dart';
import 'package:milo/features/settings/screens/settings_screen.dart';
import 'package:milo/features/shop/screens/shop_screen.dart';
import 'package:milo/features/social/screens/social_screen.dart';
import 'package:milo/core/storage/preferences_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
  final router = _createRouter(authCubit);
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

GoRouter _createRouter(AuthCubit authCubit) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: CubitRouterRefresh(authCubit),
    errorBuilder: (context, state) => const Error404Screen(),
    redirect: (context, state) {
      final isLogin = state.matchedLocation == '/login';
      final isAuthLoading = state.matchedLocation == '/auth-loading';

      if (authCubit.state.isRestoring) {
        return isAuthLoading ? null : '/auth-loading';
      }
      if (!authCubit.state.isAuthenticated) return isLogin ? null : '/login';
      return isLogin || isAuthLoading ? '/' : null;
    },
    routes: [
      GoRoute(
        path: '/auth-loading',
        builder: (context, state) => AuthLoadingScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) {
          final showNavigationBar =
              context.select((NavigationCubit cubit) => cubit.state.view) ==
              NavigationView.navbar;

          return Scaffold(
            body: child,
            bottomNavigationBar: showNavigationBar
                ? const AppBottomNavigation()
                : null,
          );
        },
        routes: [
          GoRoute(path: '/', builder: (context, state) => const MyHomePage()),
          GoRoute(
            path: '/notebook',
            builder: (context, state) => const NotebookPage(),
          ),
          GoRoute(path: '/chat', builder: (context, state) => const ChatPage()),
          GoRoute(path: '/shop', builder: (context, state) => const ShopPage()),
          GoRoute(
            path: '/social',
            builder: (context, state) => const SocialPage(),
          ),
        ],
      ),
      GoRoute(
        path: '/notebook/folder/:id',
        builder: (context, state) {
          final folderId = int.tryParse(state.pathParameters['id'] ?? '');
          if (folderId == null) return const _MissingNotePage();
          return FolderList(folderId: folderId);
        },
      ),
      GoRoute(
        path: '/notebook/note/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null) return const _MissingNotePage();

          final task = state.extra;
          return NoteDetailsPage(
            noteId: id,
            initialTask: task is Task ? task : null,
          );
        },
      ),
      GoRoute(
        path: '/notebook/addTask',
        builder: (context, state) => AddTaskScreen(
          folderId: int.tryParse(state.uri.queryParameters['folderId'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/notebook/note/:id/edit',
        redirect: (context, state) => state.extra is Task
            ? null
            : '/notebook/note/${state.pathParameters['id']}',
        builder: (context, state) => AddTaskScreen(note: state.extra as Task),
      ),
      GoRoute(
        path: '/chat/details',
        builder: (context, state) {
          final contact = state.extra;
          return ChatDetails(contact: contact is ChatUsers ? contact : null);
        },
      ),
      GoRoute(
        path: '/chat/new',
        builder: (context, state) => const ContactPickerPage(),
      ),
      GoRoute(
        path: '/calendar',
        builder: (context, state) => const CalendarPage(),
      ),
      GoRoute(path: '/settings', builder: (context, state) => SettingsPage()),
    ],
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeCubit>().state;
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Milo',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: themeState.color,
        brightness: Brightness.light,
        fontFamily: GoogleFonts.poppins().fontFamily,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: themeState.color,
        brightness: Brightness.dark,
        fontFamily: GoogleFonts.poppins().fontFamily,
      ),
      themeMode: themeState.mode,
      routerConfig: router,
    );
  }
}

class _MissingNotePage extends StatelessWidget {
  const _MissingNotePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Note')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'This note link is not valid.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/notebook'),
                child: const Text('Back to notes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
