/// Typed route paths and builders for Milo's [GoRouter] configuration.
abstract final class AppRoutes {
  static const authLoading = '/auth-loading';
  static const login = '/login';

  static const home = '/';
  static const notebook = '/notebook';
  static const chat = '/chat';
  static const shop = '/shop';
  static const social = '/social';

  static const addTaskPath = '/notebook/addTask';
  static String folder(int id) => '/notebook/folder/$id';
  static String noteDetails(int id) => '/notebook/note/$id';
  static String noteEdit(int id) => '/notebook/note/$id/edit';
  static String addTask({int? folderId}) =>
      folderId == null ? addTaskPath : '$addTaskPath?folderId=$folderId';

  static const chatDetails = '/chat/details';
  static const chatNew = '/chat/new';
  static String chatInfo(String id) => '/chat/info/${Uri.encodeComponent(id)}';

  static String shopProduct(int id) => '/shop/product/$id';
  static const shopCart = '/shop/cart';

  static const calendar = '/calendar';

  static const settings = '/settings';
  static const settingsProfile = '/settings/profile';
  static const settingsAppearance = '/settings/appearance';
  static const settingsStore = '/settings/store';
  static String settingsStoreApp(String name) =>
      '/settings/store/${Uri.encodeComponent(name)}';
  static const settingsAbout = '/settings/about';
  static const settingsLicenses = '/settings/about/licenses';
}
