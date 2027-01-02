import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/core/network/api_client.dart';
import 'package:milo/features/notes/cubit/task_cubit.dart';
import 'package:milo/features/notes/data/task.dart';
import 'package:milo/features/notes/data/task_service.dart';
import 'package:milo/features/notes/screens/folder_list_screen.dart';
import 'package:milo/features/notes/screens/notebook_screen.dart';

void main() {
  testWidgets('long-pressing a notebook note toggles its strikethrough', (
    tester,
  ) async {
    const note = Task(id: 1, title: 'Release checklist');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) => TaskCubit(taskService: _NotesTestService(note)),
          child: const NotebookPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(_noteTitle(tester, note.title).style?.decoration, isNull);
    await tester.longPress(find.text(note.title));
    await tester.pumpAndSettle();
    expect(
      _noteTitle(tester, note.title).style?.decoration,
      TextDecoration.lineThrough,
    );

    await tester.longPress(find.text(note.title));
    await tester.pumpAndSettle();
    expect(_noteTitle(tester, note.title).style?.decoration, isNull);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('long-pressing a folder note toggles its strikethrough', (
    tester,
  ) async {
    const note = Task(id: 1, title: 'Release checklist', folderId: 1);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider(
          create: (_) => TaskCubit(taskService: _NotesTestService(note)),
          child: const FolderList(folderId: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(_noteTitle(tester, note.title).style?.decoration, isNull);
    await tester.longPress(find.text(note.title));
    await tester.pumpAndSettle();
    expect(
      _noteTitle(tester, note.title).style?.decoration,
      TextDecoration.lineThrough,
    );
  });
}

Text _noteTitle(WidgetTester tester, String title) =>
    tester.widget<Text>(find.text(title));

class _NotesTestService extends TaskService {
  _NotesTestService(this.note) : super(client: ApiClient(dio: Dio()));

  final Task note;

  @override
  Future<List<Task>> fetchTasks() async => [note];

  @override
  Future<List<NotesFolder>> fetchFolders() async => const [
    NotesFolder(id: 1, name: 'Planning'),
  ];
}
