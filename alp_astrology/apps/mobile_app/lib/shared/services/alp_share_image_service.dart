import 'dart:developer' as developer;
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Captures a report widget as PNG and opens the system share sheet.
abstract final class AlpShareImageService {
  static Future<void> shareWidgetAsPng({
    required BuildContext context,
    required Widget report,
    required String fileName,
    required String subject,
    required String text,
    required bool isEnglish,
    String logName = 'AlpShareImageService',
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
      final bytes = await captureWidgetPng(context: context, report: report);
      if (bytes == null || bytes.isEmpty) {
        throw StateError('empty share image bytes');
      }

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);

      if (!context.mounted) {
        return;
      }

      messenger?.hideCurrentSnackBar();

      Rect? origin;
      final box = context.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize && box.size.longestSide > 0) {
        origin = box.localToGlobal(Offset.zero) & box.size;
      }

      await Share.shareXFiles(
        <XFile>[XFile(file.path, mimeType: 'image/png')],
        subject: subject,
        text: text,
        sharePositionOrigin: origin,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Share image failed',
        name: logName,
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
                ? 'Unable to share image.'
                : 'படத்தை பகிர முடியவில்லை.',
          ),
        ),
      );
    }
  }

  static Future<Uint8List?> captureWidgetPng({
    required BuildContext context,
    required Widget report,
  }) async {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      return null;
    }

    final boundaryKey = GlobalKey();
    final width = MediaQuery.sizeOf(context).width.clamp(360.0, 720.0);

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
                        size: Size(
                          width,
                          MediaQuery.sizeOf(overlayContext).height,
                        ),
                      ),
                      child: report,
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
            'Share capture attempt $attempt failed',
            name: 'AlpShareImageService',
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
