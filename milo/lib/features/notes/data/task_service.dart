import 'package:milo/core/config/app_config.dart';
import 'package:milo/core/network/api_client.dart';
import 'package:milo/features/notes/data/task.dart';

/// Talks to the unified notes API. Responses are display-ready, so this class
/// only sends requests and parses JSON.
class TaskService {
  TaskService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<Task>> fetchTasks() async {
    final data = await _client.get<List<dynamic>>(
      AppConfig.notesUrl,
      errorMessage:
          'Could not load notes. Check your connection and try again.',
    );
    return data
        .whereType<Map>()
        .map((note) => Task.fromApi(Map<String, dynamic>.from(note)))
        .toList(growable: false);
  }

  Future<List<NotesFolder>> fetchFolders() async {
    final data = await _client.get<List<dynamic>>(
      '${AppConfig.notesUrl}folders',
      errorMessage:
          'Could not load folders. Check your connection and try again.',
    );
    return data
        .whereType<Map>()
        .map((folder) => NotesFolder.fromApi(Map<String, dynamic>.from(folder)))
        .toList(growable: false);
  }

  Future<NotesFolder> createFolder(String name, {int? parentId}) async {
    final data = await _client.post<Map<String, dynamic>>(
      '${AppConfig.notesUrl}folders',
      data: {'name': name, 'parentId': parentId},
      errorMessage: 'Could not create folder. Try again.',
    );
    return NotesFolder.fromApi(data);
  }

  Future<NotesFolder> renameFolder(int id, String name) async {
    final data = await _client.patch<Map<String, dynamic>>(
      '${AppConfig.notesUrl}folders/$id',
      data: {'name': name},
      errorMessage: 'Could not rename folder. Try again.',
    );
    return NotesFolder.fromApi(data);
  }

  Future<Task> fetchTask(int id) async {
    final data = await _client.get<Map<String, dynamic>>(
      '${AppConfig.notesUrl}$id',
      errorMessage:
          'Could not load note details. Check your connection and try again.',
    );
    return Task.fromApi(data);
  }

  /// [content] is note text; the backend turns it into Editor.js blocks.
  Future<Task> createTask({
    required String title,
    required String content,
    int? folderId,
  }) async {
    final data = await _client.post<Map<String, dynamic>>(
      AppConfig.notesUrl,
      data: {'title': title, 'content': content, 'folderId': folderId},
      errorMessage: 'Could not save the note. Try again.',
    );
    return Task.fromApi(data);
  }

  Future<Task> moveTaskToFolder(int id, int? folderId) async {
    final data = await _client.patch<Map<String, dynamic>>(
      '${AppConfig.notesUrl}$id',
      data: {'folderId': folderId},
      errorMessage: 'Could not move the note. Try again.',
    );
    return Task.fromApi(data);
  }

  /// Leave [content] null to keep the note's existing blocks.
  Future<Task> updateTask(
    int id, {
    required String title,
    String? content,
  }) async {
    final data = await _client.patch<Map<String, dynamic>>(
      '${AppConfig.notesUrl}$id',
      data: {'title': title, 'content': ?content},
      errorMessage: 'Could not save the note. Try again.',
    );
    return Task.fromApi(data);
  }

  Future<void> deleteTask(int id) {
    return _client.delete(
      '${AppConfig.notesUrl}$id',
      errorMessage: 'Could not delete the note. Try again.',
    );
  }
}
