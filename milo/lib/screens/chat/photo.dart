import 'package:material_ui/material_ui.dart';

class ProfilePhotoViewer extends StatelessWidget {
  final String imageURL;
  final String name;
  final String heroTag;

  const ProfilePhotoViewer({
    super.key,
    required this.imageURL,
    required this.name,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(name),
      ),
      body: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Center(
          child: Hero(
            tag: heroTag,
            child: Image.asset(
              imageURL,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.person, size: 120, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
