import 'package:milo/core/config/app_config.dart';
import 'package:milo/core/network/api_client.dart';
import 'package:milo/features/home/data/word_entry.dart';

class WordRepository {
  WordRepository(this._client);

  final ApiClient _client;

  Future<List<WordEntry>> fetchWords() async {
    final data = await _client.get<List<dynamic>>(
      '${AppConfig.apiBaseUrl}/word-of-the-day',
      errorMessage: 'Unable to load words.',
    );
    return data
        .whereType<Map>()
        .map((item) => WordEntry.fromApi(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }
}
