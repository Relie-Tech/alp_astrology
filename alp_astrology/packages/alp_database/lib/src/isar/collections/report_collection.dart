import 'package:isar/isar.dart';

part 'report_collection.g.dart';

/// Local Isar collection for generated report metadata.
@collection
class ReportCollection {
  /// Isar auto-increment id.
  Id id = Isar.autoIncrement;

  /// External report identifier.
  late String reportId;

  /// Related client identifier.
  late String clientId;

  /// Optional related horoscope identifier.
  String? horoscopeId;

  /// Report type (summary/detailed/etc).
  late String reportType;

  /// Report title.
  late String title;

  /// Report format (pdf/json/html).
  late String format;

  /// Local storage path.
  late String storagePath;

  /// Optional content hash.
  String? contentHash;

  /// Generation timestamp.
  late DateTime generatedAt;
}
