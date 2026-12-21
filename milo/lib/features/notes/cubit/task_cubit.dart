import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:milo/features/notes/data/task.dart';
import 'package:milo/features/notes/data/task_service.dart';

class _CachedTask {
  const _CachedTask(this.task, this.expiresAt);
  final Task task;
  final DateTime expiresAt;
  bool get isFresh => DateTime.now().isBefore(expiresAt);
}

class TaskState {
  const TaskState({
    this.tasks = const [],
    this.folders = const [],
    this.isLoading = false,
    this.isLoadingFolders = false,
    this.error,
    this.folderError,
  });
  final List<Task> tasks;
  final List<NotesFolder> folders;
  final bool isLoading;
  final bool isLoadingFolders;
  final String? error;
  final String? folderError;
  TaskState copyWith({
    List<Task>? tasks,
    List<NotesFolder>? folders,
    bool? isLoading,
    bool? isLoadingFolders,
    String? error,
    String? folderError,
    bool clearError = false,
    bool clearFolderError = false,
  }) => TaskState(
    tasks: tasks ?? this.tasks,
    folders: folders ?? this.folders,
    isLoading: isLoading ?? this.isLoading,
    isLoadingFolders: isLoadingFolders ?? this.isLoadingFolders,
    error: clearError ? null : error ?? this.error,
    folderError: clearFolderError ? null : folderError ?? this.folderError,
  );
}

class TaskCubit extends Cubit<TaskState> {
  TaskCubit({TaskService? taskService})
    : _taskService = taskService ?? TaskService(),
      super(const TaskState());
  final TaskService _taskService;
  static const _detailCacheDuration = Duration(minutes: 5);
  final Map<int, _CachedTask> _details = {};
  bool _hasLoaded = false;
  bool _hasLoadedFolders = false;
  int _requestGeneration = 0;
  int _folderRequestGeneration = 0;

  Future<void> fetchTasks({bool forceRefresh = false}) async {
    if (_hasLoaded && !forceRefresh) return;
    final requestGeneration = ++_requestGeneration;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final tasks = await _taskService.fetchTasks();
      if (requestGeneration != _requestGeneration) return;
      _hasLoaded = true;
      emit(state.copyWith(tasks: tasks, isLoading: false, clearError: true));
    } catch (error) {
      if (requestGeneration == _requestGeneration) {
        emit(
          state.copyWith(
            isLoading: false,
            error: error.toString().replaceFirst('Exception: ', ''),
          ),
        );
      }
    }
  }

  Future<void> refreshTasks() => fetchTasks(forceRefresh: true);

  Future<void> fetchFolders({bool forceRefresh = false}) async {
    if (_hasLoadedFolders && !forceRefresh) return;
    final requestGeneration = ++_folderRequestGeneration;
    emit(state.copyWith(isLoadingFolders: true, clearFolderError: true));
    try {
      final folders = [...await _taskService.fetchFolders()]
        ..sort((a, b) => a.id.compareTo(b.id));
      if (requestGeneration != _folderRequestGeneration) return;
      _hasLoadedFolders = true;
      emit(state.copyWith(folders: folders, isLoadingFolders: false));
    } catch (error) {
      if (requestGeneration == _folderRequestGeneration) {
        emit(
          state.copyWith(
            isLoadingFolders: false,
            folderError: error.toString().replaceFirst('Exception: ', ''),
          ),
        );
      }
    }
  }

  Future<NotesFolder> createFolder(String name, {int? parentId}) async {
    final folder = await _taskService.createFolder(name, parentId: parentId);
    final folders = [...state.folders, folder]
      ..sort((a, b) => a.id.compareTo(b.id));
    _hasLoadedFolders = true;
    emit(state.copyWith(folders: folders, clearFolderError: true));
    return folder;
  }

  Future<NotesFolder> renameFolder(int id, String name) async {
    final folder = await _taskService.renameFolder(id, name);
    final folders = [
      for (final item in state.folders)
        if (item.id != id) item,
      folder,
    ]..sort((a, b) => a.id.compareTo(b.id));
    _hasLoadedFolders = true;
    emit(state.copyWith(folders: folders, clearFolderError: true));
    return folder;
  }

  Future<void> moveTaskToFolder(int id, int? folderId) async {
    final task = await _taskService.moveTaskToFolder(id, folderId);
    _details[id] = _CachedTask(task, DateTime.now().add(_detailCacheDuration));
    emit(
      state.copyWith(
        tasks: [task, ...state.tasks.where((item) => item.id != id)],
      ),
    );
  }

  Future<Task> fetchTask(int id, {bool forceRefresh = false}) async {
    final cached = _details[id];
    if (!forceRefresh && cached != null && cached.isFresh) return cached.task;
    final requestGeneration = _requestGeneration;
    final task = await _taskService.fetchTask(id);
    if (requestGeneration == _requestGeneration) {
      _details[id] = _CachedTask(
        task,
        DateTime.now().add(_detailCacheDuration),
      );
    }
    return task;
  }

  Future<Task> createTask({
    required String title,
    required String content,
    int? folderId,
  }) async {
    final task = await _taskService.createTask(
      title: title,
      content: content,
      folderId: folderId,
    );
    emit(state.copyWith(tasks: [task, ...state.tasks]));
    return task;
  }

  Future<Task> updateTask(
    int id, {
    required String title,
    String? content,
  }) async {
    final task = await _taskService.updateTask(
      id,
      title: title,
      content: content,
    );
    _details.remove(id);
    emit(state.copyWith(tasks: [task, ..._tasksWithout(id)]));
    return task;
  }

  Future<void> deleteTask(int id) async {
    await _taskService.deleteTask(id);
    _details.remove(id);
    emit(state.copyWith(tasks: _tasksWithout(id)));
  }

  List<Task> _tasksWithout(int id) =>
      state.tasks.where((task) => task.id != id).toList(growable: false);

  void clear() {
    _requestGeneration++;
    _folderRequestGeneration++;
    _details.clear();
    _hasLoaded = false;
    _hasLoadedFolders = false;
    emit(const TaskState());
  }
}
