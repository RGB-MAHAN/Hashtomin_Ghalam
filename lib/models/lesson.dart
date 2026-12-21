class HardWord {
  final String word;
  final String meaning;
  final String example;
  final List<String> commonMistakes;

  const HardWord({
    required this.word,
    required this.meaning,
    this.example = '',
    this.commonMistakes = const [],
  });

  factory HardWord.fromJson(Map<String, dynamic> json) {
    return HardWord(
      word: json['word'] as String,
      meaning: json['meaning'] as String? ?? '',
      example: json['example'] as String? ?? '',
      commonMistakes: (json['commonMistakes'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() => {
        'word': word,
        'meaning': meaning,
        'example': example,
        'commonMistakes': commonMistakes,
      };
}

class LessonContent {
  final String id;
  final String title;
  final String chapter;
  final String type; // درس، حکایت، شعر، روان‌خوانی، ستایش، نیایش
  final String text;
  final List<HardWord> hardWords;

  const LessonContent({
    required this.id,
    required this.title,
    required this.chapter,
    required this.type,
    required this.text,
    required this.hardWords,
  });

  factory LessonContent.fromJson(Map<String, dynamic> json) {
    return LessonContent(
      id: json['id'] as String,
      title: json['title'] as String,
      chapter: json['chapter'] as String,
      type: json['type'] as String,
      text: json['text'] as String? ?? '',
      hardWords: (json['hardWords'] as List<dynamic>?)
              ?.map((e) => HardWord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class Chapter {
  final String id;
  final String title;
  final List<LessonContent> lessons;

  const Chapter({
    required this.id,
    required this.title,
    required this.lessons,
  });
}
