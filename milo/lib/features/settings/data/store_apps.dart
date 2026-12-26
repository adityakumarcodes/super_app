import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Metadata for an app listed in the Milo App Store.
class StoreApp {
  const StoreApp({required this.name, required this.icon, required this.about});

  final String name;
  final IconData icon;
  final String about;
}

const List<StoreApp> storeApps = [
  StoreApp(
    name: 'Notes',
    icon: LucideIcons.bookOpen,
    about: 'Capture your thoughts and ideas.',
  ),
  StoreApp(
    name: 'Chat',
    icon: LucideIcons.messageCircleMore,
    about: 'Stay connected with your team.',
  ),
  StoreApp(
    name: 'Adi',
    icon: LucideIcons.astroid,
    about: 'Your AI companion for everything.',
  ),
  StoreApp(
    name: 'Cal',
    icon: LucideIcons.infinity,
    about: 'A calculator for everyday math.',
  ),
  StoreApp(
    name: 'Social',
    icon: LucideIcons.pyramid,
    about: 'Connect, share, and discover.',
  ),
  StoreApp(
    name: 'Shop',
    icon: LucideIcons.store,
    about: 'Bring your business online.',
  ),
  StoreApp(
    name: 'Pay',
    icon: LucideIcons.wallet,
    about: 'Send money and manage payments.',
  ),
  StoreApp(
    name: 'Browse',
    icon: LucideIcons.globe,
    about: 'Discover websites and explore the web.',
  ),
  StoreApp(
    name: 'Maps',
    icon: LucideIcons.map,
    about: 'Explore places and find your way.',
  ),
];

StoreApp? findStoreApp(String name) {
  for (final app in storeApps) {
    if (app.name == name) return app;
  }
  return null;
}
