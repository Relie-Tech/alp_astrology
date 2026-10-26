import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../shared/assets/alp_assets.dart';
import '../models/training_lesson.dart';

class TrainingLessonsRepository {
  static const List<String> _candidateAssetPaths = [
    'assets/data/training_lessons.json',
    'packages/alp_mobile_app/assets/data/training_lessons.json',
    'alp_astrology/apps/mobile_app/assets/data/training_lessons.json',
  ];

  List<TrainingLesson>? _cachedLessons;

  Future<List<TrainingLesson>> loadLessons() async {
    if (_cachedLessons != null && _cachedLessons!.isNotEmpty) {
      return _cachedLessons!;
    }

    // 1. Try loading via AlpAssets.loadString
    try {
      final jsonString = await AlpAssets.loadString('assets/data/training_lessons.json');
      final rawList = jsonDecode(jsonString) as List<dynamic>;
      final lessons = rawList
          .map((item) => TrainingLesson.fromJson(item as Map<String, dynamic>))
          .toList();
      lessons.sort((a, b) => a.lessonNumber.compareTo(b.lessonNumber));
      if (lessons.isNotEmpty) {
        _cachedLessons = lessons;
        return lessons;
      }
    } catch (e) {
      debugPrint('AlpAssets.loadString fallback: $e');
    }

    // 2. Try candidate asset paths
    for (final path in _candidateAssetPaths) {
      try {
        final jsonString = await AlpAssets.loadString(path);
        final rawList = jsonDecode(jsonString) as List<dynamic>;
        final lessons = rawList
            .map((item) => TrainingLesson.fromJson(item as Map<String, dynamic>))
            .toList();
        lessons.sort((a, b) => a.lessonNumber.compareTo(b.lessonNumber));
        if (lessons.isNotEmpty) {
          _cachedLessons = lessons;
          return lessons;
        }
      } catch (_) {
        // Try next
      }
    }

    // 3. Fail-safe embedded catalog (ensures 64 lessons always load anywhere)
    _cachedLessons = List<TrainingLesson>.unmodifiable(_embeddedLessons);
    return _cachedLessons!;
  }

