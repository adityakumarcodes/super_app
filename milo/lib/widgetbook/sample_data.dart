import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/core/errors/app_failure.dart';
import 'package:milo/features/chat/data/chat_models.dart';
import 'package:milo/features/home/data/word_entry.dart';
import 'package:milo/features/home/data/word_repository.dart';
import 'package:milo/features/shop/screens/shop_screen.dart';
import 'package:milo/shared/widgets/icon_tile.dart';

/// Sample data and lightweight repository doubles used across Widgetbook stories.
abstract final class WidgetbookSampleData {
  static const List<WordEntry> words = [
    WordEntry(
      word: 'Serendipity',
      meaning: 'Finding something valuable or delightful when not looking for it.',
    ),
    WordEntry(
      word: 'Ephemeral',
      meaning: 'Lasting for a very short time, like morning mist over hills.',
    ),
    WordEntry(
      word: 'Luminous',
      meaning: 'Full of or shedding steady, gentle light.',
    ),
  ];

  static const List<CategoryItem> categories = [
    CategoryItem(
      icon: LucideIcons.bookOpen,
      text: 'Notes',
      route: '/notebook',
    ),
    CategoryItem(
      icon: LucideIcons.messageCircleMore,
      text: 'Chat',
      route: '/chat',
    ),
    CategoryItem(
      icon: LucideIcons.store,
      text: 'Shop',
      route: '/shop',
    ),
    CategoryItem(
      icon: LucideIcons.calendarDays,
      text: 'Weekly Planner & Schedule',
      route: '/calendar',
    ),
  ];

  static const List<ChatUsers> chatUsers = [
    ChatUsers(
      id: 'u1',
      name: 'Maya Lin',
      location: 'San Francisco, US',
      messageText: 'Pushed the updated Material 3 tokens for review.',
      imageURL:
          'https://uxcwdevepphcndtpmdqn.supabase.co/storage/v1/object/public/superapp/profiles/userImage1.png',
      time: 'Now',
      role: 'Design Lead',
      presence: Presence.online,
    ),
    ChatUsers(
      id: 'u2',
      name: 'Aarav Mehta',
      location: 'Bengaluru, IN',
      messageText: 'Can you verify the OTP flow on web?',
      imageURL:
          'https://uxcwdevepphcndtpmdqn.supabase.co/storage/v1/object/public/superapp/profiles/userImage2.png',
      time: '14m',
      role: 'Backend Engineer',
      presence: Presence.away,
    ),
    ChatUsers(
      id: 'u3',
      name: 'Elena Rostova',
      location: 'Berlin, DE',
      messageText: 'Notes editor blocks look crisp in dark mode.',
      imageURL: '',
      time: 'Yesterday',
      role: 'Mobile Engineer',
      presence: Presence.offline,
    ),
  ];

  static final ChatMessage sampleMessage = ChatMessage(
    id: 'msg-1',
    conversationId: 'conv-1',
    senderId: 'u1',
    messageContent: 'Let us ship the component catalog before Friday!',
    messageType: 'receiver',
    status: MessageStatus.read,
    reactions: const {
      ReactionKind.like: ['me', 'u2'],
      ReactionKind.ship: ['me'],
    },
  );

  static const List<ShopProduct> products = [
    ShopProduct(
      id: 1,
      name: 'Organic Heirloom Tomatoes',
      price: 120,
      image:
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQF98Mn7lZ4k6tiAKFtFgwSwIbE8EmNWRzz3GBoSgoKzg&s=10',
      category: 'Grocery',
      weight: '500g',
      description:
          'Juicy heirloom tomatoes with vibrant colors and rich flavor.',
    ),
    ShopProduct(
      id: 2,
      name: 'Fresh Cauliflower (Farm Picked)',
      price: 60,
      image:
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRhfsCEXWyMGbToNeedikewZCwoihZcU3MTnI8kcUALUg&s=10',
      category: 'Grocery',
      weight: '1 piece',
      description: 'Crisp cauliflower ideal for roasting and everyday meals.',
    ),
  ];

  static const List<Map<String, dynamic>> editorBlocks = [
    {
      'type': 'header',
      'data': {'text': 'Q4 Super App Architecture', 'level': 2},
    },
    {
      'type': 'paragraph',
      'data': {
        'text':
            'Milo shares Material 3 theme tokens across Home, Notes, Chat, and Shop while keeping each feature modular.',
      },
    },
    {
      'type': 'callout',
      'data': {
        'text':
            'Tip: Toggle Light and Dark themes in the Widgetbook toolbar to verify surface contrast.',
      },
    },
    {
      'type': 'list',
      'data': {
        'style': 'checklist',
        'items': [
          {
            'content': 'Reuse AppTheme across app and Widgetbook',
            'meta': {'checked': true},
            'items': [],
          },
          {
            'content': 'Audit all interactive states with knobs',
            'meta': {'checked': false},
            'items': [
              {
                'content': 'Verify dark mode surface contrast',
                'meta': {'checked': true},
                'items': [],
              },
            ],
          },
        ],
      },
    },
    {
      'type': 'list',
      'data': {
        'style': 'ordered',
        'items': [
          {
            'content': 'Define reusable tokens in core/theme',
            'items': [
              {'content': 'Seed colors & typography', 'items': []},
            ],
          },
          {'content': 'Catalog components by category', 'items': []},
        ],
      },
    },
    {'type': 'delimiter', 'data': <String, dynamic>{}},
    {
      'type': 'image',
      'data': {
        'file': {
          'url':
              'https://images.unsplash.com/photo-1536147116438-62679a5e01f2?auto=format&fit=crop&q=50&w=600',
        },
        'caption': 'Morning mist over the valley',
      },
    },
    {
      'type': 'embed',
      'data': {'service': 'figma', 'embed': 'https://figma.com/file/example'},
    },
  ];

  static const Map<String, IconData> iconOptions = {
    'Sparkles': LucideIcons.sparkles,
    'Plus': LucideIcons.plus,
    'Send': LucideIcons.send,
    'Search': LucideIcons.search,
    'Settings': LucideIcons.settings,
    'Book': LucideIcons.bookOpen,
    'Chat': LucideIcons.messageCircleMore,
    'Store': LucideIcons.store,
    'Camera': LucideIcons.camera,
    'Mic': LucideIcons.mic,
  };
}

enum PreviewWordScenario { loaded, loading, error, empty }

/// Non-network [WordRepository] implementation for Widgetbook previews.
class PreviewWordRepository implements WordRepository {
  PreviewWordRepository(this.scenario);

  final PreviewWordScenario scenario;

  @override
  Future<List<WordEntry>> fetchWords() async {
    switch (scenario) {
      case PreviewWordScenario.loaded:
        return WidgetbookSampleData.words;
      case PreviewWordScenario.loading:
        return Completer<List<WordEntry>>().future;
      case PreviewWordScenario.error:
        throw const AppFailure('Unable to reach backend in preview mode.');
      case PreviewWordScenario.empty:
        return const [];
    }
  }
}

/// Helper to surface snackbar feedback inside Widgetbook use cases.
void showWidgetbookFeedback(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Provides a [ScaffoldMessenger] without wrapping every use case in a full
/// [Scaffold] when testing buttons, dialogs, and sheets.
class StoryCanvas extends StatelessWidget {
  const StoryCanvas({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: padding ?? const EdgeInsets.all(20),
        child: Center(child: child),
      ),
    );
  }
}
