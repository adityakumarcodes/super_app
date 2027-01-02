import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/app/routes.dart';
import 'package:milo/features/auth/cubit/auth_cubit.dart';
import 'package:milo/features/settings/widgets/settings_tile.dart';
import 'package:url_launcher/url_launcher.dart';

const _projectGitHubUrl = 'https://github.com/adityakumarcodes/super_app';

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
                  onTap: () => context.push(AppRoutes.settingsProfile),
                ),
                const SizedBox(height: 16),
                SettingsTile(
                  icon: Icons.palette_outlined,
                  title: 'Appearance',
                  subtitle: 'Customize your experience',
                  onTap: () => context.push(AppRoutes.settingsAppearance),
                ),
                const SizedBox(height: 16),
                SettingsTile(
                  icon: LucideIcons.layoutGrid,
                  title: 'App Store',
                  subtitle: 'Explore new apps',
                  onTap: () => context.push(AppRoutes.settingsStore),
                ),
                const SizedBox(height: 16),
                SettingsTile(
                  icon: LucideIcons.link,
                  title: 'GitHub URL',
                  subtitle: 'adityakumarcodes/super_app',
                  onTap: () async {
                    try {
                      await launchUrl(
                        Uri.parse(_projectGitHubUrl),
                        mode: LaunchMode.externalApplication,
                      );
                    } on PlatformException catch (error) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            error.message ?? 'Could not open the project page.',
                          ),
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: 16),
                SettingsTile(
                  icon: Icons.description_outlined,
                  title: 'Licenses',
                  subtitle: 'Open-source software licenses',
                  onTap: () => context.push(AppRoutes.settingsLicenses),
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
