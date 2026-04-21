import 'dart:typed_data';

import 'malayalam_pdf_platform_interface.dart';

class MalayalamPdf {
  Future<String?> getPlatformVersion() {
    return MalayalamPdfPlatform.instance.getPlatformVersion();
  }

  Future<Uint8List?> generate({required String text}) {
    return MalayalamPdfPlatform.instance.generate(text);
  }

  Future<Uint8List?> generateFromHtml({required String html}) {
    return MalayalamPdfPlatform.instance.generateFromHtml(html);
  }
}
