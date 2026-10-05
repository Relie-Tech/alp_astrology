import 'dart:io';

/// Locates a built `sweph` native library for local tests and console runners.
class SwephNativeLibraryLocator {
  const SwephNativeLibraryLocator._();

  /// Returns the first existing `sweph` library path, or `null` when not found.
  static String? locate() {
    final isWeb = identical(0, 0.0);
    if (isWeb) return null;
    
    if (!Platform.isWindows && !Platform.isLinux && !Platform.isMacOS) {
      return null;
    }

    final fileName = _libraryFileName();
    for (final root in _searchRoots()) {
      for (final relative in _candidateRelativePaths(fileName)) {
        final candidate = '${root.path}${Platform.pathSeparator}$relative';
        if (File(candidate).existsSync()) {
          return candidate;
        }
      }
    }

    return null;
  }

  static Iterable<Directory> _searchRoots() sync* {
    var current = Directory.current;
    while (true) {
      yield current;
      final parent = current.parent;
      if (parent.path == current.path) {
        break;
      }
      current = parent;
    }
  }

  static String _libraryFileName() {
    if (Platform.isWindows) {
      return 'sweph.dll';
    }
    if (Platform.isLinux) {
      return 'libsweph.so';
    }
    return 'libsweph.dylib';
  }

  static List<String> _candidateRelativePaths(String fileName) {
    return <String>[
      fileName,
      'build${Platform.pathSeparator}windows${Platform.pathSeparator}x64${Platform.pathSeparator}runner${Platform.pathSeparator}Debug${Platform.pathSeparator}$fileName',
      'build${Platform.pathSeparator}windows${Platform.pathSeparator}x64${Platform.pathSeparator}runner${Platform.pathSeparator}Release${Platform.pathSeparator}$fileName',
      'apps${Platform.pathSeparator}mobile_app${Platform.pathSeparator}build${Platform.pathSeparator}windows${Platform.pathSeparator}x64${Platform.pathSeparator}runner${Platform.pathSeparator}Debug${Platform.pathSeparator}$fileName',
      'apps${Platform.pathSeparator}mobile_app${Platform.pathSeparator}build${Platform.pathSeparator}windows${Platform.pathSeparator}x64${Platform.pathSeparator}runner${Platform.pathSeparator}Release${Platform.pathSeparator}$fileName',
    ];
  }
}
