import 'malayalam_pdf_platform_interface.dart';
import 'dart:typed_data';

class PdfOptions {
  final double marginLeft;
  final double marginTop;
  final double marginRight;
  final double marginBottom;
  final String pageSize; // A4, Letter, etc.

  const PdfOptions({
    this.marginLeft = 20.0,
    this.marginTop = 20.0,
    this.marginRight = 20.0,
    this.marginBottom = 20.0,
    this.pageSize = 'A4',
  });

  Map<String, dynamic> toMap() {
    return {
      'marginLeft': marginLeft,
      'marginTop': marginTop,
      'marginRight': marginRight,
      'marginBottom': marginBottom,
      'pageSize': pageSize,
    };
  }
}

class MalayalamPdf {
  Future<String?> getPlatformVersion() {
    return MalayalamPdfPlatform.instance.getPlatformVersion();
  }

  Future<Uint8List?> generate({
    required String text,
    PdfOptions options = const PdfOptions(),
  }) {
    return MalayalamPdfPlatform.instance.generate(text, options);
  }

  Future<Uint8List?> generateFromHtml({
    required String html,
    PdfOptions options = const PdfOptions(),
  }) {
    return MalayalamPdfPlatform.instance.generateFromHtml(html, options);
  }
}
