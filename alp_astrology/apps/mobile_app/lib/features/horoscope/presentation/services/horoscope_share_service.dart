import 'dart:developer' as developer;
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';
import '../widgets/horoscope_share_report.dart';

/// Captures the Kundali report as a PNG and opens the system share sheet.
abstract final class HoroscopeShareService {
  static Future<void> shareKundaliReport({
    required BuildContext context,
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required bool isEnglish,
    required bool showRasiPlanetDegrees,
    required bool showAlpDurationRanges,
  }) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          isEnglish ? 'Preparing share image…' : 'பகிர்வு படம் தயாராகிறது…',
        ),
        duration: const Duration(seconds: 2),
      ),
    );

    try {
      final bytes = await _captureReportPng(
        context: context,
        result: result,
        birthDetails: birthDetails,
        eventMoment: eventMoment,
        isEnglish: isEnglish,
        showRasiPlanetDegrees: showRasiPlanetDegrees,
        showAlpDurationRanges: showAlpDurationRanges,
      );
      if (bytes == null || bytes.isEmpty) {
        throw StateError('empty kundali image bytes');
      }

      final dir = await getTemporaryDirectory();
      final safeName = result.clientName
          .trim()
          .replaceAll(RegExp(r'[^\w\-]+'), '_')
          .toLowerCase();
      final fileName =
          'alp_kundali_${safeName.isEmpty ? 'report' : safeName}.png';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);

      if (!context.mounted) {
        return;
      }

      messenger?.hideCurrentSnackBar();

      // Avoid invalid iPad/tablet share anchors.
      Rect? origin;
      final box = context.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize && box.size.longestSide > 0) {
        origin = box.localToGlobal(Offset.zero) & box.size;
      }

      await Share.shareXFiles(
        <XFile>[XFile(file.path, mimeType: 'image/png')],
        subject: isEnglish ? 'ALP Kundali' : 'ALP குண்டலி',
        text: isEnglish
            ? 'ALP Astrology — Kundali for ${result.clientName}'
            : 'ALP Astrology — ${result.clientName} குண்டலி',
        sharePositionOrigin: origin,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Kundali share failed',
        name: 'HoroscopeShareService',
        error: error,
        stackTrace: stackTrace,
      );
      if (!context.mounted) {
        return;
      }
      messenger?.hideCurrentSnackBar();
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            isEnglish
                ? 'Unable to share kundali image.'
                : 'குண்டலி படத்தை பகிர முடியவில்லை.',
          ),
        ),
      );
    }
  }

  static Future<Uint8List?> _captureReportPng({
    required BuildContext context,
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required bool isEnglish,
    required bool showRasiPlanetDegrees,
    required bool showAlpDurationRanges,
  }) async {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      return null;
    }

    final boundaryKey = GlobalKey();
    final width = MediaQuery.sizeOf(context).width.clamp(360.0, 720.0);

    // Must stay slightly visible: Opacity(0) skips painting, so toImage fails.
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) {
        return Positioned(
          left: 0,
          top: 0,
          child: Opacity(
            opacity: 0.01,
            child: IgnorePointer(
              child: Material(
                color: Colors.white,
                elevation: 0,
                child: SizedBox(
                  width: width,
                  child: RepaintBoundary(
                    key: boundaryKey,
                    child: MediaQuery(
                      data: MediaQuery.of(overlayContext).copyWith(
                        size: Size(width, MediaQuery.sizeOf(overlayContext).height),
                      ),
                      child: HoroscopeShareReport(
                        result: result,
                        birthDetails: birthDetails,
                        eventMoment: eventMoment,
                        isEnglish: isEnglish,
                        showRasiPlanetDegrees: showRasiPlanetDegrees,
                        showAlpDurationRanges: showAlpDurationRanges,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);
    try {
      await WidgetsBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await WidgetsBinding.instance.endOfFrame;

      for (var attempt = 0; attempt < 5; attempt++) {
        final render = boundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
        if (render == null || !render.hasSize || render.size.isEmpty) {
          await Future<void>.delayed(const Duration(milliseconds: 80));
          await WidgetsBinding.instance.endOfFrame;
          continue;
        }

        try {
          final image = await render.toImage(pixelRatio: 2.5);
          try {
            final byteData =
                await image.toByteData(format: ui.ImageByteFormat.png);
            final bytes = byteData?.buffer.asUint8List();
            if (bytes != null && bytes.isNotEmpty) {
              return bytes;
            }
          } finally {
            image.dispose();
          }
        } catch (error, stackTrace) {
          developer.log(
            'Kundali capture attempt $attempt failed',
            name: 'HoroscopeShareService',
            error: error,
            stackTrace: stackTrace,
          );
        }

        await Future<void>.delayed(const Duration(milliseconds: 100));
        await WidgetsBinding.instance.endOfFrame;
      }
      return null;
    } finally {
      entry.remove();
    }
  }
}
