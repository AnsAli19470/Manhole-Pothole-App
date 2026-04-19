import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../models/report.dart';

/// Labels for PDF text (pass translated strings from the UI).
class AuthorityPdfLabels {
  const AuthorityPdfLabels({
    required this.title,
    required this.generatedPrefix,
    required this.dateRangeLine,
    required this.statusFilterLine,
    required this.totalReportsLine,
    required this.statusBreakdownTitle,
    required this.pendingLabel,
    required this.acceptedLabel,
    required this.resolvedLabel,
    required this.rejectedLabel,
    required this.topIssueTypesTitle,
    required this.noDataPlaceholder,
  });

  final String title;
  final String generatedPrefix;
  final String dateRangeLine;
  final String statusFilterLine;
  final String totalReportsLine;
  final String statusBreakdownTitle;
  final String pendingLabel;
  final String acceptedLabel;
  final String resolvedLabel;
  final String rejectedLabel;
  final String topIssueTypesTitle;
  final String noDataPlaceholder;
}

/// Outcome from [AuthorityAnalyticsPdf.share].
class AuthorityPdfExportResult {
  const AuthorityPdfExportResult({required this.filePath, required this.method});

  final String filePath;

  /// How the file surfaced to the user: `share`, `print`, or `saved`.
  final String method;
}

/// Single-page authority summary PDF aligned with analytics filters.
///
/// Uses the PDF built-in Helvetica (Latin). Non-ASCII characters in labels are
/// replaced so rendering never throws (Arabic UI shows '?' in the PDF unless
/// you add a bundled TTF later).
class AuthorityAnalyticsPdf {
  AuthorityAnalyticsPdf._();

  static Future<Uint8List> _buildDocumentBytes({
    required List<Report> scopedReports,
    required AuthorityPdfLabels labels,
  }) async {
    final generatedAt = DateFormat.yMMMd().add_Hm().format(DateTime.now());

    int countStatus(ReportStatus s) =>
        scopedReports.where((r) => r.status == s).length;

    final issueCounts = <String, int>{};
    for (final r in scopedReports) {
      issueCounts[r.issueType] = (issueCounts[r.issueType] ?? 0) + 1;
    }
    final topIssues = issueCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final doc = pw.Document(
      theme: pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
      ),
    );

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                labels.title,
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                '${labels.generatedPrefix} $generatedAt',
                style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
              ),
              pw.SizedBox(height: 16),
              pw.Text(
                labels.dateRangeLine,
                style: const pw.TextStyle(fontSize: 11),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                labels.statusFilterLine,
                style: const pw.TextStyle(fontSize: 11),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                labels.totalReportsLine,
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 14),
              pw.Text(
                labels.statusBreakdownTitle,
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 6),
              _pdfRow(labels.pendingLabel, countStatus(ReportStatus.pending)),
              _pdfRow(labels.acceptedLabel, countStatus(ReportStatus.accepted)),
              _pdfRow(labels.resolvedLabel, countStatus(ReportStatus.resolved)),
              _pdfRow(labels.rejectedLabel, countStatus(ReportStatus.rejected)),
              pw.SizedBox(height: 14),
              pw.Text(
                labels.topIssueTypesTitle,
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 6),
              if (topIssues.isEmpty)
                pw.Text(
                  labels.noDataPlaceholder,
                  style: const pw.TextStyle(fontSize: 11),
                )
              else
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < topIssues.length && i < 10; i++)
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(bottom: 4),
                        child: pw.Text(
                          '${i + 1}. ${_asciiSafe(topIssues[i].key)}: ${topIssues[i].value}',
                          style: const pw.TextStyle(fontSize: 11),
                        ),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  /// Builds the PDF, writes it to the app's documents folder, and tries
  /// (in order): system share sheet → print dialog → silent save. Returns the
  /// final file path (never `null`); throws only when every step fails.
  static Future<AuthorityPdfExportResult> share({
    required List<Report> scopedReports,
    required AuthorityPdfLabels labels,
  }) async {
    final safeLabels = _labelsAsciiSafe(labels);
    final bytes = await _buildDocumentBytes(
      scopedReports: scopedReports,
      labels: safeLabels,
    );

    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        'amaar_authority_report_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsBytes(bytes, flush: true);

    // 1) Native share sheet via share_plus — most reliable on Android/iOS.
    try {
      final result = await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/pdf', name: fileName)],
        subject: safeLabels.title,
      );
      if (result.status != ShareResultStatus.unavailable) {
        return AuthorityPdfExportResult(filePath: file.path, method: 'share');
      }
    } catch (e, st) {
      if (kDebugMode) debugPrint('share_plus failed: $e\n$st');
    }

    // 2) Print / preview via printing plugin.
    try {
      final ok = await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => bytes,
        name: fileName,
      );
      if (ok) {
        return AuthorityPdfExportResult(filePath: file.path, method: 'print');
      }
    } catch (e, st) {
      if (kDebugMode) debugPrint('Printing.layoutPdf failed: $e\n$st');
    }

    // 3) Open the saved file with the OS default viewer.
    try {
      final openResult = await OpenFilex.open(file.path);
      if (openResult.type == ResultType.done) {
        return AuthorityPdfExportResult(filePath: file.path, method: 'saved');
      }
    } catch (e, st) {
      if (kDebugMode) debugPrint('open_filex failed: $e\n$st');
    }

    return AuthorityPdfExportResult(filePath: file.path, method: 'saved');
  }

  static pw.Widget _pdfRow(String label, int value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Text(label, style: const pw.TextStyle(fontSize: 11)),
          ),
          pw.Text('$value', style: const pw.TextStyle(fontSize: 11)),
        ],
      ),
    );
  }

  static String _asciiSafe(String s) {
    return s.replaceAll(RegExp(r'[^\x09\x0A\x0D\x20-\x7E]'), '?');
  }

  static AuthorityPdfLabels _labelsAsciiSafe(AuthorityPdfLabels l) {
    return AuthorityPdfLabels(
      title: _asciiSafe(l.title),
      generatedPrefix: _asciiSafe(l.generatedPrefix),
      dateRangeLine: _asciiSafe(l.dateRangeLine),
      statusFilterLine: _asciiSafe(l.statusFilterLine),
      totalReportsLine: _asciiSafe(l.totalReportsLine),
      statusBreakdownTitle: _asciiSafe(l.statusBreakdownTitle),
      pendingLabel: _asciiSafe(l.pendingLabel),
      acceptedLabel: _asciiSafe(l.acceptedLabel),
      resolvedLabel: _asciiSafe(l.resolvedLabel),
      rejectedLabel: _asciiSafe(l.rejectedLabel),
      topIssueTypesTitle: _asciiSafe(l.topIssueTypesTitle),
      noDataPlaceholder: _asciiSafe(l.noDataPlaceholder),
    );
  }
}
