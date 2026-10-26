/// Represents a single video lesson in the ALP Training curriculum.
class TrainingLesson {
  const TrainingLesson({
    required this.id,
    required this.lessonNumber,
    required this.titleTamil,
    required this.titleEnglish,
    required this.videoId,
  });

  final int id;
  final int lessonNumber;
  final String titleTamil;
  final String titleEnglish;
  final String videoId;

  factory TrainingLesson.fromJson(Map<String, dynamic> json) {
    return TrainingLesson(
      id: json['id'] as int,
      lessonNumber: json['lessonNumber'] as int,
      titleTamil: json['titleTamil'] as String? ?? 'பாடம் ${json['lessonNumber']}',
      titleEnglish: json['titleEnglish'] as String? ?? 'Lesson ${json['lessonNumber']}',
      videoId: (json['videoId'] as String? ?? '').trim(),
    );
  }

  String titleFor(String languageCode) {
    return languageCode == 'en' ? titleEnglish : titleTamil;
  }
}
