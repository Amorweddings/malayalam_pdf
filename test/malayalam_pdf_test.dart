import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:malayalam_pdf/malayalam_pdf.dart';
import 'package:malayalam_pdf/malayalam_pdf_platform_interface.dart';
import 'package:malayalam_pdf/malayalam_pdf_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockMalayalamPdfPlatform
    with MockPlatformInterfaceMixin
    implements MalayalamPdfPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<Uint8List?> generate(String text, PdfOptions options) => Future.value(Uint8List(0));

  @override
  Future<Uint8List?> generateFromHtml(String html, PdfOptions options) => Future.value(Uint8List(0));
}

void main() {
  final MalayalamPdfPlatform initialPlatform = MalayalamPdfPlatform.instance;

  test('$MethodChannelMalayalamPdf is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelMalayalamPdf>());
  });

  test('getPlatformVersion', () async {
    MalayalamPdf malayalamPdfPlugin = MalayalamPdf();
    MockMalayalamPdfPlatform fakePlatform = MockMalayalamPdfPlatform();
    MalayalamPdfPlatform.instance = fakePlatform;

    expect(await malayalamPdfPlugin.getPlatformVersion(), '42');
  });
}
