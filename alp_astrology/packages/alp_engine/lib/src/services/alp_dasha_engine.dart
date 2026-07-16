import '../models/alp_dasha_block.dart';
import '../models/alp_dasha_level.dart';
import '../models/alp_time_window.dart';
import 'alp_boundary_engine.dart';

/// Recursive 6-level ALP dasha timeline generator anchored to [AlpTimeWindow].
class AlpDashaEngine {
  /// Creates [AlpDashaEngine].
  const AlpDashaEngine();

  /// Builds the nested dasha tree and flat projections for [padaWindow].
  AlpDashaTimeline generate({required AlpTimeWindow padaWindow}) {
    AlpDashaDurations.assertInvariants();
    _validatePadaWindow(padaWindow);

    final root = AlpDashaBlock(
      level: AlpDashaLevel.pada,
      sequence: 0,
      startTime: padaWindow.startTime,
      endTime: padaWindow.endTime,
      children: _subdivide(
        parentStart: padaWindow.startTime,
        parentEnd: padaWindow.endTime,
        level: AlpDashaLevel.bhukti,
      ),
    );

    final allBlocks = <AlpDashaTimelineEntry>[];
    final leafBlocks = <AlpDashaTimelineEntry>[];
    _collectEntries(
      block: root,
      path: const <int>[],
      allBlocks: allBlocks,
      leafBlocks: leafBlocks,
    );

    return AlpDashaTimeline(
      padaIndex: padaWindow.padaIndex,
      root: root,
      allBlocks: allBlocks,
      leafBlocks: leafBlocks,
    );
  }

  void _validatePadaWindow(AlpTimeWindow padaWindow) {
    if (!padaWindow.endTime.isAfter(padaWindow.startTime)) {
      throw ArgumentError(
        'AlpTimeWindow endTime must be after startTime.',
      );
    }

    final spanSeconds = padaWindow.padaSpanSeconds;
    if (spanSeconds <= 0) {
      throw ArgumentError(
        'AlpTimeWindow span must be positive; got $spanSeconds seconds.',
      );
    }
  }

  List<AlpDashaBlock> _subdivide({
    required DateTime parentStart,
    required DateTime parentEnd,
    required AlpDashaLevel level,
  }) {
    if (level == AlpDashaLevel.deham) {
      return _subdivideDeham(
        parentStart: parentStart,
        parentEnd: parentEnd,
      );
    }

    return _subdivideNineFold(
      parentStart: parentStart,
      parentEnd: parentEnd,
      level: level,
    );
  }

  /// Levels 2–5 always emit exactly nine equal structural blocks per parent.
  List<AlpDashaBlock> _subdivideNineFold({
    required DateTime parentStart,
    required DateTime parentEnd,
    required AlpDashaLevel level,
  }) {
    final blockDuration = AlpDashaDurations.forLevel(level);
    final childLevel = level.childLevel!;
    final blocks = <AlpDashaBlock>[];
    var cursor = parentStart;

    for (var sequence = 0; sequence < AlpDashaDurations.childrenPerParent; sequence++) {
      final isLast = sequence == AlpDashaDurations.childrenPerParent - 1;
      final blockEnd = isLast ? parentEnd : cursor.add(blockDuration);

      final children = childLevel == AlpDashaLevel.deham
          ? _subdivideDeham(parentStart: cursor, parentEnd: blockEnd)
          : _subdivide(
              parentStart: cursor,
              parentEnd: blockEnd,
              level: childLevel,
            );

      blocks.add(
        AlpDashaBlock(
          level: level,
          sequence: sequence,
          startTime: cursor,
          endTime: blockEnd,
          children: children,
        ),
      );

      cursor = blockEnd;
    }

    return blocks;
  }

  /// Level 6 — ten-minute chunks; final chunk may be shorter than 10 minutes.
  List<AlpDashaBlock> _subdivideDeham({
    required DateTime parentStart,
    required DateTime parentEnd,
  }) {
    const blockDuration = AlpDashaDurations.deham;
    final blocks = <AlpDashaBlock>[];
    var cursor = parentStart;
    var sequence = 0;

    while (cursor.isBefore(parentEnd)) {
      final blockEnd = _nextBoundary(
        cursor: cursor,
        blockDuration: blockDuration,
        parentEnd: parentEnd,
      );

      blocks.add(
        AlpDashaBlock(
          level: AlpDashaLevel.deham,
          sequence: sequence,
          startTime: cursor,
          endTime: blockEnd,
          children: const <AlpDashaBlock>[],
        ),
      );

      cursor = blockEnd;
      sequence++;
    }

    return blocks;
  }

  /// Advances [cursor] by [blockDuration], clamping to [parentEnd].
  DateTime _nextBoundary({
    required DateTime cursor,
    required Duration blockDuration,
    required DateTime parentEnd,
  }) {
    final unclamped = cursor.add(blockDuration);
    return unclamped.isAfter(parentEnd) ? parentEnd : unclamped;
  }

  void _collectEntries({
    required AlpDashaBlock block,
    required List<int> path,
    required List<AlpDashaTimelineEntry> allBlocks,
    required List<AlpDashaTimelineEntry> leafBlocks,
  }) {
    final entryPath = block.level == AlpDashaLevel.pada
        ? path
        : [...path, block.sequence];

    final entry = AlpDashaTimelineEntry(
      level: block.level,
      sequence: block.sequence,
      startTime: block.startTime,
      endTime: block.endTime,
      path: entryPath,
      depth: block.level.depth,
    );

    allBlocks.add(entry);

    if (block.isLeaf) {
      if (block.level == AlpDashaLevel.deham) {
        leafBlocks.add(entry);
      }
      return;
    }

    for (final child in block.children) {
      _collectEntries(
        block: child,
        path: entryPath,
        allBlocks: allBlocks,
        leafBlocks: leafBlocks,
      );
    }
  }
}
