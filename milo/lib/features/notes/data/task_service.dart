import 'package:dio/dio.dart';
import 'package:flutter_better_auth/flutter_better_auth.dart';
import 'package:milo/features/notes/data/task.dart';
import 'package:milo/core/config/app_config.dart';

/// Talks to the unified notes API. Responses are display-ready, so this class
/// only sends requests and parses JSON.
class TaskService {
  Dio get _dio => FlutterBetterAuth.dioClient;

  Future<List<Task>> fetchTasks() async {
    try {
      final response = await _dio
          .get<List<dynamic>>(AppConfig.notesUrl)
          .timeout(AppConfig.requestTimeout);
      return (response.data ?? const [])
          .whereType<Map>()
          .map((note) => Task.fromApi(Map<String, dynamic>.from(note)))
          .toList(growable: false);
    } catch (error) {
      throw _error(
        error,
        'Could not load notes. Check your connection and try again.',
      );
    }
  }

  Future<List<NotesFolder>> fetchFolders() async {
    try {
      final response = await _dio
          .get<List<dynamic>>('${AppConfig.notesUrl}folders')
          .timeout(AppConfig.requestTimeout);
      return (response.data ?? const [])
          .whereType<Map>()
          .map(
            (folder) => NotesFolder.fromApi(Map<String, dynamic>.from(folder)),
          )
          .toList(growable: false);
    } catch (error) {
      throw _error(
        error,
        'Could not load folders. Check your connection and try again.',
      );
    }
  }

  Future<NotesFolder> createFolder(String name, {int? parentId}) async {
    try {
      final response = await _dio
          .post<Map<String, dynamic>>(
            '${AppConfig.notesUrl}folders',
            data: {'name': name, 'parentId': parentId},
          )
          .timeout(AppConfig.requestTimeout);
      return NotesFolder.fromApi(response.data!);
    } catch (error) {
      throw _error(error, 'Could not create folder. Try again.');
    }
  }

  Future<NotesFolder> renameFolder(int id, String name) async {
    try {
      final response = await _dio
          .patch<Map<String, dynamic>>(
            '${AppConfig.notesUrl}folders/$id',
            data: {'name': name},
          )
          .timeout(AppConfig.requestTimeout);
      return NotesFolder.fromApi(response.data!);
    } catch (error) {
      throw _error(error, 'Could not rename folder. Try again.');
    }
  }

  Future<Task> fetchTask(int id) async {
    try {
      final response = await _dio
          .get<Map<String, dynamic>>('${AppConfig.notesUrl}$id')
          .timeout(AppConfig.requestTimeout);
      return Task.fromApi(response.data!);
    } catch (error) {
      throw _error(
        error,
        'Could not load note details. Check your connection and try again.',
      );
    }
  }

  /// [content] is note text; the backend turns it into Editor.js blocks.
  Future<Task> createTask({
    required String title,
    required String content,
    int? folderId,
  }) async {
    try {
      final response = await _dio
          .post<Map<String, dynamic>>(
            AppConfig.notesUrl,
            data: {'title': title, 'content': content, 'folderId': folderId},
          )
          .timeout(AppConfig.requestTimeout);
      return Task.fromApi(response.data!);
    } catch (error) {
      throw _error(error, 'Could not save the note. Try again.');
    }
  }

  Future<Task> moveTaskToFolder(int id, int? folderId) async {
    try {
      final response = await _dio
          .patch<Map<String, dynamic>>(
            '${AppConfig.notesUrl}$id',
            data: {'folderId': folderId},
          )
          .timeout(AppConfig.requestTimeout);
      return Task.fromApi(response.data!);
    } catch (error) {
      throw _error(error, 'Could not move the note. Try again.');
    }
  }

  /// Leave [content] null to keep the note's existing blocks.
  Future<Task> updateTask(
    int id, {
    required String title,
    String? content,
  }) async {
    try {
      final response = await _dio
          .patch<Map<String, dynamic>>(
            '${AppConfig.notesUrl}$id',
            data: {'title': title, 'content': content ?? ''},
          )
          .timeout(AppConfig.requestTimeout);
      return Task.fromApi(response.data!);
    } catch (error) {
      throw _error(error, 'Could not save the note. Try again.');
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await _dio
          .delete<void>('${AppConfig.notesUrl}$id')
          .timeout(AppConfig.requestTimeout);
    } catch (error) {
      throw _error(error, 'Could not delete the note. Try again.');
    }
  }

  /// Uses the API's message for request errors (e.g. "Note not found."), so
  /// the user sees why; network and server failures get [fallback].
  static Exception _error(Object error, String fallback) {
    final response = error is DioException ? error.response : null;
    final status = response?.statusCode ?? 0;
    final data = response?.data;
    final message = data is Map ? data['message'] : null;
    if (status >= 400 && status < 500 && status != 401 && message is String) {
      return Exception(message);
    }
    return Exception(fallback);
  }
}
