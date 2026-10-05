import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../domain/entities/birth_details.dart';
import '../../domain/entities/horoscope_result.dart';

/// Service for generating and printing high-resolution A4 PDFs of the Horoscope.
abstract final class HoroscopePdfService {
  /// Generates the PDF and prompts the user to print or save it.
  static Future<void> printKundaliReport({
    required BuildContext context,
    required HoroscopeResult result,
    required BirthDetails birthDetails,
    required DateTime eventMoment,
    required bool isEnglish,
    required bool showRasiPlanetDegrees,
    required bool showAlpDurationRanges,
  }) async {
    final pdf = pw.Document(
      title: 'ALP Horoscope - ${birthDetails.name}',
      author: 'ALP Astrology',
      creator: 'ALP Web Studio',
    );

    // Register a custom font if needed, for now use standard
    final font = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Header
              pw.Container(
                padding: const pw.EdgeInsets.only(bottom: 20),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(
                      color: PdfColors.orange800,
                      width: 2,
                    ),
                  ),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          isEnglish ? 'ALP Astrology' : 'ALP Astrology',
                          style: pw.TextStyle(
                            font: fontBold,
                            fontSize: 24,
                            color: PdfColors.orange900,
                          ),
                        ),
                        pw.Text(
                          isEnglish
                              ? 'Premium Horoscope Report'
                              : 'Premium Horoscope Report',
                          style: pw.TextStyle(
                            font: font,
                            fontSize: 14,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ],
                    ),
                    // Contact Info Placeholder
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'Dr. S. Pothuvudaimoorthy',
                          style: pw.TextStyle(
                            font: fontBold,
                            fontSize: 12,
                          ),
                        ),
                        pw.Text(
                          'support@alpastrology.com',
                          style: pw.TextStyle(
                            font: font,
                            fontSize: 10,
                            color: PdfColors.grey600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 24),
              // Birth Details
              pw.Text(
                isEnglish ? 'Birth Details' : 'Birth Details',
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 16,
                  color: PdfColors.indigo900,
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  border: pw.Border.all(color: PdfColors.grey300),
                ),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          _buildDetailRow('Name', birthDetails.name, font, fontBold),
                          _buildDetailRow('Date', '${birthDetails.dateOfBirth.day}/${birthDetails.dateOfBirth.month}/${birthDetails.dateOfBirth.year}', font, fontBold),
                          _buildDetailRow('Time', '${birthDetails.timeOfBirth.hour}:${birthDetails.timeOfBirth.minute.toString().padLeft(2, '0')}', font, fontBold),
                        ],
                      ),
                    ),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          _buildDetailRow('Place', '${birthDetails.city}, ${birthDetails.state}', font, fontBold),
                          _buildDetailRow('Lat/Lng', '${birthDetails.latitude?.toStringAsFixed(4) ?? "N/A"}, ${birthDetails.longitude?.toStringAsFixed(4) ?? "N/A"}', font, fontBold),
                          _buildDetailRow('Lagna', result.lagnam, font, fontBold),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 32),
              // Main Chart Placeholder (In a real app, you would draw the South Indian grid here using pw.Table)
              pw.Text(
                isEnglish ? 'Rasi Chart (South Indian)' : 'Rasi Chart (South Indian)',
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 16,
                  color: PdfColors.indigo900,
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Container(
                height: 300,
                width: double.infinity,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400, width: 2),
                ),
                child: pw.Center(
                  child: pw.Text(
                    'South Indian Chart Grid\n(Planets dynamically plotted here)',
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(font: font, fontSize: 14, color: PdfColors.grey500),
                  ),
                ),
              ),
              pw.Spacer(),
              // Footer
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Generated securely by ALP Web SaaS',
                    style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey500),
                  ),
                  pw.Text(
                    'Date: ${DateTime.now().toString().split(' ')[0]}',
                    style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey500),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    // This will open the native print dialog on Web/Desktop/Mobile
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'ALP_Horoscope_${birthDetails.name}.pdf',
    );
  }

  static pw.Widget _buildDetailRow(String label, String value, pw.Font font, pw.Font fontBold) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 60,
            child: pw.Text('$label:', style: pw.TextStyle(font: font, fontSize: 11, color: PdfColors.grey700)),
          ),
          pw.Expanded(
            child: pw.Text(value, style: pw.TextStyle(font: fontBold, fontSize: 11)),
          ),
        ],
      ),
    );
  }
}
