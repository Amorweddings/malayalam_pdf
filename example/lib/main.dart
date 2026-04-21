import 'package:flutter/material.dart';
import 'dart:async';

import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:flutter/services.dart';
import 'package:malayalam_pdf/malayalam_pdf.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _platformVersion = 'Unknown';
  final _malayalamPdfPlugin = MalayalamPdf();
  
  double _margin = 20.0;
  String _pageSize = 'A4';
  final TextEditingController _textController = TextEditingController(text: "നമസ്കാരം, ഇത് മലയാളം PDF പരീക്ഷണമാണ്.");

  @override
  void initState() {
    super.initState();
    initPlatformState();
  }

  Future<void> initPlatformState() async {
    String platformVersion;
    try {
      platformVersion = await _malayalamPdfPlugin.getPlatformVersion() ?? 'Unknown';
    } on PlatformException {
      platformVersion = 'Failed to get platform version.';
    }
    if (!mounted) return;
    setState(() {
      _platformVersion = platformVersion;
    });
  }

  Future<void> _handleGenerate(bool fromHtml) async {
    try {
      Uint8List? pdfBytes;
      final options = PdfOptions(
        marginLeft: _margin,
        marginTop: _margin,
        marginRight: _margin,
        marginBottom: _margin,
        pageSize: _pageSize,
      );

      if (fromHtml) {
        final htmlContent = """
          <div style='text-align: center; border-bottom: 2px solid #2e7d32; padding-bottom: 10px;'>
            <h1 style='color: #2e7d32; font-size: 28px;'>മലയാളം റിപ്പോർട്ട്</h1>
            <p style='color: #666;'>തീയതി: ${DateTime.now().toString().split(' ')[0]}</p>
          </div>
          <p style='font-size: 18px; line-height: 1.6;'>${_textController.text}</p>
          <div style='background-color: #f9f9f9; padding: 15px; border-radius: 8px; border: 1px solid #eee;'>
            <h3 style='margin-top: 0;'>കൂട്ടക്ഷരങ്ങൾ (Conjuncts)</h3>
            <p>ക്ക, ങ്ങ, ച്ച, ഞ്ഞ, ട്ട, ണ്ണ, ത്ത, ന്ന, പ്പ, മ്മ</p>
          </div>
          <table style='margin-top: 20px;'>
            <tr style='background-color: #2e7d32; color: white;'>
              <th style='padding: 10px;'>വിഭാഗം</th>
              <th style='padding: 10px;'>ഉദാഹരണം</th>
            </tr>
            <tr>
              <td>സ്വരചിഹ്നങ്ങൾ</td>
              <td>കാ, കി, കീ, കു, കൂ, കൃ</td>
            </tr>
            <tr>
              <td>ചില്ലക്ഷരങ്ങൾ</td>
              <td>ൺ, ൻ, ർ, ൽ, ൾ</td>
            </tr>
          </table>
          <p style='font-style: italic; color: #888; margin-top: 30px;'>ഈ PDF പ്രൊഫഷണൽ ഗ്രേഡ് മലയാളം പ്ലഗിൻ ഉപയോഗിച്ച് നിർമ്മിച്ചതാണ്.</p>
        """;
        pdfBytes = await _malayalamPdfPlugin.generateFromHtml(html: htmlContent, options: options);
      } else {
        pdfBytes = await _malayalamPdfPlugin.generate(text: _textController.text, options: options);
      }

      if (pdfBytes != null) {
        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/malayalam_output.pdf');
        await file.writeAsBytes(pdfBytes);
        await Share.shareXFiles([XFile(file.path)], text: 'Malayalam PDF Output');
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Malayalam PDF Pro'),
          elevation: 2,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Input Text", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _textController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: "മലയാളത്തിൽ ടൈപ്പ് ചെയ്യുക...",
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Layout Options", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text("Margin: "),
                        Expanded(
                          child: Slider(
                            value: _margin,
                            min: 0,
                            max: 100,
                            onChanged: (val) => setState(() => _margin = val),
                          ),
                        ),
                        Text("${_margin.toInt()} pt"),
                      ],
                    ),
                    Row(
                      children: [
                        const Text("Page Size: "),
                        const SizedBox(width: 16),
                        DropdownButton<String>(
                          value: _pageSize,
                          items: ['A4', 'Letter'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                          onChanged: (val) => setState(() => _pageSize = val!),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _handleGenerate(false),
                    icon: const Icon(Icons.text_fields),
                    label: const Text("Simple PDF"),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _handleGenerate(true),
                    icon: const Icon(Icons.html),
                    label: const Text("HTML PDF"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16)
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Center(child: Text("Platform: $_platformVersion", style: const TextStyle(color: Colors.grey))),
          ],
        ),
      ),
    );
  }
}
