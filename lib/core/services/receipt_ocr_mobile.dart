import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrScanResult {
  final String? text;
  final String? error;

  const OcrScanResult({this.text, this.error});

  bool get hasText => text != null && text!.trim().isNotEmpty;
}

/// Native Android & iOS on-device OCR using Google ML Kit Text Recognition.
class ReceiptOcrService {
  static bool get isNativeOcrSupported => Platform.isAndroid || Platform.isIOS;

  static Future<OcrScanResult> extractTextFromImagePath(String? imagePath) async {
    if (!isNativeOcrSupported || imagePath == null || imagePath.isEmpty) {
      return const OcrScanResult(error: 'On-device OCR is only supported on Android and iOS.');
    }
    final file = File(imagePath);
    if (!await file.exists()) {
      return const OcrScanResult(error: 'Image file could not be read for scanning.');
    }

    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognized = await recognizer.processImage(inputImage);

      // Reconstruct lines in reading order (top-to-bottom, merging same-row columns)
      final structured = _reconstructTableLines(recognized);
      final text = structured.isNotEmpty ? structured : recognized.text.trim();
      if (text.isEmpty) {
        return const OcrScanResult();
      }
      return OcrScanResult(text: text);
    } catch (e) {
      return OcrScanResult(error: 'OCR engine error: $e');
    } finally {
      await recognizer.close();
    }
  }

  /// Groups ML Kit text lines that share a similar vertical Y coordinate so
  /// printed invoice rows (e.g. "Item Name   1   45,000") stay on one line.
  static String _reconstructTableLines(RecognizedText recognized) {
    final allLines = <TextLine>[];
    for (final block in recognized.blocks) {
      allLines.addAll(block.lines);
    }
    if (allLines.isEmpty) return '';

    allLines.sort((a, b) {
      final topDiff = a.boundingBox.top.compareTo(b.boundingBox.top);
      if (topDiff != 0) return topDiff;
      return a.boundingBox.left.compareTo(b.boundingBox.left);
    });

    final rows = <List<TextLine>>[];
    for (final line in allLines) {
      final lineCenterY = line.boundingBox.center.dy;
      final lineHeight = line.boundingBox.height.clamp(10.0, 120.0);
      var placed = false;

      for (final row in rows) {
        final ref = row.first;
        final refCenterY = ref.boundingBox.center.dy;
        final tolerance = (lineHeight * 0.6).clamp(8.0, 36.0);
        if ((lineCenterY - refCenterY).abs() <= tolerance) {
          row.add(line);
          placed = true;
          break;
        }
      }
      if (!placed) {
        rows.add([line]);
      }
    }

    final buffer = StringBuffer();
    for (final row in rows) {
      row.sort((a, b) => a.boundingBox.left.compareTo(b.boundingBox.left));
      final rowText = row
          .map((l) => l.text.trim())
          .where((t) => t.isNotEmpty)
          .join('  ');
      if (rowText.isNotEmpty) {
        buffer.writeln(rowText);
      }
    }
    return buffer.toString().trim();
  }
}
