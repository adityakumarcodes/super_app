import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/app/routes.dart';
import 'package:milo/features/chat/cubit/chat_cubit.dart';
import 'package:milo/features/chat/data/chat_models.dart';
import 'package:milo/features/chat/screens/chat_details_screen.dart';
import 'package:milo/features/chat/widgets/new_group_sheet.dart';
import 'package:milo/shared/widgets/my_app_bar.dart';
import 'package:milo/shared/widgets/profile_image.dart';
import 'package:milo/shared/widgets/super_fab.dart';

const double _twoPaneBreakpoint = 720;

/// Conversation list with Material 3 Expressive filters, active-now presence
/// strip, message search with highlighted hits, and adaptive two-pane layout.
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _twoPaneBreakpoint;
        final listPane = _buildListScaffold(context, isWide: isWide);
        if (!isWide) return listPane;

        return Row(
          children: [
            SizedBox(width: 360, child: listPane),
            VerticalDivider(
              width: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            const Expanded(child: ChatDetails(embedded: true)),
          ],
        );
      },
    );
  }

  Widget _buildListScaffold(BuildContext context, {required bool isWide}) {
    return Scaffold(
      appBar: const MyAppBar(title: 'Chat'),
      body: BlocBuilder<ChatCubit, ChatState>(
        builder: (context, state) {
          final cubit = context.read<ChatCubit>();
          final conversations = state.filteredConversations;
          final searchHits = state.messageSearchHits;
          final activeUsers = state.activeUsers;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: cubit.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Search chats & messages',
                      prefixIcon: const Icon(LucideIcons.search, size: 20),
                      suffixIcon: state.searchQuery.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(LucideIcons.x, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                cubit.setSearchQuery('');
                              },
                            ),
                      filled: true,
                      fillColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
              if (activeUsers.isNotEmpty && state.searchQuery.isEmpty)
                SliverToBoxAdapter(
                  child: _ActiveNowStrip(
                    users: activeUsers,
                    onUserTap: (user) {
                      cubit.openOrCreateDirectChat(user);
                      if (!isWide) context.push(AppRoutes.chatDetails);
                    },
                  ),
                ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      for (final filter in ChatFilter.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(filter.label),
                            selected: state.filter == filter,
                            onSelected: (_) => cubit.setFilter(filter),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (conversations.isEmpty && searchHits.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text('No conversations match.')),
                )
              else ...[
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final conv = conversations[index];
                    return _ConversationTile(
                      key: ValueKey(conv.id),
                      state: state,
                      conversation: conv,
                      selected:
                          isWide && state.selectedConversationId == conv.id,
                      onTap: () {
                        cubit.selectConversation(conv.id);
                        if (!isWide) context.push(AppRoutes.chatDetails);
                      },
                      onAvatarTap: (user) => _showProfilePreview(context, user),
                    );
                  }, childCount: conversations.length),
                ),
                if (searchHits.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                      child: Text(
                        'Messages',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final hit = searchHits[index];
                      return _MessageHitTile(
                        title: state.conversationTitle(hit.conversation),
                        text: hit.message.messageContent,
                        query: state.searchQuery,
                        time: _formatTime(hit.message.sentAt),
                        onTap: () {
                          cubit.selectConversation(hit.conversation.id);
                          if (!isWide) context.push(AppRoutes.chatDetails);
                        },
                      );
                    }, childCount: searchHits.length),
                  ),
                ],
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 88)),
            ],
          );
        },
      ),
      floatingActionButton: SuperFab(
        expandIcon: const Icon(LucideIcons.messagesCircle),
        collapseIcon: const Icon(LucideIcons.x),
        actions: [
          FabAction(
            icon: const Icon(LucideIcons.calendarDays),
            label: 'Calendar',
            onPressed: () => context.push(AppRoutes.calendar),
          ),
          FabAction(
            icon: const Icon(LucideIcons.users),
            label: 'Create Group',
            onPressed: () => _createGroup(context, isWide: isWide),
          ),
          FabAction(
            icon: const Icon(LucideIcons.video),
            label: 'Schedule Meet',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Meet scheduling coming soon.')),
            ),
          ),
          FabAction(
            icon: const Icon(LucideIcons.messageSquarePlus),
            label: 'New Chat',
            onPressed: () => context.push(AppRoutes.chatNew),
          ),
        ],
      ),
    );
  }

  Future<void> _createGroup(
    BuildContext context, {
    required bool isWide,
  }) async {
    final cubit = context.read<ChatCubit>();
    final users = cubit.state.usersById.values
        .where((u) => u.id != cubit.state.currentUserId)
        .toList();
    final result = await showNewGroupSheet(context, availableUsers: users);
    if (result == null || !context.mounted) return;
    cubit.createGroup(title: result.title, memberIds: result.memberIds);
    if (!isWide) context.push(AppRoutes.chatDetails);
  }
}

class _ActiveNowStrip extends StatelessWidget {
  const _ActiveNowStrip({required this.users, required this.onUserTap});

