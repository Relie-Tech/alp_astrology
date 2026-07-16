import 'alp_dasha_level.dart';

/// One contiguous ALP dasha interval in the nested hierarchy.
class AlpDashaBlock {
  /// Creates [AlpDashaBlock].
  const AlpDashaBlock({
    required this.level,
    required this.sequence,
    required this.startTime,
    required this.endTime,
    this.children = const <AlpDashaBlock>[],
  });

  /// Hierarchy level of this block.
  final AlpDashaLevel level;

  /// Zero-based index among siblings at the same level under one parent.
  final int sequence;

  /// Inclusive interval start.
  final DateTime startTime;

  /// Exclusive interval end (matches [AlpTimeWindow.endTime] convention).
  final DateTime endTime;

  /// Nested subdivision blocks (empty at [AlpDashaLevel.deham]).
  final List<AlpDashaBlock> children;

  /// Elapsed microseconds inside this block.
  int get durationMicroseconds => endTime.difference(startTime).inMicroseconds;

  /// Whether this block has nested children.
  bool get isLeaf => children.isEmpty;

  /// Depth alias for convenience.
  int get depth => level.depth;
}

/// Flattened view of one block with its path from the pada root.
class AlpDashaTimelineEntry {
  /// Creates [AlpDashaTimelineEntry].
  const AlpDashaTimelineEntry({
    required this.level,
    required this.sequence,
    required this.startTime,
    required this.endTime,
    required this.path,
    required this.depth,
  });

  /// Block level.
  final AlpDashaLevel level;

  /// Sequence within parent.
  final int sequence;

  /// Interval start.
  final DateTime startTime;

  /// Interval end.
  final DateTime endTime;

  /// Sequence indices from the first bhukti down to this node.
  final List<int> path;

  /// One-based depth (1 = Pada … 6 = Deham).
  final int depth;

  /// Dot-separated path label, e.g. `2.4.1.7.3.5`.
  String get pathLabel => path.join('.');
}

/// Hierarchical and flat views of the ALP dasha timeline for one pada window.
class AlpDashaTimeline {
  /// Creates [AlpDashaTimeline].
  const AlpDashaTimeline({
    required this.padaIndex,
    required this.root,
    required this.allBlocks,
    required this.leafBlocks,
  });

  /// Pada index from the source [AlpTimeWindow].
  final int padaIndex;

  /// Level-1 pada root with nested children down to deham leaves.
  final AlpDashaBlock root;

  /// Pre-order flattened list of every block in the tree.
  final List<AlpDashaTimelineEntry> allBlocks;

  /// Flat list of level-6 deham blocks only.
  final List<AlpDashaTimelineEntry> leafBlocks;

  /// Total deham (level-6) blocks in this pada window.
  int get dehamCount => leafBlocks.length;
}
