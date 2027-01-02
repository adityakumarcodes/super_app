import 'package:dio/dio.dart';
import 'package:flutter_better_auth/flutter_better_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/app/app.dart';
import 'package:milo/app/not_found.dart';
import 'package:milo/core/storage/preferences_service.dart';
import 'package:milo/features/auth/cubit/auth_cubit.dart';
import 'package:milo/features/auth/screens/login_screen.dart';
import 'package:milo/features/calendar/screens/calendar_screen.dart';
import 'package:milo/features/chat/cubit/chat_cubit.dart';
import 'package:milo/features/chat/screens/chat_details_screen.dart';
import 'package:milo/features/chat/screens/chat_screen.dart';
import 'package:milo/features/chat/screens/contacts_screen.dart';
import 'package:milo/features/chat/screens/conversation_info_screen.dart';
import 'package:milo/features/home/cubit/word_cubit.dart';
import 'package:milo/features/home/screens/home_screen.dart';
import 'package:milo/features/notes/cubit/task_cubit.dart';
import 'package:milo/features/notes/screens/add_task_screen.dart';
import 'package:milo/features/notes/screens/folder_list_screen.dart';
import 'package:milo/features/notes/screens/note_details_screen.dart';
import 'package:milo/features/notes/screens/notebook_screen.dart';
import 'package:milo/features/settings/cubit/navigation_cubit.dart';
import 'package:milo/features/settings/cubit/theme_cubit.dart';
import 'package:milo/features/settings/data/store_apps.dart';
import 'package:milo/features/settings/screens/about_screen.dart';
import 'package:milo/features/settings/screens/app_details_screen.dart';
import 'package:milo/features/settings/screens/appearance_screen.dart';
import 'package:milo/features/settings/screens/profile_screen.dart';
import 'package:milo/features/settings/screens/settings_screen.dart';
import 'package:milo/features/settings/screens/store_screen.dart';
import 'package:milo/features/shop/cubit/shop_cubit.dart';
import 'package:milo/features/shop/screens/shop_screen.dart';
import 'package:milo/features/social/screens/social_screen.dart';
import 'package:milo_widgetbook/sample_data.dart';
import 'package:milo_widgetbook/screen_sample_data.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookFolder buildScreensFolder(PreferencesService preferences) {
  return WidgetbookFolder(
    name: 'Screens',
    children: [
      WidgetbookFolder(
        name: 'Auth Screens',
        children: [
          _screen(
            'AuthLoadingScreen',
            (context) => _preview(const AuthLoadingScreen(), auth: true),
          ),
          _screen(
            'LoginScreen',
            (context) => _preview(const LoginScreen(), auth: true),
          ),
        ],
      ),
      WidgetbookFolder(
        name: 'Home Screens',
        children: [
          _screen(
            'HomeScreen',
            (context) => _preview(
              const MyHomePage(),
              word: true,
              navigation: true,
              preferences: preferences,
            ),
          ),
        ],
      ),
      WidgetbookFolder(
        name: 'Calendar Screens',
        children: [
          _screen(
            'CalendarScreen',
            (context) => _preview(const CalendarPage()),
          ),
        ],
      ),
      WidgetbookFolder(
        name: 'Chat Screens',
        children: [
          _screen(
            'ChatScreen',
            (context) => _preview(const ChatPage(), chat: true),
          ),
          _screen(
            'ChatDetailsScreen',
            (context) => _preview(
              const ChatDetails(conversationId: 'dm_user_1'),
              chat: true,
            ),
          ),
          _screen(
            'ContactPickerScreen',
            (context) => _preview(
              const ContactPickerPage(
                previewContacts: ScreenSampleData.contacts,
              ),
              chat: true,
            ),
          ),
          _screen(
            'ConversationInfoScreen',
            (context) => _preview(
              const ConversationInfoScreen(conversationId: 'group_milo_core'),
              chat: true,
            ),
          ),
        ],
      ),
      WidgetbookFolder(
        name: 'Notes Screens',
        children: [
          _screen(
            'NotebookScreen',
            (context) => _preview(const NotebookPage(), notes: true),
          ),
          _screen(
            'FolderScreen',
            (context) => _preview(const FolderList(folderId: 1), notes: true),
          ),
          _screen(
            'CreateNoteScreen',
            (context) =>
                _preview(const AddTaskScreen(folderId: 1), notes: true),
          ),
          _screen(
            'EditNoteScreen',
            (context) => _preview(
              AddTaskScreen(note: ScreenSampleData.notes.first),
              notes: true,
            ),
          ),
          _screen(
            'NoteDetailsScreen',
            (context) => _preview(
              NoteDetailsPage(
                noteId: ScreenSampleData.notes.first.id,
                initialTask: ScreenSampleData.notes.first,
              ),
              notes: true,
            ),
          ),
        ],
      ),
      WidgetbookFolder(
        name: 'Shop Screens',
        children: [
          _screen(
            'ShopScreen',
            (context) => _preview(const ShopPage(), shop: true),
          ),
          _screen(
            'ProductDetailsScreen',
            (context) => _preview(
              ProductDetailsScreen(
                product: WidgetbookSampleData.products.first,
              ),
              shop: true,
            ),
          ),
          _screen(
            'CartScreen',
            (context) => _preview(const CartScreen(), shop: true),
          ),
        ],
      ),
      WidgetbookFolder(
        name: 'Social Screens',
        children: [
          _screen('SocialScreen', (context) => _preview(const SocialPage())),
        ],
      ),
      WidgetbookFolder(
        name: 'Settings Screens',
        children: [
          _screen(
            'SettingsScreen',
            (context) => _preview(const SettingsPage(), auth: true),
          ),
          _screen('ProfileScreen', (context) => _preview(const ProfilePage())),
          _screen(
            'AppearanceScreen',
            (context) => _preview(
              const AppearancePage(),
              preferences: preferences,
              appearance: true,
              navigation: true,
            ),
          ),
          _screen(
            'AppStoreScreen',
            (context) => _preview(const AppStoreScreen()),
          ),
          _screen(
            'AppDetailsScreen',
            (context) => _preview(
              AppDetailsPage(
                name: storeApps.first.name,
                icon: storeApps.first.icon,
                about: storeApps.first.about,
              ),
            ),
          ),
          _screen('AboutScreen', (context) => _preview(const AboutMiloPage())),
          _screen('LicensesScreen', (context) => _preview(const LicensePage())),
        ],
      ),
      WidgetbookFolder(
        name: 'System Screens',
        children: [
          _screen(
            'NotFoundScreen',
            (context) => _preview(const Error404Screen()),
          ),
          _screen(
            'MissingResourceScreen',
            (context) => _preview(
              const MissingResourceScreen(
                title: 'Note',
                message: 'This sample note could not be found.',
                actionLabel: 'Back to notes',
                fallbackRoute: '/notebook',
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

WidgetbookComponent _screen(String name, WidgetBuilder builder) {
  return WidgetbookComponent(
    name: name,
    useCases: [WidgetbookUseCase(name: 'Sample Data', builder: builder)],
  );
}

Widget _preview(
  Widget screen, {
  bool auth = false,
  bool chat = false,
  bool navigation = false,
  bool notes = false,
  bool appearance = false,
  bool shop = false,
  bool word = false,
  PreferencesService? preferences,
}) {
  Widget child = screen;
  if (auth) {
    child = BlocProvider<AuthCubit>(
      create: (_) =>
          AuthCubit(BetterAuthClient(Dio(), baseUrl: 'http://localhost')),
      child: child,
    );
  }
  if (chat) {
    child = BlocProvider<ChatCubit>(create: (_) => ChatCubit(), child: child);
  }
  if (navigation) {
    child = BlocProvider<NavigationCubit>(
      create: (_) => NavigationCubit(preferences!),
      child: child,
    );
  }
  if (notes) {
    child = BlocProvider<TaskCubit>(
      create: (_) => TaskCubit(taskService: PreviewTaskService()),
      child: child,
    );
  }
  if (appearance) {
    child = BlocProvider<ThemeCubit>(
      create: (_) => ThemeCubit(preferences!),
      child: child,
    );
  }
  if (shop) {
    child = BlocProvider<ShopCubit>(
      create: (_) => ShopCubit()
        ..setQuantity(1, 2)
        ..setQuantity(2, 1)
        ..toggleWishlist(2),
      child: child,
    );
  }
  if (word) {
    child = BlocProvider<WordCubit>(
      create: (_) => WordCubit(
        repository: PreviewWordRepository(PreviewWordScenario.loaded),
      ),
      child: child,
    );
  }

  return MobileScreenCanvas(child: child);
}

/// Hosts a screen in its own Material app so localization-dependent widgets
/// such as dialogs, menus, and license pages work in Widgetbook previews.
class MobileScreenCanvas extends StatelessWidget {
  const MobileScreenCanvas({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: Theme.of(context),
      home: child,
    );
  }
}