  static final List<TrainingLesson> _embeddedLessons = [
    const TrainingLesson(id: 1, lessonNumber: 1, titleTamil: 'பயிற்சி பாடம் 1', titleEnglish: 'Lesson 1', videoId: 'Wb7bUv9m45c'),
    const TrainingLesson(id: 2, lessonNumber: 2, titleTamil: 'பயிற்சி பாடம் 2', titleEnglish: 'Lesson 2', videoId: 'YQKC29wy4pc'),
    const TrainingLesson(id: 3, lessonNumber: 3, titleTamil: 'பயிற்சி பாடம் 3', titleEnglish: 'Lesson 3', videoId: 'UwpDYCvtDi8'),
    const TrainingLesson(id: 4, lessonNumber: 4, titleTamil: 'பயிற்சி பாடம் 4', titleEnglish: 'Lesson 4', videoId: 'WBtqYtNrNfE'),
    const TrainingLesson(id: 5, lessonNumber: 5, titleTamil: 'பயிற்சி பாடம் 5', titleEnglish: 'Lesson 5', videoId: 'WolyXC1F0As'),
    const TrainingLesson(id: 6, lessonNumber: 6, titleTamil: 'பயிற்சி பாடம் 6', titleEnglish: 'Lesson 6', videoId: '2rZwNv89SHA'),
    const TrainingLesson(id: 7, lessonNumber: 7, titleTamil: 'பயிற்சி பாடம் 7', titleEnglish: 'Lesson 7', videoId: 'ueMlwjopuRw'),
    const TrainingLesson(id: 8, lessonNumber: 8, titleTamil: 'பயிற்சி பாடம் 8', titleEnglish: 'Lesson 8', videoId: '4QQSHpeN01U'),
    const TrainingLesson(id: 9, lessonNumber: 9, titleTamil: 'பயிற்சி பாடம் 9', titleEnglish: 'Lesson 9', videoId: 'TCpHnRz7Vg4'),
    const TrainingLesson(id: 10, lessonNumber: 10, titleTamil: 'பயிற்சி பாடம் 10', titleEnglish: 'Lesson 10', videoId: 'utPqIi14hAw'),
    const TrainingLesson(id: 11, lessonNumber: 11, titleTamil: 'பயிற்சி பாடம் 11', titleEnglish: 'Lesson 11', videoId: 'WGDB8HgGe5Y'),
    const TrainingLesson(id: 12, lessonNumber: 12, titleTamil: 'பயிற்சி பாடம் 12', titleEnglish: 'Lesson 12', videoId: 'q4sDGxPeyq4'),
    const TrainingLesson(id: 13, lessonNumber: 13, titleTamil: 'பயிற்சி பாடம் 13', titleEnglish: 'Lesson 13', videoId: 'v_z_RSP1Gic'),
    const TrainingLesson(id: 14, lessonNumber: 14, titleTamil: 'பயிற்சி பாடம் 14', titleEnglish: 'Lesson 14', videoId: 'Qjo9IQlPy-Q'),
    const TrainingLesson(id: 15, lessonNumber: 15, titleTamil: 'பயிற்சி பாடம் 15', titleEnglish: 'Lesson 15', videoId: 'QhbitqTj4y8'),
    const TrainingLesson(id: 16, lessonNumber: 16, titleTamil: 'பயிற்சி பாடம் 16', titleEnglish: 'Lesson 16', videoId: 'RxEJzj0xhPA'),
    const TrainingLesson(id: 17, lessonNumber: 17, titleTamil: 'பயிற்சி பாடம் 17', titleEnglish: 'Lesson 17', videoId: 'GMK5MIel1xE'),
    const TrainingLesson(id: 18, lessonNumber: 18, titleTamil: 'பயிற்சி பாடம் 18', titleEnglish: 'Lesson 18', videoId: 'mwVnvoEydtU'),
    const TrainingLesson(id: 19, lessonNumber: 19, titleTamil: 'பயிற்சி பாடம் 19', titleEnglish: 'Lesson 19', videoId: 'kFal6nCM9KQ'),
    const TrainingLesson(id: 20, lessonNumber: 20, titleTamil: 'பயிற்சி பாடம் 20', titleEnglish: 'Lesson 20', videoId: 'K_K-GTdQ8cc'),
    const TrainingLesson(id: 21, lessonNumber: 21, titleTamil: 'பயிற்சி பாடம் 21', titleEnglish: 'Lesson 21', videoId: '-ywNv3elL2w'),
    const TrainingLesson(id: 22, lessonNumber: 22, titleTamil: 'பயிற்சி பாடம் 22', titleEnglish: 'Lesson 22', videoId: 'WNwj0Vynjpc'),
    const TrainingLesson(id: 23, lessonNumber: 23, titleTamil: 'பயிற்சி பாடம் 23', titleEnglish: 'Lesson 23', videoId: '_FiPV-9mk70'),
    const TrainingLesson(id: 24, lessonNumber: 24, titleTamil: 'பயிற்சி பாடம் 24', titleEnglish: 'Lesson 24', videoId: 'bSz-4OSghNw'),
    const TrainingLesson(id: 25, lessonNumber: 25, titleTamil: 'பயிற்சி பாடம் 25', titleEnglish: 'Lesson 25', videoId: '3GHd0Q4IvUo'),
    const TrainingLesson(id: 26, lessonNumber: 26, titleTamil: 'பயிற்சி பாடம் 26', titleEnglish: 'Lesson 26', videoId: 'SeC7-BJkWos'),
    const TrainingLesson(id: 27, lessonNumber: 27, titleTamil: 'பயிற்சி பாடம் 27', titleEnglish: 'Lesson 27', videoId: 'hGDMotA9c6w'),
    const TrainingLesson(id: 28, lessonNumber: 28, titleTamil: 'பயிற்சி பாடம் 28', titleEnglish: 'Lesson 28', videoId: 'WBJrKZAvcB0'),
    const TrainingLesson(id: 29, lessonNumber: 29, titleTamil: 'பயிற்சி பாடம் 29', titleEnglish: 'Lesson 29', videoId: 'zHsEbL7m2zg'),
    const TrainingLesson(id: 30, lessonNumber: 30, titleTamil: 'பயிற்சி பாடம் 30', titleEnglish: 'Lesson 30', videoId: 'AvGSbvgPRxU'),
    const TrainingLesson(id: 31, lessonNumber: 31, titleTamil: 'பயிற்சி பாடம் 31', titleEnglish: 'Lesson 31', videoId: 'iucvEhAnlaI'),
    const TrainingLesson(id: 32, lessonNumber: 32, titleTamil: 'பயிற்சி பாடம் 32', titleEnglish: 'Lesson 32', videoId: 'A6S8dpfo7UY'),
    const TrainingLesson(id: 33, lessonNumber: 33, titleTamil: 'பயிற்சி பாடம் 33', titleEnglish: 'Lesson 33', videoId: '1mO42pK6fOY'),
    const TrainingLesson(id: 34, lessonNumber: 34, titleTamil: 'பயிற்சி பாடம் 34', titleEnglish: 'Lesson 34', videoId: 'AP7C2DzyU2g'),
    const TrainingLesson(id: 35, lessonNumber: 35, titleTamil: 'பயிற்சி பாடம் 35', titleEnglish: 'Lesson 35', videoId: '0oy5wuVacnw'),
    const TrainingLesson(id: 36, lessonNumber: 36, titleTamil: 'பயிற்சி பாடம் 36', titleEnglish: 'Lesson 36', videoId: '3AVH4l_u1IY'),
    const TrainingLesson(id: 37, lessonNumber: 37, titleTamil: 'பயிற்சி பாடம் 37', titleEnglish: 'Lesson 37', videoId: 'MXag0w7OBk8'),
    const TrainingLesson(id: 38, lessonNumber: 38, titleTamil: 'பயிற்சி பாடம் 38', titleEnglish: 'Lesson 38', videoId: '_OXXTGpEN5w'),
    const TrainingLesson(id: 39, lessonNumber: 39, titleTamil: 'பயிற்சி பாடம் 39', titleEnglish: 'Lesson 39', videoId: 'xDgsuqLyDUQ'),
    const TrainingLesson(id: 40, lessonNumber: 40, titleTamil: 'பயிற்சி பாடம் 40', titleEnglish: 'Lesson 40', videoId: 'b4ldBjj2t7M'),
    const TrainingLesson(id: 41, lessonNumber: 41, titleTamil: 'பயிற்சி பாடம் 41', titleEnglish: 'Lesson 41', videoId: 'ww5Ykz7UBH4'),
    const TrainingLesson(id: 42, lessonNumber: 42, titleTamil: 'பயிற்சி பாடம் 42', titleEnglish: 'Lesson 42', videoId: 'sN3jolATxBY'),
    const TrainingLesson(id: 43, lessonNumber: 43, titleTamil: 'பயிற்சி பாடம் 43', titleEnglish: 'Lesson 43', videoId: 'w0jEQOgtHac'),
    const TrainingLesson(id: 44, lessonNumber: 44, titleTamil: 'பயிற்சி பாடம் 44', titleEnglish: 'Lesson 44', videoId: 'k4oN7ICBIG8'),
    const TrainingLesson(id: 45, lessonNumber: 45, titleTamil: 'பயிற்சி பாடம் 45', titleEnglish: 'Lesson 45', videoId: 'bEKuPX4_FQo'),
    const TrainingLesson(id: 46, lessonNumber: 46, titleTamil: 'பயிற்சி பாடம் 46', titleEnglish: 'Lesson 46', videoId: 'naT24oBOKME'),
    const TrainingLesson(id: 47, lessonNumber: 47, titleTamil: 'பயிற்சி பாடம் 47', titleEnglish: 'Lesson 47', videoId: '_aShtZEeL24'),
    const TrainingLesson(id: 48, lessonNumber: 48, titleTamil: 'பயிற்சி பாடம் 48', titleEnglish: 'Lesson 48', videoId: 'ZDsngMK0SWw'),
    const TrainingLesson(id: 49, lessonNumber: 49, titleTamil: 'பயிற்சி பாடம் 49', titleEnglish: 'Lesson 49', videoId: 'XG19P-zXkWc'),
    const TrainingLesson(id: 50, lessonNumber: 50, titleTamil: 'பயிற்சி பாடம் 50', titleEnglish: 'Lesson 50', videoId: 'zfpQ55JRNEc'),
    const TrainingLesson(id: 51, lessonNumber: 51, titleTamil: 'பயிற்சி பாடம் 51', titleEnglish: 'Lesson 51', videoId: 'f8bjl7CwOm4'),
    const TrainingLesson(id: 52, lessonNumber: 52, titleTamil: 'பயிற்சி பாடம் 52', titleEnglish: 'Lesson 52', videoId: 'zZcT_weD-b0'),
    const TrainingLesson(id: 53, lessonNumber: 53, titleTamil: 'பயிற்சி பாடம் 53', titleEnglish: 'Lesson 53', videoId: 'JLHBMHtyruU'),
    const TrainingLesson(id: 54, lessonNumber: 54, titleTamil: 'பயிற்சி பாடம் 54', titleEnglish: 'Lesson 54', videoId: 'zkeRnnQleHM'),
    const TrainingLesson(id: 55, lessonNumber: 55, titleTamil: 'பயிற்சி பாடம் 55', titleEnglish: 'Lesson 55', videoId: 'U06ZGmqUGM8'),
    const TrainingLesson(id: 56, lessonNumber: 56, titleTamil: 'பயிற்சி பாடம் 56', titleEnglish: 'Lesson 56', videoId: 'ZNtRZsUX6PQ'),
    const TrainingLesson(id: 57, lessonNumber: 57, titleTamil: 'பயிற்சி பாடம் 57', titleEnglish: 'Lesson 57', videoId: 'UrfP8nWc3oI'),
    const TrainingLesson(id: 58, lessonNumber: 58, titleTamil: 'பயிற்சி பாடம் 58', titleEnglish: 'Lesson 58', videoId: 'uG4b18DmgKE'),
    const TrainingLesson(id: 59, lessonNumber: 59, titleTamil: 'பயிற்சி பாடம் 59', titleEnglish: 'Lesson 59', videoId: 'rx9Fi3fOlbM'),
    const TrainingLesson(id: 60, lessonNumber: 60, titleTamil: 'பயிற்சி பாடம் 60', titleEnglish: 'Lesson 60', videoId: 'zjc9L1OibFk'),
    const TrainingLesson(id: 61, lessonNumber: 61, titleTamil: 'பயிற்சி பாடம் 61', titleEnglish: 'Lesson 61', videoId: 'R3iDus46kQw'),
    const TrainingLesson(id: 62, lessonNumber: 62, titleTamil: 'பயிற்சி பாடம் 62', titleEnglish: 'Lesson 62', videoId: '4bMyOHiG8fY'),
    const TrainingLesson(id: 63, lessonNumber: 63, titleTamil: 'பயிற்சி பாடம் 63', titleEnglish: 'Lesson 63', videoId: 'bsUwYM6wkm0'),
    const TrainingLesson(id: 64, lessonNumber: 64, titleTamil: 'பயிற்சி பாடம் 64', titleEnglish: 'Lesson 64', videoId: '2ZIncwIIX9k'),
  ];
}
