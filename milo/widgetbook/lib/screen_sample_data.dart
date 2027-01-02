import 'package:dio/dio.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:milo/core/network/api_client.dart';
import 'package:milo/features/notes/data/task.dart';
import 'package:milo/features/notes/data/task_service.dart';
import 'package:milo_widgetbook/sample_data.dart';

abstract final class ScreenSampleData {
  static const List<NotesFolder> folders = [
    NotesFolder(id: 1, name: 'Product planning'),
    NotesFolder(id: 2, name: 'Reading list'),
  ];

  static const List<Task> notes = [
    Task(
      id: 1,
      title: 'Milo launch checklist',
      content: 'Review the mobile screens before the release.',
      createdOn: '2026-12-18',
      updatedOn: '2026-12-28',
      blocks: WidgetbookSampleData.editorBlocks,
    ),
    Task(
      id: 2,
      title: 'Ideas for the next sprint',
      folderId: 1,
      content: 'Polish the Widgetbook catalog and note editor.',
      createdOn: '2026-12-20',
      updatedOn: '2026-12-29',
    ),
  ];

  static const List<Contact> contacts = [
    Contact(
      id: 'preview-maya',
      displayName: 'Maya Lin',
      name: Name(first: 'Maya', last: 'Lin'),
      phones: [Phone(number: '+1 415 555 0142')],
    ),
    Contact(
      id: 'preview-aarav',
      displayName: 'Aarav Mehta',
      name: Name(first: 'Aarav', last: 'Mehta'),
      phones: [Phone(number: '+91 98765 43210')],
    ),
    Contact(
      id: 'preview-elena',
      displayName: 'Elena Rostova',
      name: Name(first: 'Elena', last: 'Rostova'),
      phones: [Phone(number: '+49 30 555 0142')],
    ),
  ];
}

class PreviewTaskService extends TaskService {
  PreviewTaskService() : super(client: ApiClient(dio: Dio()));

  @override
  Future<List<Task>> fetchTasks() async => ScreenSampleData.notes;

  @override
  Future<List<NotesFolder>> fetchFolders() async => ScreenSampleData.folders;

  @override
  Future<NotesFolder> createFolder(String name, {int? parentId}) async =>
      NotesFolder(
        id: ScreenSampleData.folders.length + 1,
        name: name,
        parentId: parentId,
      );

  @override
  Future<NotesFolder> renameFolder(int id, String name) async =>
      NotesFolder(id: id, name: name);

  @override
  Future<Task> moveTaskToFolder(int id, int? folderId) async {
    final task = _task(id);
    return Task(
      id: task.id,
      title: task.title,
      content: task.content,
      folderId: folderId,
      coverUrl: task.coverUrl,
      createdOn: task.createdOn,
      updatedOn: task.updatedOn,
      blocks: task.blocks,
    );
  }

  @override
  Future<Task> fetchTask(int id) async => _task(id);

  @override
  Future<Task> createTask({
    required String title,
    required String content,
    int? folderId,
  }) async => Task(
    id: ScreenSampleData.notes.length + 1,
    title: title,
    content: content,
    folderId: folderId,
  );

  @override
  Future<Task> updateTask(
    int id, {
    required String title,
    String? content,
  }) async {
    final task = _task(id);
    return Task(
      id: task.id,
      title: title,
      content: content ?? task.content,
      folderId: task.folderId,
      coverUrl: task.coverUrl,
      createdOn: task.createdOn,
      updatedOn: task.updatedOn,
      blocks: task.blocks,
    );
  }

  @override
  Future<void> deleteTask(int id) async {}

  Task _task(int id) => ScreenSampleData.notes.firstWhere(
    (task) => task.id == id,
    orElse: () => ScreenSampleData.notes.first,
  );
}
