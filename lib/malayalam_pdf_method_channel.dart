import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'malayalam_pdf_platform_interface.dart';
import 'malayalam_pdf_types.dart';

/// An implementation of [MalayalamPdfPlatform] that uses method channels.
class MethodChannelMalayalamPdf extends MalayalamPdfPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('malayalam_pdf');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }

  @override
  Future<Uint8List?> generate(String text, PdfOptions options) async {
    final pdfBytes = await methodChannel.invokeMethod<Uint8List>('generate', {
      'text': text,
      ...options.toMap(),
    });
    return pdfBytes;
  }

  @override
  Future<Uint8List?> generateFromHtml(String html, PdfOptions options) async {
    final pdfBytes = await methodChannel.invokeMethod<Uint8List>('generateFromHtml', {
      'html': html,
      ...options.toMap(),
    });
    return pdfBytes;
  }
}
