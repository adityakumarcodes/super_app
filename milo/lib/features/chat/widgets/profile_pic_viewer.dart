import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:milo/features/chat/data/chat_models.dart';
import 'package:milo/shared/widgets/profile_image.dart';

void showProfilePreview(BuildContext context, ChatUsers user) {
  final heroTag = 'chat-profile-${user.imageURL}';
  Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) =>
          ChatProfilePhotoViewer(user: user, heroTag: heroTag),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

class ChatProfilePhotoViewer extends StatelessWidget {
  final ChatUsers user;
  final String heroTag;

  const ChatProfilePhotoViewer({
    super.key,
    required this.user,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final imageSize = (MediaQuery.sizeOf(context).width - 64).clamp(0.0, 320.0);

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: ColoredBox(color: Colors.black.withValues(alpha: 0.12)),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Hero(
                  tag: heroTag,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: ProfileImage(
                      url: user.imageURL,
                      width: imageSize,
                      height: imageSize,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
