import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/features/auth/widgets/otp_field.dart';
import 'package:milo/features/chat/data/chat_models.dart';
import 'package:milo/features/chat/widgets/chat_input_bar.dart';
import 'package:milo/features/chat/widgets/chat_message_bubble.dart';
import 'package:milo/features/chat/widgets/circular_icon_button.dart';
import 'package:milo/features/chat/widgets/message_actions_sheet.dart';
import 'package:milo/features/chat/widgets/new_group_sheet.dart';
import 'package:milo/features/chat/widgets/profile_pic_viewer.dart';
import 'package:milo/features/home/cubit/word_cubit.dart';
import 'package:milo/features/home/widgets/word_of_the_day.dart';
import 'package:milo/features/notes/widgets/blocks/callout.dart';
import 'package:milo/features/notes/widgets/blocks/checklist.dart';
import 'package:milo/features/notes/widgets/blocks/delimiter.dart';
import 'package:milo/features/notes/widgets/blocks/header.dart';
import 'package:milo/features/notes/widgets/blocks/list.dart';
import 'package:milo/features/notes/widgets/blocks/paragraph.dart';
import 'package:milo/features/notes/widgets/blocks/unsupported.dart';
import 'package:milo/features/notes/widgets/new_folder_dialog.dart';
import 'package:milo/features/notes/widgets/note_format_bar.dart';
import 'package:milo/features/notes/widgets/uibuilder.dart';
import 'package:milo/features/settings/widgets/logo_shape.dart';
import 'package:milo/features/settings/widgets/settings_tile.dart';
import 'package:milo/features/shop/screens/shop_screen.dart';
import 'package:milo/core/storage/preferences_service.dart';
import 'package:milo_widgetbook/categories/screens_folder.dart';
import 'package:milo_widgetbook/sample_data.dart';
import 'package:widgetbook/widgetbook.dart';

WidgetbookFolder buildFeaturesFolder({
  required PreferencesService preferences,
}) {
  return WidgetbookFolder(
    name: 'Features',
    children: [
      buildScreensFolder(preferences),
      _buildAuthFeature(),
      _buildHomeFeature(),
      _buildChatFeature(),
      _buildNotesFeature(),
      _buildShopFeature(),
      _buildSettingsFeature(),
    ],
  );
}