  final List<ChatUsers> users;
  final ValueChanged<ChatUsers> onUserTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: users.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final user = users[index];
          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => onUserTap(user),
            child: SizedBox(
              width: 58,
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ClipOval(
                        child: user.imageURL.isNotEmpty
                            ? ProfileImage(
                                url: user.imageURL,
                                width: 48,
                                height: 48,
                              )
                            : CircleAvatar(
                                radius: 24,
                                child: Text(user.initials),
                              ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 13,
                          height: 13,
                          decoration: BoxDecoration(
                            color: user.presence == Presence.online
                                ? Colors.green
                                : Colors.amber,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Theme.of(context).scaffoldBackgroundColor,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.name.split(' ').first,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({
    super.key,
    required this.state,
    required this.conversation,
    required this.selected,
    required this.onTap,
    required this.onAvatarTap,
  });

  final ChatState state;
  final ChatConversation conversation;
  final bool selected;
  final VoidCallback onTap;
  final ValueChanged<ChatUsers> onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final title = state.conversationTitle(conversation);
    final peer = state.peerFor(conversation);
    final last = conversation.lastMessage;
    final draft = state.drafts[conversation.id];
    final subtitleText = (draft != null && draft.trim().isNotEmpty)
        ? 'Draft: ${draft.trim()}'
        : (last?.messageContent ?? 'No messages yet');

    return ListTile(
      onTap: onTap,
      tileColor: selected ? colorScheme.primaryContainer : Colors.transparent,
      leading: _buildLeading(context, peer),
      title: Row(
        children: [
          if (conversation.isPinned) ...[
            Icon(LucideIcons.pin, size: 14, color: colorScheme.primary),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: conversation.unreadCount > 0
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
          ),
          if (conversation.isMuted)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Icon(
                LucideIcons.bellOff,
                size: 14,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
      subtitle: Text(
        subtitleText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: draft != null && draft.trim().isNotEmpty
            ? TextStyle(color: colorScheme.primary)
            : null,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            _formatTime(conversation.updatedAt),
            style: Theme.of(context).textTheme.labelSmall,
          ),
          if (conversation.unreadCount > 0) ...[
            const SizedBox(height: 4),
            Badge.count(
              count: conversation.unreadCount,
              backgroundColor: conversation.isMuted
                  ? colorScheme.outlineVariant
                  : colorScheme.primary,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLeading(BuildContext context, ChatUsers? peer) {
    final colorScheme = Theme.of(context).colorScheme;
    if (conversation.isGroup) {
      return M3EShapeContainer.pill(
        width: 52,
        height: 52,
        color: colorScheme.secondaryContainer,
        child: Icon(LucideIcons.users, color: colorScheme.onSecondaryContainer),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: peer == null || peer.imageURL.isEmpty
              ? null
              : () => onAvatarTap(peer),
          child: peer == null || peer.imageURL.isEmpty
              ? CircleAvatar(radius: 26, child: Text(peer?.initials ?? '?'))
              : Hero(
                  tag: 'chat-profile-${peer.imageURL}',
                  child: ClipOval(
                    child: ProfileImage(
                      url: peer.imageURL,
                      width: 52,
                      height: 52,
                    ),
                  ),
                ),
        ),
        if (peer != null && peer.presence != Presence.offline)
          Positioned(
            bottom: 1,
            right: 1,
            child: Container(
              height: 14,
              width: 14,
              decoration: BoxDecoration(
                color: peer.presence == Presence.online
                    ? Colors.green
                    : Colors.amber,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MessageHitTile extends StatelessWidget {
  const _MessageHitTile({
    required this.title,
    required this.text,
    required this.query,
    required this.time,
    required this.onTap,
  });

  final String title;
  final String text;
  final String query;
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final lowerText = text.toLowerCase();
    final lowerQuery = query.trim().toLowerCase();
    final matchIndex = lowerQuery.isEmpty ? -1 : lowerText.indexOf(lowerQuery);

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: colorScheme.surfaceContainerHigh,
        child: const Icon(LucideIcons.messageSquare, size: 18),
      ),
      title: Text(title),
      subtitle: matchIndex < 0
          ? Text(text, maxLines: 1, overflow: TextOverflow.ellipsis)
          : RichText(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colorScheme.onSurfaceVariant),
                children: [
                  TextSpan(text: text.substring(0, matchIndex)),
                  TextSpan(
                    text: text.substring(
                      matchIndex,
                      matchIndex + lowerQuery.length,
                    ),
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: text.substring(matchIndex + lowerQuery.length),
                  ),
                ],
              ),
            ),
      trailing: Text(time, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

String _formatTime(DateTime time) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(time.year, time.month, time.day);
  final diff = today.difference(target).inDays;
  if (diff == 0) return DateFormat.Hm().format(time);
  if (diff == 1) return 'Yesterday';
  return DateFormat('d MMM').format(time);
}

void _showProfilePreview(BuildContext context, ChatUsers user) {
  final heroTag = 'chat-profile-${user.imageURL}';
  Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) =>
          _ChatProfilePhotoViewer(user: user, heroTag: heroTag),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

class _ChatProfilePhotoViewer extends StatelessWidget {
  final ChatUsers user;
  final String heroTag;

  const _ChatProfilePhotoViewer({required this.user, required this.heroTag});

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
