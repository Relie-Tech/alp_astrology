import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/alp_brand_colors.dart';

/// Image paths for [alp_mobile_app].
///
/// Assets resolve differently depending on how the app is launched:
/// - Root runner (`alp`): `packages/alp_mobile_app/assets/...`
/// - Direct (`mobile_app`): `assets/...`
abstract final class AlpAssets {
  static const String packageName = 'alp_mobile_app';

  static const String logo = 'assets/images/alp_logo.png';
  static const String founder = 'assets/images/founder.JPG';

  /// Resolves whether [asset] is bundled under [packageName] or the app root.
  static Future<({String? package, bool found})> resolveAsset(String asset) async {
    try {
      await rootBundle.load(asset);
      return (package: null, found: true);
    } catch (_) {
      // Fall through.
    }
    try {
      await rootBundle.load('packages/$packageName/$asset');
      return (package: packageName, found: true);
    } catch (_) {
      return (package: null, found: false);
    }
  }

  /// Loads a text asset from app root or package (same rules as [resolveAsset]).
  static Future<String> loadString(String asset) async {
    try {
      return await rootBundle.loadString(asset);
    } catch (_) {
      return rootBundle.loadString('packages/$packageName/$asset');
    }
  }
}

/// ALP logo with automatic fallback for root vs direct app runs.
class AlpLogoImage extends StatefulWidget {
  const AlpLogoImage({
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.errorIconSize,
    super.key,
  });

  final double? width;
  final double? height;
  final BoxFit fit;
  final double? errorIconSize;

  @override
  State<AlpLogoImage> createState() => _AlpLogoImageState();
}

class _AlpLogoImageState extends State<AlpLogoImage> {
  late final Future<({String? package, bool found})> _assetFuture =
      AlpAssets.resolveAsset(AlpAssets.logo);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<({String? package, bool found})>(
      future: _assetFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SizedBox(
            width: widget.width,
            height: widget.height,
          );
        }

        final resolved = snapshot.data!;
        if (!resolved.found) {
          return _logoIconFallback();
        }

        return Image.asset(
          AlpAssets.logo,
          package: resolved.package,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stackTrace) => _logoIconFallback(),
        );
      },
    );
  }

  Widget _logoIconFallback() {
    final iconSize =
        widget.errorIconSize ?? (widget.width ?? widget.height ?? 48) * 0.48;
    return Icon(
      Icons.auto_awesome,
      size: iconSize,
      color: AlpBrandColors.primary,
    );
  }
}

/// Founder photo with automatic fallback for root vs direct app runs.
class AlpFounderImage extends StatefulWidget {
  const AlpFounderImage({
    required this.width,
    required this.height,
    this.fit = BoxFit.cover,
    this.errorBuilder,
    super.key,
  });

  final double width;
  final double height;
  final BoxFit fit;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;

  @override
  State<AlpFounderImage> createState() => _AlpFounderImageState();
}

class _AlpFounderImageState extends State<AlpFounderImage> {
  late final Future<({String? package, bool found})> _assetFuture =
      AlpAssets.resolveAsset(AlpAssets.founder);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<({String? package, bool found})>(
      future: _assetFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SizedBox(width: widget.width, height: widget.height);
        }

        final resolved = snapshot.data!;
        if (!resolved.found) {
          return widget.errorBuilder?.call(context, 'missing', StackTrace.current) ??
              SizedBox(width: widget.width, height: widget.height);
        }

        return Image.asset(
          AlpAssets.founder,
          package: resolved.package,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          errorBuilder: widget.errorBuilder ??
              (context, error, stackTrace) {
                return SizedBox(width: widget.width, height: widget.height);
              },
        );
      },
    );
  }
}
