import 'dart:typed_data';
import 'malayalam_pdf_platform_interface.dart';
import 'malayalam_pdf_types.dart';

export 'malayalam_pdf_types.dart';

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
