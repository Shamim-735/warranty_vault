class OcrScanResult {
  final String? text;
  final String? error;

  const OcrScanResult({this.text, this.error});

  bool get hasText => text != null && text!.trim().isNotEmpty;
}

/// Web/desktop stub where ML Kit native OCR is unavailable.
class ReceiptOcrService {
  static bool get isNativeOcrSupported => false;

  static Future<OcrScanResult> extractTextFromImagePath(String? imagePath) async {
    return const OcrScanResult();
  }
}
