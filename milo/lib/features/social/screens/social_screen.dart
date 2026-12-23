import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:milo/shared/widgets/my_app_bar.dart';

class SocialPage extends StatelessWidget {
  const SocialPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MyAppBar(title: Text('Social')),
      floatingActionButton: FloatingActionButton(
        child: const Icon(LucideIcons.squarePen),
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post will be available soon.')),
        ),
      ),
      body: const Center(child: Text('Social')),
    );
  }
}
