import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:milo/core/app_config.dart';
import 'package:record/record.dart';
import 'package:web_socket_channel/io.dart';

class DeepgramStreamingService {
  final Dio _dio;
  final AudioRecorder _recorder = AudioRecorder();
  IOWebSocketChannel? _channel;
  StreamSubscription<dynamic>? _messageSub;
  StreamSubscription<Uint8List>? _audioSub;
  bool _recorderStarted = false;
  bool _isStopping = false;

  DeepgramStreamingService(this._dio);

  Future<void> startStreaming({
    required void Function(String text, bool isFinal) onTranscript,
    required void Function(Object error) onError,
  }) async {
    if (!await _recorder.hasPermission()) {
      throw StateError('Microphone permission was not granted.');
    }

    final response = await _dio.get<Map<String, dynamic>>(
      '${AppConfig.apiBaseUrl}/deepgram/token',
    );
    final tempToken = response.data?['access_token'];
    if (tempToken is! String || tempToken.isEmpty) {
      throw StateError('The backend did not return a Deepgram access token.');
    }

    final uri = Uri.parse(
      'wss://api.deepgram.com/v1/listen'
      '?model=nova-3'
      '&language=en'
      '&encoding=linear16'
      '&sample_rate=16000'
      '&channels=1'
      '&interim_results=true'
      '&smart_format=true',
    );

    final channel = IOWebSocketChannel.connect(
      uri,
      headers: {'Authorization': 'Bearer $tempToken'},
    );
    _channel = channel;
    _isStopping = false;

    try {
      await channel.ready;
      _messageSub = channel.stream.listen(
        (message) {
          final data = jsonDecode(message as String);
          if (data is! Map<String, dynamic>) return;
          if (data['type'] == 'Error') {
            onError(
              StateError(
                data['message'] as String? ??
                    data['description'] as String? ??
                    'Deepgram rejected the streaming request.',
              ),
            );
            return;
          }
          if (data['type'] != 'Results') return;

          final transcript =
              data['channel']?['alternatives']?[0]?['transcript'] as String? ??
              '';
          final isFinal = data['is_final'] as bool? ?? false;

          if (transcript.isNotEmpty) {
            onTranscript(transcript, isFinal);
          }
        },
        onError: (Object error) => onError(error),
        onDone: () {
          if (!_isStopping) {
            onError(StateError('The Deepgram websocket closed unexpectedly.'));
          }
        },
      );

      final micStream = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
        ),
      );
      _recorderStarted = true;

      _audioSub = micStream.listen(
        (audioChunk) => channel.sink.add(audioChunk),
        onError: (Object error) => onError(error),
      );
    } catch (_) {
      await stopStreaming();
      rethrow;
    }
  }

  Future<void> stopStreaming() async {
    _isStopping = true;
    final audioSub = _audioSub;
    _audioSub = null;
    await audioSub?.cancel();

    if (_recorderStarted) {
      await _recorder.stop();
      _recorderStarted = false;
    }

    final channel = _channel;
    _channel = null;
    if (channel != null) {
      channel.sink.add(jsonEncode({'type': 'CloseStream'}));
      await channel.sink.close();
    }

    final messageSub = _messageSub;
    _messageSub = null;
    await messageSub?.cancel();
  }
}
