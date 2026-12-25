import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/app/app.dart';
import 'package:milo/app/not_found.dart';
import 'package:milo/app/routes.dart';
import 'package:milo/core/routing/cubit_router_refresh.dart';
import 'package:milo/features/auth/cubit/auth_cubit.dart';
import 'package:milo/features/auth/screens/login_screen.dart';
import 'package:milo/features/calendar/screens/calendar_screen.dart';
import 'package:milo/features/chat/data/chat_models.dart';
import 'package:milo/features/chat/screens/chat_details_screen.dart';
import 'package:milo/features/chat/screens/chat_screen.dart';
import 'package:milo/features/chat/screens/contacts_screen.dart';
import 'package:milo/features/chat/screens/conversation_info_screen.dart';
import 'package:milo/features/home/screens/home_screen.dart';
import 'package:milo/features/notes/data/task.dart';
import 'package:milo/features/notes/screens/add_task_screen.dart';
import 'package:milo/features/notes/screens/folder_list_screen.dart';
import 'package:milo/features/notes/screens/note_details_screen.dart';
import 'package:milo/features/notes/screens/notebook_screen.dart';
import 'package:milo/features/settings/cubit/navigation_cubit.dart';
import 'package:milo/features/settings/data/store_apps.dart';
import 'package:milo/features/settings/screens/about_screen.dart';
import 'package:milo/features/settings/screens/app_details_screen.dart';
import 'package:milo/features/settings/screens/appearance_screen.dart';
import 'package:milo/features/settings/screens/profile_screen.dart';
import 'package:milo/features/settings/screens/settings_screen.dart';
import 'package:milo/features/settings/screens/store_screen.dart';
import 'package:milo/features/shop/screens/shop_screen.dart';
import 'package:milo/features/social/screens/social_screen.dart';

/// Builds the application's [GoRouter] with auth-aware redirects and
/// indexed-stack bottom tab branches matching [NavigationTab] order.
GoRouter createAppRouter(AuthCubit authCubit) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: CubitRouterRefresh(authCubit),
    errorBuilder: (context, state) => const Error404Screen(),
    redirect: (context, state) {
      final isLogin = state.matchedLocation == AppRoutes.login;
      final isAuthLoading = state.matchedLocation == AppRoutes.authLoading;

      if (authCubit.state.isRestoring) {
        return isAuthLoading ? null : AppRoutes.authLoading;
      }
      if (!authCubit.state.isAuthenticated) {
        return isLogin ? null : AppRoutes.login;
      }
      return isLogin || isAuthLoading ? AppRoutes.home : null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.authLoading,
        builder: (context, state) => const AuthLoadingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const MyHomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.notebook,
                builder: (context, state) => const NotebookPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.chat,
                builder: (context, state) => const ChatPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.shop,
                builder: (context, state) => const ShopPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.social,
                builder: (context, state) => const SocialPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/notebook/folder/:id',
        builder: (context, state) {
          final folderId = int.tryParse(state.pathParameters['id'] ?? '');
          if (folderId == null) {
            return const MissingResourceScreen(
              title: 'Folder',
              message: 'This folder link is not valid.',
              actionLabel: 'Back to notes',
              fallbackRoute: AppRoutes.notebook,
            );
          }
          return FolderList(folderId: folderId);
        },
      ),
      GoRoute(
        path: '/notebook/note/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null) {
            return const MissingResourceScreen(
              title: 'Note',
              message: 'This note link is not valid.',
              actionLabel: 'Back to notes',
              fallbackRoute: AppRoutes.notebook,
            );
          }

          final task = state.extra;
          return NoteDetailsPage(
            noteId: id,
            initialTask: task is Task ? task : null,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.addTaskPath,
        builder: (context, state) => AddTaskScreen(
          folderId: int.tryParse(state.uri.queryParameters['folderId'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/notebook/note/:id/edit',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null) {
            return const MissingResourceScreen(
              title: 'Note',
              message: 'This note link is not valid.',
              actionLabel: 'Back to notes',
              fallbackRoute: AppRoutes.notebook,
            );
          }
          final task = state.extra;
          return AddTaskScreen(noteId: id, note: task is Task ? task : null);
        },
      ),
      GoRoute(
        path: AppRoutes.chatDetails,
        builder: (context, state) {
          final contact = state.extra;
          return ChatDetails(contact: contact is ChatUsers ? contact : null);
        },
      ),
      GoRoute(
        path: AppRoutes.chatNew,
        builder: (context, state) => const ContactPickerPage(),
      ),
      GoRoute(
        path: '/chat/info/:id',
        builder: (context, state) {
          final id = Uri.decodeComponent(state.pathParameters['id'] ?? '');
          return ConversationInfoScreen(conversationId: id);
        },
      ),
      GoRoute(
        path: '/shop/product/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          final product = id == null ? null : findShopProduct(id);
          if (product == null) {
            return const MissingResourceScreen(
              title: 'Product',
              message: 'This product could not be found.',
              actionLabel: 'Back to shop',
              fallbackRoute: AppRoutes.shop,
            );
          }
          return ProductDetailsScreen(product: product);
        },
      ),
      GoRoute(
        path: AppRoutes.shopCart,
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: AppRoutes.calendar,
        builder: (context, state) => const CalendarPage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.settingsProfile,
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.settingsAppearance,
        builder: (context, state) => const AppearancePage(),
      ),
      GoRoute(
        path: AppRoutes.settingsStore,
        builder: (context, state) => const AppStoreScreen(),
      ),
      GoRoute(
        path: '/settings/store/:appName',
        builder: (context, state) {
          final extra = state.extra;
          final rawName = state.pathParameters['appName'] ?? '';
          final app = extra is StoreApp
              ? extra
              : findStoreApp(Uri.decodeComponent(rawName));
          if (app == null) {
            return const MissingResourceScreen(
              title: 'App Store',
              message: 'This app could not be found.',
              actionLabel: 'Back to App Store',
              fallbackRoute: AppRoutes.settingsStore,
            );
          }
          return AppDetailsPage(
            name: app.name,
            icon: app.icon,
            about: app.about,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.settingsAbout,
        builder: (context, state) => const AboutMiloPage(),
      ),
      GoRoute(
        path: AppRoutes.settingsLicenses,
        builder: (context, state) => const LicensePage(),
      ),
    ],
  );
}

class _AppShell extends StatefulWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  final List<int> _history = [NavigationTab.home.index];
  bool _isPopping = false;

  @override
  void didUpdateWidget(covariant _AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final current = widget.navigationShell.currentIndex;

    if (_isPopping) {
      _isPopping = false;
      return;
    }

    if (current == NavigationTab.home.index) {
      _history
        ..clear()
        ..add(NavigationTab.home.index);
    } else if (_history.isEmpty || _history.last != current) {
      _history.remove(current);
      _history.add(current);
    }
  }

  void _handleBack() {
    if (_history.length <= 1) return;
    _isPopping = true;
    _history.removeLast();
    widget.navigationShell.goBranch(_history.last);
  }

  @override
  Widget build(BuildContext context) {
    final showNavigationBar =
        context.select((NavigationCubit cubit) => cubit.state.view) ==
        NavigationView.navbar;
    final canExit = _history.length <= 1;

    return PopScope(
      canPop: canExit,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        body: widget.navigationShell,
        bottomNavigationBar: showNavigationBar
            ? AppBottomNavigation(navigationShell: widget.navigationShell)
            : null,
      ),
    );
  }
}
