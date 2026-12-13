import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milo/features/notes/deepgram_stream_service.dart';
import 'package:milo/features/notes/transcription_cubit.dart';

class LiveTranscriptionPage extends StatelessWidget {
  final Dio dio; // Pass your authenticated Better Auth Dio instance

  const LiveTranscriptionPage({super.key, required this.dio});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TranscriptionCubit(DeepgramStreamingService(dio), dio),
      child: const _LiveTranscriptionView(),
    );
  }
}

class _LiveTranscriptionView extends StatelessWidget {
  const _LiveTranscriptionView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Transcription'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () =>
                context.read<TranscriptionCubit>().clearTranscript(),
          ),
        ],
      ),
      body: BlocConsumer<TranscriptionCubit, TranscriptionState>(
        listener: (context, state) {
          if (state.status == TranscriptionStatus.error &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          final isRecording = state.status == TranscriptionStatus.recording;
          final isConnecting = state.status == TranscriptionStatus.connecting;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: SingleChildScrollView(
                      reverse: true, // Auto-scrolls to newest words
                      child: state.fullTranscript.isEmpty
                          ? Text(
                              isRecording
                                  ? 'Listening...'
                                  : 'Tap the mic to start speaking',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            )
                          : Text.rich(
                              TextSpan(
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  height: 1.5,
                                ),
                                children: [
                                  TextSpan(
                                    text: state.finalText,
                                    style: TextStyle(
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                  if (state.interimText.isNotEmpty)
                                    TextSpan(
                                      text: state.finalText.isEmpty
                                          ? state.interimText
                                          : ' ${state.interimText}',
                                      style: TextStyle(
                                        color: colorScheme.onSurfaceVariant,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: isConnecting
                      ? null
                      : () {
                          final cubit = context.read<TranscriptionCubit>();
                          isRecording
                              ? cubit.stopRecording()
                              : cubit.startRecording();
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: isRecording
                        ? colorScheme.error
                        : colorScheme.primary,
                    minimumSize: const Size(double.infinity, 56),
                  ),
                  icon: isConnecting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(isRecording ? Icons.stop : Icons.mic),
                  label: Text(
                    isConnecting
                        ? 'Connecting...'
                        : isRecording
                        ? 'Stop Recording'
                        : 'Start Recording',
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
