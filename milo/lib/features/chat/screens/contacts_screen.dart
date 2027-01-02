import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/app/routes.dart';
import 'package:milo/features/chat/cubit/chat_cubit.dart';
import 'package:milo/features/chat/data/chat_models.dart';

class ContactPickerPage extends StatefulWidget {
  const ContactPickerPage({super.key, this.previewContacts});

  final List<Contact>? previewContacts;

  @override
  State<ContactPickerPage> createState() => _ContactPickerPageState();
}

class _ContactPickerPageState extends State<ContactPickerPage>
    with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  List<Contact> _contacts = [];
  PermissionStatus _permissionStatus = PermissionStatus.notDetermined;
  Object? _loadError;
  bool _isLoading = true;
  bool _openingSettings = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _searchController.addListener(_onSearchChanged);
    final previewContacts = widget.previewContacts;
    if (previewContacts == null) {
      _loadContacts();
    } else {
      _contacts = List.of(previewContacts);
      _permissionStatus = PermissionStatus.granted;
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _openingSettings) {
      _openingSettings = false;
      _loadContacts(requestPermission: false);
    }
  }

  void _onSearchChanged() {
    setState(() {});
  }

  Future<void> _loadContacts({bool requestPermission = true}) async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final status = requestPermission
          ? await FlutterContacts.permissions.request(PermissionType.read)
          : await FlutterContacts.permissions.check(PermissionType.read);
      if (!mounted) return;

      setState(() => _permissionStatus = status);
      if (status != PermissionStatus.granted &&
          status != PermissionStatus.limited) {
        return;
      }

      final contacts = await FlutterContacts.getAll(
        properties: {
          ContactProperty.name,
          ContactProperty.phone,
          ContactProperty.photoThumbnail,
        },
      );
      contacts.removeWhere((contact) => _phoneNumber(contact).isEmpty);
      contacts.sort(
        (a, b) =>
            _contactName(a)
                .toLowerCase()
                .compareTo(_contactName(b).toLowerCase()),
      );
      if (!mounted) return;
      setState(() => _contacts = contacts);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openSettings() async {
    _openingSettings = true;
    try {
      await FlutterContacts.permissions.openSettings();
    } catch (error) {
      _openingSettings = false;
      if (!mounted) return;
      setState(() => _loadError = error);
    }
  }

  List<Contact> get _filteredContacts {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _contacts;
    return _contacts.where((contact) {
      return _contactName(contact).toLowerCase().contains(query) ||
          _phoneNumber(contact).toLowerCase().contains(query);
    }).toList();
  }

  String _contactName(Contact contact) {
    final name = contact.displayName?.trim() ?? '';
    return name.isEmpty ? _phoneNumber(contact) : name;
  }

  String _phoneNumber(Contact contact) {
    for (final phone in contact.phones) {
      final number = phone.number.trim();
      if (number.isNotEmpty) return number;
    }
    return '';
  }

  void _openChat(Contact contact) {
    final phoneNumber = _phoneNumber(contact);
    final user = ChatUsers(
      name: _contactName(contact),
      location: '',
      messageText: '',
      imageURL: '',
      time: 'Now',
      phoneNumber: phoneNumber,
    );
    context.read<ChatCubit>().openOrCreateDirectChat(user);
    context.push<void>(AppRoutes.chatDetails, extra: user);
  }

  @override
  Widget build(BuildContext context) {
    final filteredContacts = _filteredContacts;
    final needsSettings =
        _permissionStatus == PermissionStatus.permanentlyDenied ||
        _permissionStatus == PermissionStatus.restricted;

    return Scaffold(
      appBar: AppBar(title: const Text('New Chat')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? _buildErrorState()
          : _permissionStatus != PermissionStatus.granted &&
                _permissionStatus != PermissionStatus.limited
          ? _buildPermissionState(needsSettings)
          : _contacts.isEmpty
          ? const Center(child: Text('No contacts with phone numbers found.'))
          : Column(
              children: [
                // Padding(
                //   padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                //   child: TextField(
                //     controller: _searchController,
                //     decoration: InputDecoration(
                //       hintText: 'Search contacts',
                //       prefixIcon: const Icon(Icons.search),
                //       suffixIcon: _searchController.text.isEmpty
                //           ? null
                //           : IconButton(
                //               onPressed: _searchController.clear,
                //               icon: const Icon(Icons.clear),
                //               tooltip: 'Clear search',
                //             ),
                //       border: const OutlineInputBorder(),
                //     ),
                //   ),
                // ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    // onChanged: cubit.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Search contacts',
                      prefixIcon: const Icon(LucideIcons.search, size: 20),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(LucideIcons.x, size: 18),
                              onPressed: _searchController.clear,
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
                Expanded(
                  child: filteredContacts.isEmpty
                      ? const Center(child: Text('No matching contacts.'))
                      : ListView.separated(
                          itemCount: filteredContacts.length,
                          separatorBuilder: (context, index) =>
                              const Divider(height: 1, indent: 72),
                          itemBuilder: (context, index) {
                            final contact = filteredContacts[index];
                            final name = _contactName(contact);
                            final photoBytes = contact.photo?.thumbnail;
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundImage: photoBytes != null
                                    ? MemoryImage(photoBytes)
                                    : null,
                                child: photoBytes == null
                                    ? Text(contact.displayName?[0] ?? '?')
                                    : null,
                              ),
                              title: Text(name),
                              subtitle: Text(_phoneNumber(contact)),
                              onTap: () => _openChat(contact),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildPermissionState(bool needsSettings) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.contacts_outlined, size: 48),
            const SizedBox(height: 16),
            Text(
              'Allow contacts access to choose someone to chat with.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: needsSettings ? _openSettings : () => _loadContacts(),
              child: Text(
                needsSettings ? 'Open settings' : 'Allow contacts access',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Could not load contacts.'),
            const SizedBox(height: 8),
            Text(
              '$_loadError',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => _loadContacts(requestPermission: false),
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
