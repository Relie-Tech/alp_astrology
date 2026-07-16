import '../models/alp_dasha_block.dart';
import '../models/alp_dasha_level.dart';
import '../utils/alp_dasha_lord_cycle.dart';
import 'alp_dasha_engine.dart';

/// Active ALP dasha lords at an instant within a generated [AlpDashaTimeline].
abstract final class AlpDashaPathResolver {
  /// Six-level breadcrumb: Pada (nakshatra lord) → Bhukti → … → Deham.
  ///
  /// Uses Vimshottari-ordered nine-fold nesting anchored to the pada nakshatra
  /// lord at [padaStartLongitude].
  static List<String> activeLordPath({
    required AlpDashaTimeline timeline,
    required DateTime moment,
    required double padaStartLongitude,
  }) {
    final padaLord =
        AlpDashaLordCycle.nakshatraLordAtLongitude(padaStartLongitude);
    final lords = <String>[padaLord];
    var parentLordIndex = AlpDashaLordCycle.indexOf(padaLord);

    final levels = <AlpDashaLevel>[
      AlpDashaLevel.bhukti,
      AlpDashaLevel.antaram,
      AlpDashaLevel.sookshmam,
      AlpDashaLevel.pranam,
      AlpDashaLevel.deham,
    ];

    AlpDashaBlock? cursor = timeline.root;

    for (final level in levels) {
      if (cursor == null) {
        break;
      }
      final block = _activeChildAt(cursor, moment, level);
      if (block == null) {
        break;
      }
      lords.add(
        AlpDashaLordCycle.lordAtOffset(parentLordIndex, block.sequence),
      );
      parentLordIndex = AlpDashaLordCycle.indexOf(lords.last);
      cursor = block;
    }

    return lords;
  }

  static AlpDashaBlock? _activeChildAt(
    AlpDashaBlock parent,
    DateTime moment,
    AlpDashaLevel level,
  ) {
    for (final child in parent.children) {
      if (child.level != level) {
        continue;
      }
      if (!_contains(child, moment)) {
        continue;
      }
      return child;
    }
    return null;
  }

  static bool _contains(AlpDashaBlock block, DateTime moment) {
    return !moment.isBefore(block.startTime) && moment.isBefore(block.endTime);
  }
}
