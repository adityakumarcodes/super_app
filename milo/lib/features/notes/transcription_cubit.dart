import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:milo/core/app_config.dart';
import 'package:milo/features/notes/deepgram_stream_service.dart';

class TranscriptionCubit extends Cubit<TranscriptionState> {
  final DeepgramStreamingService _deepgramService;
  final Dio _dio;

  TranscriptionCubit(this._deepgramService, this._dio)
    : super(const TranscriptionState());

  Future<void> startRecording() async {
    if (state.status == TranscriptionStatus.recording ||
        state.status == TranscriptionStatus.connecting) {
      return;
    }

    emit(
      state.copyWith(
        status: TranscriptionStatus.connecting,
        errorMessage: null,
      ),
    );

    try {
      await _deepgramService.startStreaming(
        onTranscript: _handleIncomingTranscript,
        onError: _handleStreamError,
      );
      emit(state.copyWith(status: TranscriptionStatus.recording));
    } catch (e) {
      emit(
        state.copyWith(
          status: TranscriptionStatus.error,
          errorMessage: 'Could not start transcription: $e',
        ),
      );
    }
  }

  void _handleStreamError(Object error) {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: TranscriptionStatus.error,
        errorMessage: 'Transcription connection failed: $error',
      ),
    );
    unawaited(_deepgramService.stopStreaming());
  }

  void _handleIncomingTranscript(String transcript, bool isFinal) {
    if (isClosed) return;

    if (isFinal) {
      final updatedFinal = state.finalText.isEmpty
          ? transcript
          : '${state.finalText} $transcript';

      emit(
        state.copyWith(
          finalText: updatedFinal,
          interimText: '', // Clear live buffer once confirmed
        ),
      );
    } else {
      emit(state.copyWith(interimText: transcript));
    }
  }

  Future<void> stopRecording() async {
    if (state.status != TranscriptionStatus.recording) return;

    await _deepgramService.stopStreaming();

    // Flush any remaining interim text into finalText upon stopping
    final remaining = state.interimText.trim();
    final completedText = remaining.isEmpty
        ? state.finalText
        : '${state.finalText} $remaining'.trim();

    emit(
      state.copyWith(
        status: TranscriptionStatus.stopped,
        finalText: completedText,
        interimText: '',
      ),
    );
  }

  void clearTranscript() {
    emit(const TranscriptionState());
  }

  Future<void> saveTranscript({
    String? title,
    int? noteId,
    int? folderId,
  }) async {
    final textToSave = state.fullTranscript.trim();
    if (textToSave.isEmpty) return;

    emit(
      state.copyWith(status: TranscriptionStatus.saving, errorMessage: null),
    );

    try {
      await _dio.post(
        '${AppConfig.apiBaseUrl}/deepgram/save',
        data: {
          ...?(noteId == null ? null : {'noteId': noteId}),
          ...?(folderId == null ? null : {'folderId': folderId}),
          if (title != null && title.isNotEmpty) 'title': title,
          'transcript': textToSave,
        },
      );

      emit(state.copyWith(status: TranscriptionStatus.saved));
    } catch (e) {
      emit(
        state.copyWith(
          status: TranscriptionStatus.error,
          errorMessage: 'Failed to save transcript: $e',
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _deepgramService.stopStreaming();
    return super.close();
  }
}

// enum TranscriptionStatus { initial, connecting, recording, stopped, error }

// Add `saving` and `saved` to TranscriptionStatus
enum TranscriptionStatus {
  initial,
  connecting,
  recording,
  stopped,
  saving,
  saved,
  error,
}

class TranscriptionState {
  final TranscriptionStatus status;
  final String finalText;
  final String interimText;
  final String? errorMessage;

  const TranscriptionState({
    this.status = TranscriptionStatus.initial,
    this.finalText = '',
    this.interimText = '',
    this.errorMessage,
  });

  // Helper getter for saving or copying the full transcript
  String get fullTranscript =>
      [finalText, interimText].where((s) => s.isNotEmpty).join(' ');

  TranscriptionState copyWith({
    TranscriptionStatus? status,
    String? finalText,
    String? interimText,
    String? errorMessage,
  }) {
    return TranscriptionState(
      status: status ?? this.status,
      finalText: finalText ?? this.finalText,
      interimText: interimText ?? this.interimText,
      errorMessage: errorMessage,
    );
  }
}
