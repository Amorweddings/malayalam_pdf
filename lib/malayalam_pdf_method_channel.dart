import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'malayalam_pdf_platform_interface.dart';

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
  Future<Uint8List?> generate(String text) async {
    final pdfBytes = await methodChannel.invokeMethod<Uint8List>('generate', {'text': text});
    return pdfBytes;
  }

  @override
  Future<Uint8List?> generateFromHtml(String html) async {
    final pdfBytes = await methodChannel.invokeMethod<Uint8List>('generateFromHtml', {'html': html});
    return pdfBytes;
  }
}
