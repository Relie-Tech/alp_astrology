import '../models/alp_dasha_block.dart';
import '../utils/alp_dasha_lord_cycle.dart';
import 'alp_dasha_engine.dart';

/// Navagraha lord assignment for every block in an [AlpDashaTimeline].
abstract final class AlpDashaLordResolver {
  /// Maps each block in [timeline] to its Vimshottari-nested lord.
  static Map<AlpDashaBlock, String> lordsByBlock({
    required AlpDashaTimeline timeline,
    required double padaStartLongitude,
  }) {
    final padaLord =
        AlpDashaLordCycle.nakshatraLordAtLongitude(padaStartLongitude);
    final lords = <AlpDashaBlock, String>{};
    lords[timeline.root] = padaLord;
    _assignChildren(
      parent: timeline.root,
      parentLordIndex: AlpDashaLordCycle.indexOf(padaLord),
      lords: lords,
    );
    return lords;
  }

  /// Active chain from pada root down to the finest block containing [moment].
  static List<AlpDashaBlock> activeBlockChain({
    required AlpDashaTimeline timeline,
    required DateTime moment,
  }) {
    final chain = <AlpDashaBlock>[timeline.root];
    var cursor = timeline.root;

    while (true) {
      AlpDashaBlock? next;
      for (final child in cursor.children) {
        if (!_contains(child, moment)) {
          continue;
        }
        next = child;
        break;
      }
      if (next == null) {
        break;
      }
      chain.add(next);
      cursor = next;
    }

    return chain;
  }

  static void _assignChildren({
    required AlpDashaBlock parent,
    required int parentLordIndex,
    required Map<AlpDashaBlock, String> lords,
  }) {
    for (final child in parent.children) {
      final lord = AlpDashaLordCycle.lordAtOffset(parentLordIndex, child.sequence);
      lords[child] = lord;
      _assignChildren(
        parent: child,
        parentLordIndex: AlpDashaLordCycle.indexOf(lord),
        lords: lords,
      );
    }
  }

  static bool _contains(AlpDashaBlock block, DateTime moment) {
    return !moment.isBefore(block.startTime) && moment.isBefore(block.endTime);
  }
}
