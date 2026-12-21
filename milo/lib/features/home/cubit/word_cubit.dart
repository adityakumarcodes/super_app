import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:milo/core/errors/app_failure.dart';
import 'package:milo/core/network/api_client.dart';
import 'package:milo/features/home/data/word_entry.dart';
import 'package:milo/features/home/data/word_repository.dart';

class WordState {
  const WordState({this.words = const [], this.isLoading = true, this.error});

  final List<WordEntry> words;
  final bool isLoading;
  final String? error;
}

class WordCubit extends Cubit<WordState> {
  WordCubit({WordRepository? repository})
    : _repository = repository ?? WordRepository(ApiClient()),
      super(const WordState()) {
    loadWords();
  }

  final WordRepository _repository;

  Future<void> loadWords() async {
    emit(const WordState());
    try {
      final words = await _repository.fetchWords();
      emit(WordState(words: words, isLoading: false));
    } on AppFailure catch (error) {
      emit(WordState(isLoading: false, error: error.message));
    } catch (_) {
      emit(const WordState(isLoading: false, error: 'Unable to load words.'));
    }
  }
}
