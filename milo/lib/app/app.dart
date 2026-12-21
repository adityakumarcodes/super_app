import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/app/routes.dart';
import 'package:milo/features/settings/cubit/theme_cubit.dart';

/// Root widget configuring Material 3 theming and [GoRouter].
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

/// Fallback page shown when a parameterized route receives an invalid ID or
/// missing resource.
class MissingResourceScreen extends StatelessWidget {
  const MissingResourceScreen({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel = 'Back to home',
    this.fallbackRoute = AppRoutes.home,
  });

  final String title;
  final String message;
  final String actionLabel;
  final String fallbackRoute;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go(fallbackRoute),
                child: Text(actionLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