WidgetbookFolder _buildAuthFeature() {
  return WidgetbookFolder(
    name: 'Auth',
    children: [
      WidgetbookComponent(
        name: 'OtpScreen',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive 6-Digit Entry',
            builder: (context) {
              final errorText = context.knobs.stringOrNull(
                label: 'Error Text',
                initialValue: null,
              );
              return StoryCanvas(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: _OtpPreview(errorText: errorText),
                ),
              );
            },
          ),
          WidgetbookUseCase(
            name: 'Prefilled & Error State',
            builder: (context) => StoryCanvas(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: const _OtpPreview(
                  initialCode: '482910',
                  errorText:
                      'That verification code has expired. Request a new one.',
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

WidgetbookFolder _buildHomeFeature() {
  return WidgetbookFolder(
    name: 'Home',
    children: [
      WidgetbookComponent(
        name: 'WordOfTheDay',
        useCases: [
          WidgetbookUseCase(
            name: 'Loaded (Tap to Cycle)',
            builder: (context) => _wordScenario(PreviewWordScenario.loaded),
          ),
          WidgetbookUseCase(
            name: 'Loading State',
            builder: (context) => _wordScenario(PreviewWordScenario.loading),
          ),
          WidgetbookUseCase(
            name: 'Error State',
            builder: (context) => _wordScenario(PreviewWordScenario.error),
          ),
          WidgetbookUseCase(
            name: 'Empty State',
            builder: (context) => _wordScenario(PreviewWordScenario.empty),
          ),
        ],
      ),
    ],
  );
}

WidgetbookFolder _buildChatFeature() {
  return WidgetbookFolder(
    name: 'Chat',
    children: [
      WidgetbookComponent(
        name: 'CircularIconButton',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive & Configurable',
            builder: (context) {
              final label = context.knobs.string(
                label: 'Label',
                initialValue: 'Mute',
              );
              final enabled = context.knobs.boolean(
                label: 'Enabled',
                initialValue: true,
              );
              final iconName = context.knobs.object.dropdown<String>(
                label: 'Icon',
                options: WidgetbookSampleData.iconOptions.keys.toList(),
                initialOption: 'Mic',
              );
              return StoryCanvas(
                child: CircularIconButton(
                  label: label,
                  icon: WidgetbookSampleData.iconOptions[iconName]!,
                  onPress: enabled
                      ? () => showWidgetbookFeedback(context, '$label tapped')
                      : null,
                ),
              );
            },
          ),
          WidgetbookUseCase(
            name: 'Action Strip Example',
            builder: (context) => StoryCanvas(
              child: Wrap(
                spacing: 20,
                runSpacing: 16,
                children: [
                  CircularIconButton(
                    label: 'Audio',
                    icon: LucideIcons.phone,
                    onPress: () => showWidgetbookFeedback(context, 'Audio'),
                  ),
                  CircularIconButton(
                    label: 'Video',
                    icon: LucideIcons.video,
                    onPress: () => showWidgetbookFeedback(context, 'Video'),
                  ),
                  CircularIconButton(
                    label: 'Search',
                    icon: LucideIcons.search,
                    onPress: () => showWidgetbookFeedback(context, 'Search'),
                  ),
                  const CircularIconButton(
                    label: 'Disabled',
                    icon: LucideIcons.ban,
                    onPress: null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ChatInputBar',
        useCases: [
          WidgetbookUseCase(
            name: 'Live Composer (Mic / Send)',
            builder: (context) => StoryCanvas(
              padding: EdgeInsets.zero,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: const _ChatInputPreview(),
              ),
            ),
          ),
          WidgetbookUseCase(
            name: 'Forced Send vs Voice Toggle',
            builder: (context) {
              final canSend = context.knobs.boolean(
                label: 'Can Send',
                initialValue: true,
              );
              return StoryCanvas(
                padding: EdgeInsets.zero,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: _ChatInputPreview(forcedCanSend: canSend),
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ChatMessageBubble',
        useCases: [
          WidgetbookUseCase(
            name: 'Configurable Message Bubble',
            builder: (context) {
              final message = context.knobs.string(
                label: 'Message',
                initialValue: 'Theme tokens and dark mode contrast look great across all screens!',
              );
              final isSender = context.knobs.boolean(
                label: 'Is Sender',
                initialValue: true,
              );
              final time = context.knobs.string(
                label: 'Time',
                initialValue: '10:42 AM',
              );
              final senderName = context.knobs.stringOrNull(
                label: 'Sender Name (Receiver)',
                initialValue: 'Maya Lin',
              );
              final replyText = context.knobs.stringOrNull(
                label: 'Reply Quote',
                initialValue: 'Did we verify dark theme contrast?',
              );
              final status = context.knobs.object.dropdown<MessageStatus>(
                label: 'Delivery Status',
                options: MessageStatus.values,
                initialOption: MessageStatus.read,
                labelBuilder: (value) => value.name,
              );
              final showReactions = context.knobs.boolean(
                label: 'Show Reactions',
                initialValue: true,
              );

              return StoryCanvas(
                child: _InteractiveBubblePreview(
                  message: message,
                  isSender: isSender,
                  time: time,
                  senderName: senderName,
                  replyAuthor: replyText == null ? null : 'Aarav Mehta',
                  replyText: replyText,
                  status: status,
                  showReactions: showReactions,
                ),
              );
            },
          ),
          WidgetbookUseCase(
            name: 'Failed Send (Tap to Retry)',
            builder: (context) => StoryCanvas(
              child: ChatMessageBubble(
                message: 'Uploading design system assets...',
                isSender: true,
                time: '10:45 AM',
                status: MessageStatus.failed,
                onRetry: () =>
                    showWidgetbookFeedback(context, 'Retrying message send'),
              ),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'MessageActionsSheet',
        useCases: [
          WidgetbookUseCase(
            name: 'Standard Message Actions',
            builder: (context) => StoryCanvas(
              child: FilledButton.icon(
                icon: const Icon(LucideIcons.messageSquareMore),
                label: const Text('Show Message Actions Sheet'),
                onPressed: () => showMessageActionsSheet(
                  context,
                  message: WidgetbookSampleData.sampleMessage,
                  onReact: (kind) =>
                      showWidgetbookFeedback(context, 'Reacted: ${kind.label}'),
                  onReply: () =>
                      showWidgetbookFeedback(context, 'Reply selected'),
                  onDelete: () =>
                      showWidgetbookFeedback(context, 'Delete selected'),
                ),
              ),
            ),
          ),
          WidgetbookUseCase(
            name: 'Failed Message (Includes Retry)',
            builder: (context) => StoryCanvas(
              child: FilledButton.tonalIcon(
                icon: const Icon(LucideIcons.alertCircle),
                label: const Text('Show Failed Message Sheet'),
                onPressed: () => showMessageActionsSheet(
                  context,
                  message: WidgetbookSampleData.sampleMessage.copyWith(
                    status: MessageStatus.failed,
                  ),
                  onReact: (kind) =>
                      showWidgetbookFeedback(context, 'Reacted: ${kind.label}'),
                  onReply: () =>
                      showWidgetbookFeedback(context, 'Reply selected'),
                  onRetry: () =>
                      showWidgetbookFeedback(context, 'Retrying send'),
                  onDelete: () =>
                      showWidgetbookFeedback(context, 'Delete selected'),
                ),
              ),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'NewGroupSheet',
        useCases: [
          WidgetbookUseCase(
            name: 'Create Group Bottom Sheet',
            builder: (context) => StoryCanvas(
              child: FilledButton.icon(
                icon: const Icon(LucideIcons.users),
                label: const Text('Open New Group Sheet'),
                onPressed: () async {
                  final result = await showNewGroupSheet(
                    context,
                    availableUsers: WidgetbookSampleData.chatUsers,
                  );
                  if (!context.mounted) return;
                  showWidgetbookFeedback(
                    context,
                    result == null
                        ? 'Group creation dismissed'
                        : 'Created "${result.title}" with ${result.memberIds.length} member(s)',
                  );
                },
              ),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ChatProfilePhotoViewer',
        useCases: [
          WidgetbookUseCase(
            name: 'Blurred Fullscreen Preview',
            builder: (context) {
              final user = WidgetbookSampleData.chatUsers.first;
              return StoryCanvas(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 360,
                      width: 320,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: ChatProfilePhotoViewer(
                          user: user,
                          heroTag: 'widgetbook-profile-preview',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      icon: const Icon(LucideIcons.maximize2),
                      label: const Text('Launch Fullscreen Route'),
                      onPressed: () => showProfilePreview(context, user),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    ],
  );
}

WidgetbookFolder _buildNotesFeature() {
  return WidgetbookFolder(
    name: 'Notes',
    children: [
      WidgetbookComponent(
        name: 'NoteFormatBar',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive Editor Toolbar',
            builder: (context) => StoryCanvas(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: const _NoteFormatPreview(),
              ),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'FolderDialog',
        useCases: [
          WidgetbookUseCase(
            name: 'New & Rename Folder',
            builder: (context) {
              final existingName = context.knobs.string(
                label: 'Rename Initial Name',
                initialValue: 'Product Specs',
              );
              return StoryCanvas(
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton.icon(
                      icon: const Icon(LucideIcons.folderPlus),
                      label: const Text('Open New Folder Dialog'),
                      onPressed: () async {
                        final name = await showNewFolderDialog(context);
                        if (!context.mounted) return;
                        showWidgetbookFeedback(
                          context,
                          name == null
                              ? 'New folder cancelled'
                              : 'Created folder: "$name"',
                        );
                      },
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(LucideIcons.pencil),
                      label: const Text('Open Rename Dialog'),
                      onPressed: () async {
                        final name = await showRenameFolderDialog(
                          context,
                          existingName,
                        );
                        if (!context.mounted) return;
                        showWidgetbookFeedback(
                          context,
                          name == null
                              ? 'Rename cancelled'
                              : 'Renamed folder to "$name"',
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'UIBuilder (Note Blocks)',
        useCases: [
          WidgetbookUseCase(
            name: 'Full Rich Document',
            builder: (context) => Scaffold(
              backgroundColor: Colors.transparent,
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: const UIBuilder(
                      blocks: WidgetbookSampleData.editorBlocks,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      WidgetbookFolder(
        name: 'Note Block Primitives',
        children: [
          WidgetbookComponent(
            name: 'HeadingWidget',
            useCases: [
              WidgetbookUseCase(
                name: 'Levels 1–6',
                builder: (context) {
                  final text = context.knobs.string(
                    label: 'Text',
                    initialValue: 'Design System Guidelines',
                  );
                  final level = context.knobs.int.slider(
                    label: 'Level',
                    initialValue: 2,
                    min: 1,
                    max: 6,
                  );
                  return StoryCanvas(
                    child: HeadingWidget(text: text, level: level),
                  );
                },
              ),
            ],
          ),
          WidgetbookComponent(
            name: 'ParagraphWidget',
            useCases: [
              WidgetbookUseCase(
                name: 'Body Copy',
                builder: (context) {
                  final text = context.knobs.string(
                    label: 'Text',
                    initialValue: 'Clean typography and generous line height keep long-form notes effortless to scan.',
                  );
                  return StoryCanvas(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: ParagraphWidget(text: text),
                    ),
                  );
                },
              ),
            ],
          ),
          WidgetbookComponent(
            name: 'CalloutWidget',
            useCases: [
              WidgetbookUseCase(
                name: 'Highlighted Callout',
                builder: (context) {
                  final text = context.knobs.string(
                    label: 'Text',
                    initialValue: 'Changes to AppTheme automatically propagate to both Milo and Widgetbook.',
                  );
                  return StoryCanvas(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: CalloutWidget(text: text),
                    ),
                  );
                },
              ),
            ],
          ),
          WidgetbookComponent(
            name: 'ChecklistWidget',
            useCases: [
              WidgetbookUseCase(
                name: 'Nested Interactive Checklist',
                builder: (context) => StoryCanvas(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: ChecklistWidget(
                      items: [
                        {
                          'content': 'Audit reusable widgets',
                          'meta': {'checked': true},
                          'items': <dynamic>[],
                        },
                        {
                          'content': 'Test light & dark themes',
                          'meta': {'checked': false},
                          'items': [
                            {
                              'content': 'Check Material 3 surface contrast',
                              'meta': {'checked': true},
                              'items': <dynamic>[],
                            },
                          ],
                        },
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          WidgetbookComponent(
            name: 'RecursiveListWidget',
            useCases: [
              WidgetbookUseCase(
                name: 'Ordered & Unordered',
                builder: (context) {
                  final ordered = context.knobs.boolean(
                    label: 'Ordered',
                    initialValue: false,
                  );
                  return StoryCanvas(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: RecursiveListWidget(
                        ordered: ordered,
                        items: const [
                          {
                            'content': 'Core theme tokens',
                            'items': [
                              {'content': 'ColorScheme seed', 'items': []},
                              {'content': 'Poppins typography', 'items': []},
                            ],
                          },
                          {
                            'content': 'Modular Widgetbook stories',
                            'items': [],
                          },
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          WidgetbookComponent(
            name: 'DelimiterWidget',
            useCases: [
              WidgetbookUseCase(
                name: 'Section Divider',
                builder: (context) =>
                    const StoryCanvas(child: DelimiterWidget()),
              ),
            ],
          ),
          WidgetbookComponent(
            name: 'ImageWidget',
            useCases: [
              WidgetbookUseCase(
                name: 'With Caption & Radius',
                builder: (context) {
                  final caption = context.knobs.string(
                    label: 'Caption',
                    initialValue: 'Morning fog across the ridge',
                  );
                  final radius = context.knobs.double.slider(
                    label: 'Border Radius',
                    initialValue: 12,
                    min: 0,
                    max: 32,
                  );
                  return StoryCanvas(
                    child: SizedBox(
                      width: 280,
                      child: ImageWidget(
                        imageUrl: 'https://images.unsplash.com/photo-1536147116438-62679a5e01f2?auto=format&fit=crop&q=50&w=600',
                        caption: caption,
                        borderRadius: radius,
                      ),
                    ),
                  );
                },
              ),
              WidgetbookUseCase(
                name: 'Broken / Empty URL',
                builder: (context) => const StoryCanvas(
                  child: SizedBox(
                    width: 240,
                    child: ImageWidget(
                      imageUrl: '',
                      caption: 'Fallback placeholder when image is unavailable',
                    ),
                  ),
                ),
              ),
            ],
          ),
          WidgetbookComponent(
            name: 'UnsupportedBlockWidget',
            useCases: [
              WidgetbookUseCase(
                name: 'Expandable Raw JSON Fallback',
                builder: (context) => StoryCanvas(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: const UnsupportedBlockWidget(
                      type: 'code',
                      data: {'code': 'flutter run -d chrome'},
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

WidgetbookFolder _buildShopFeature() {
  return WidgetbookFolder(
    name: 'Shop',
    children: [
      WidgetbookComponent(
        name: 'ShopProductCard',
        useCases: [
          WidgetbookUseCase(
            name: 'Default & Configurable',
            builder: (context) {
              final sample = WidgetbookSampleData.products.first;
              final name = context.knobs.string(
                label: 'Product Name',
                initialValue: sample.name,
              );
              final price = context.knobs.int.slider(
                label: 'Price (INR)',
                initialValue: sample.price,
                min: 20,
                max: 500,
              );
              final isWishlisted = context.knobs.boolean(
                label: 'Wishlisted',
                initialValue: false,
              );
              return StoryCanvas(
                child: SizedBox(
                  width: 190,
                  height: 270,
                  child: ShopProductCard(
                    product: ShopProduct(
                      id: sample.id,
                      name: name,
                      price: price,
                      image: sample.image,
                      category: sample.category,
                    ),
                    isWishlisted: isWishlisted,
                    onTap: () =>
                        showWidgetbookFeedback(context, 'Opened $name'),
                    onWishlistTap: () =>
                        showWidgetbookFeedback(context, 'Toggled wishlist'),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'QuantityStepper',
        useCases: [
          WidgetbookUseCase(
            name: 'Interactive Counter',
            builder: (context) {
              final initial = context.knobs.int.slider(
                label: 'Initial Quantity',
                initialValue: 1,
                min: 1,
                max: 10,
              );
              return StoryCanvas(
                child: _QuantityStepperPreview(
                  key: ValueKey(initial),
                  initialQuantity: initial,
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ShopEmptyState',
        useCases: [
          WidgetbookUseCase(
            name: 'Search Empty State',
            builder: (context) => const StoryCanvas(
              child: ShopEmptyState(
                icon: LucideIcons.searchX,
                title: 'No products found',
                message: 'Try another category or a different search.',
              ),
            ),
          ),
          WidgetbookUseCase(
            name: 'Wishlist Empty State',
            builder: (context) => const StoryCanvas(
              child: ShopEmptyState(
                icon: LucideIcons.heart,
                message: 'Tap the heart on anything you would like to keep.',
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

WidgetbookFolder _buildSettingsFeature() {
  return WidgetbookFolder(
    name: 'Settings',
    children: [
      WidgetbookComponent(
        name: 'SettingsTile',
        useCases: [
          WidgetbookUseCase(
            name: 'Default & Configurable',
            builder: (context) {
              final title = context.knobs.string(
                label: 'Title',
                initialValue: 'Appearance',
              );
              final subtitle = context.knobs.string(
                label: 'Subtitle',
                initialValue: 'Theme mode, accent colour, and nav layout',
              );
              final iconName = context.knobs.object.dropdown<String>(
                label: 'Icon',
                options: WidgetbookSampleData.iconOptions.keys.toList(),
                initialOption: 'Settings',
              );
              return StoryCanvas(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: SettingsTile(
                    icon: WidgetbookSampleData.iconOptions[iconName]!,
                    title: title,
                    subtitle: subtitle,
                    onTap: () =>
                        showWidgetbookFeedback(context, 'Opened $title'),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'LogoShape',
        useCases: [
          WidgetbookUseCase(
            name: 'Expressive Cookie Shape',
            builder: (context) {
              final size = context.knobs.double.slider(
                label: 'Size',
                initialValue: 120,
                min: 48,
                max: 220,
              );
              final iconName = context.knobs.object.dropdown<String>(
                label: 'Icon',
                options: WidgetbookSampleData.iconOptions.keys.toList(),
                initialOption: 'Sparkles',
              );
              return StoryCanvas(
                child: LogoShape(
                  icon: WidgetbookSampleData.iconOptions[iconName]!,
                  size: size,
                ),
              );
            },
          ),
        ],
      ),
    ],
  );
}

Widget _wordScenario(PreviewWordScenario scenario) {
  return BlocProvider(
    key: ValueKey(scenario),
    create: (_) => WordCubit(repository: PreviewWordRepository(scenario)),
    child: StoryCanvas(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: const WordOfTheDay(),
      ),
    ),
  );
}

class _OtpPreview extends StatefulWidget {
  const _OtpPreview({this.initialCode = '', this.errorText});

  final String initialCode;
  final String? errorText;

  @override
  State<_OtpPreview> createState() => _OtpPreviewState();
}

class _OtpPreviewState extends State<_OtpPreview> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  late String _code;

  @override
  void initState() {
    super.initState();
    _code = widget.initialCode;
    _controllers = List.generate(
      OtpScreen.length,
      (index) => TextEditingController(
        text: index < widget.initialCode.length
            ? widget.initialCode[index]
            : '',
      ),
    );
    _focusNodes = List.generate(OtpScreen.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OtpScreen(
          controllers: _controllers,
          focusNodes: _focusNodes,
          errorText: widget.errorText,
          onChanged: (value) => setState(() => _code = value),
          onSubmitted: () =>
              showWidgetbookFeedback(context, 'Submitted OTP: $_code'),
        ),
        const SizedBox(height: 12),
        Text(
          'Current code: ${_code.isEmpty ? "(empty)" : _code}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _ChatInputPreview extends StatefulWidget {
  const _ChatInputPreview({this.forcedCanSend});

  final bool? forcedCanSend;

  @override
  State<_ChatInputPreview> createState() => _ChatInputPreviewState();
}

class _ChatInputPreviewState extends State<_ChatInputPreview> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.forcedCanSend == true ? 'Sounds good, shipping now!' : '',
    )..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSend = widget.forcedCanSend ?? _controller.text.trim().isNotEmpty;
    return ChatInputBar(
      controller: _controller,
      canSend: canSend,
      onSend: () {
        final text = _controller.text.trim();
        _controller.clear();
        showWidgetbookFeedback(context, 'Sent: $text');
      },
      onAttach: () => showWidgetbookFeedback(context, 'Attach tapped'),
      onVoice: () => showWidgetbookFeedback(context, 'Voice recording'),
    );
  }
}

class _InteractiveBubblePreview extends StatefulWidget {
  const _InteractiveBubblePreview({
    required this.message,
    required this.isSender,
    required this.time,
    required this.senderName,
    required this.replyAuthor,
    required this.replyText,
    required this.status,
    required this.showReactions,
  });

  final String message;
  final bool isSender;
  final String time;
  final String? senderName;
  final String? replyAuthor;
  final String? replyText;
  final MessageStatus status;
  final bool showReactions;

  @override
  State<_InteractiveBubblePreview> createState() =>
      _InteractiveBubblePreviewState();
}

class _InteractiveBubblePreviewState extends State<_InteractiveBubblePreview> {
  final Map<ReactionKind, List<String>> _reactions = {
    ReactionKind.like: ['me', 'u2'],
    ReactionKind.ship: ['u1'],
  };

  void _toggleReaction(ReactionKind kind) {
    setState(() {
      final list = List<String>.from(_reactions[kind] ?? const []);
      if (list.contains('me')) {
        list.remove('me');
      } else {
        list.add('me');
      }
      if (list.isEmpty) {
        _reactions.remove(kind);
      } else {
        _reactions[kind] = list;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: widget.isSender ? Alignment.centerRight : Alignment.centerLeft,
      child: ChatMessageBubble(
        message: widget.message,
        isSender: widget.isSender,
        time: widget.time,
        senderName: widget.senderName,
        replyAuthor: widget.replyAuthor,
        replyText: widget.replyText,
        status: widget.status,
        reactions: widget.showReactions ? _reactions : const {},
        onReactionTap: _toggleReaction,
        onRetry: () => showWidgetbookFeedback(context, 'Retrying send'),
        onLongPress: () => showWidgetbookFeedback(context, 'Long pressed'),
      ),
    );
  }
}

class _NoteFormatPreview extends StatefulWidget {
  const _NoteFormatPreview();

  @override
  State<_NoteFormatPreview> createState() => _NoteFormatPreviewState();
}

class _NoteFormatPreviewState extends State<_NoteFormatPreview> {
  final _controller = TextEditingController(
    text: '# Sprint Checklist\nReview Widgetbook stories\nVerify dark mode contrast',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NoteFormatBar(controller: _controller),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Note content',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}

class _QuantityStepperPreview extends StatefulWidget {
  const _QuantityStepperPreview({super.key, required this.initialQuantity});

  final int initialQuantity;

  @override
  State<_QuantityStepperPreview> createState() =>
      _QuantityStepperPreviewState();
}

class _QuantityStepperPreviewState extends State<_QuantityStepperPreview> {
  late int _quantity = widget.initialQuantity;

  @override
  Widget build(BuildContext context) {
    return QuantityStepper(
      quantity: _quantity,
      onChanged: (next) => setState(() => _quantity = next),
    );
  }
}
