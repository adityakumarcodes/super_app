import 'package:material_ui/material_ui.dart';

class TrashPage extends StatelessWidget {
  const TrashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trash')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Deleted items are not available yet.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
