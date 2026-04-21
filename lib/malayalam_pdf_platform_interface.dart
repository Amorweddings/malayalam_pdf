import 'dart:typed_data';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'malayalam_pdf_method_channel.dart';
import 'malayalam_pdf_types.dart';

abstract class MalayalamPdfPlatform extends PlatformInterface {
  /// Constructs a MalayalamPdfPlatform.
  MalayalamPdfPlatform() : super(token: _token);

  static final Object _token = Object();

  static MalayalamPdfPlatform _instance = MethodChannelMalayalamPdf();

  /// The default instance of [MalayalamPdfPlatform] to use.
  ///
  /// Defaults to [MethodChannelMalayalamPdf].
  static MalayalamPdfPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [MalayalamPdfPlatform] when
  /// they register themselves.
  static set instance(MalayalamPdfPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  Future<Uint8List?> generate(String text, PdfOptions options) {
    throw UnimplementedError('generate() has not been implemented.');
  }

  Future<Uint8List?> generateFromHtml(String html, PdfOptions options) {
    throw UnimplementedError('generateFromHtml() has not been implemented.');
  }
}
