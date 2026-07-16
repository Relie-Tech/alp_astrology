import 'package:intl/intl.dart';

/// Shared dasha date/time display formats.
abstract final class DashaDateFormats {
  /// Hierarchy list rows and hero summary.
  static final DateFormat listRow = DateFormat('dd-MMM-yyyy HH:mm');

  /// Period detail bottom sheet.
  static final DateFormat detail = DateFormat('dd-MMM-yyyy HH:mm:ss');
}
