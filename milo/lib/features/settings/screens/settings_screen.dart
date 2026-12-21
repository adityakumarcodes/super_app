import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/features/auth/cubit/auth_cubit.dart';
import 'package:milo/features/settings/screens/about_screen.dart';
import 'package:milo/features/settings/screens/store_screen.dart';
import 'package:milo/features/settings/screens/appearance_screen.dart';
import 'package:milo/features/settings/screens/profile_screen.dart';
import 'package:milo/features/settings/widgets/settings_tile.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: false,
        shape: const Border(bottom: BorderSide(color: Colors.black, width: 2)),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                SettingsTile(
                  icon: Icons.person_outline,
                  title: 'Profile',
                  subtitle: 'Manage your personal info',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProfilePage(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SettingsTile(
                  icon: Icons.palette_outlined,
                  title: 'Appearance',
                  subtitle: 'Customize your experience',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AppearancePage(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SettingsTile(
                  icon: Icons.storefront_outlined,
                  title: 'App Store',
                  subtitle: 'Explore new apps',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AppStoreScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SettingsTile(
                  icon: Icons.info_outline,
                  title: 'About',
                  subtitle: 'App info & credits',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AboutMiloPage(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: BlocBuilder<AuthCubit, AuthState>(
                builder: (buttonContext, auth) => ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  tileColor: Theme.of(context).colorScheme.primaryContainer,
                  title: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (auth.isLoading)
                          const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          const Icon(Icons.logout),
                        const SizedBox(width: 8),
                        Text(auth.isLoading ? 'Signing Out...' : 'Sign Out'),
                      ],
                    ),
                  ),
                  onTap: auth.isLoading
                      ? null
                      : () async {
                          final authCubit = buttonContext.read<AuthCubit>();
                          if (await authCubit.signOut()) return;
                          if (!buttonContext.mounted) return;

                          ScaffoldMessenger.of(buttonContext).showSnackBar(
                            SnackBar(
                              content: Text(
                                authCubit.state.error ?? 'Could not sign out.',
                              ),
                            ),
                          );
                        },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
