import 'package:flutter/material.dart';

import '../../theme/alp_brand_colors.dart';

/// Surface behind gradient [AlpGradientWord] text.
enum AlpBrandTextSurface {
  /// Light cards, tables, and panels.
  light,

  /// Orange gradient backgrounds (app bar, dasha strip).
  gradientBackground,
}

/// Renders [text] with the ju theme gradient (e.g. Rule chart titles).
class AlpGradientText extends StatelessWidget {
  const AlpGradientText({
    required this.text,
    required this.style,
    this.gradient = AlpBrandColors.primaryGradient,
    this.textAlign,
    this.maxLines,
    super.key,
  });

  final String text;
  final TextStyle style;
  final Gradient gradient;
  final TextAlign? textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => gradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: Text(
        text,
        textAlign: textAlign,
        maxLines: maxLines,
        style: style.copyWith(color: Colors.white),
      ),
    );
  }
}

/// Renders the brand token **ALP** with the ju theme gradient.
class AlpGradientWord extends StatelessWidget {
  const AlpGradientWord({
    required this.style,
    this.surface = AlpBrandTextSurface.light,
    super.key,
  });

  final TextStyle style;
  final AlpBrandTextSurface surface;

  static const LinearGradient _onGradientSurface = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0xFFFFFFFF), Color(0xFFFFF3D6)],
  );

  @override
  Widget build(BuildContext context) {
    final gradient = surface == AlpBrandTextSurface.gradientBackground
        ? _onGradientSurface
        : AlpBrandColors.primaryGradient;

    return AlpGradientText(
      text: 'ALP',
      style: style,
      gradient: gradient,
    );
  }
}

/// Text that highlights every **ALP** token with [AlpGradientWord].
class AlpHighlightText extends StatelessWidget {
  const AlpHighlightText({
    required this.text,
    required this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.surface = AlpBrandTextSurface.light,
    super.key,
  });

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final AlpBrandTextSurface surface;

  static final RegExp _alpPattern = RegExp('ALP');

  @override
  Widget build(BuildContext context) {
    if (!_alpPattern.hasMatch(text)) {
      return Text(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
    }

    final spans = <InlineSpan>[];
    var start = 0;
    for (final match in _alpPattern.allMatches(text)) {
      if (match.start > start) {
        spans.add(
          TextSpan(
            text: text.substring(start, match.start),
            style: style,
          ),
        );
      }
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: AlpGradientWord(
            style: style,
            surface: surface,
          ),
        ),
      );
      start = match.end;
    }
    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start), style: style));
    }

    return Text.rich(
      TextSpan(children: spans),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// App bar title helper — gradient **ALP** on orange bars, plain title otherwise.
class AlpBrandedTitle extends StatelessWidget {
  const AlpBrandedTitle({
    required this.title,
    required this.style,
    super.key,
  });

  final String title;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    if (!title.contains('ALP')) {
      return Text(title, style: style);
    }

    return AlpHighlightText(
      text: title,
      style: style,
      surface: AlpBrandTextSurface.gradientBackground,
    );
  }
}
