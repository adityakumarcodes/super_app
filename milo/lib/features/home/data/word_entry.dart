class WordEntry {
  const WordEntry({required this.word, required this.meaning});

  final String word;
  final String meaning;

  factory WordEntry.fromApi(Map<String, dynamic> json) => WordEntry(
    word: json['word'] as String? ?? '',
    meaning: json['meaning'] as String? ?? '',
  );
}
