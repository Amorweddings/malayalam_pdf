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

  @override
  void initState() {
    super.initState();
    initPlatformState();
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initPlatformState() async {
    String platformVersion;
    // Platform messages may fail, so we use a try/catch PlatformException.
    // We also handle the message potentially returning null.
    try {
      platformVersion =
          await _malayalamPdfPlugin.getPlatformVersion() ?? 'Unknown platform version';
    } on PlatformException {
      platformVersion = 'Failed to get platform version.';
    }

    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    if (!mounted) return;

    setState(() {
      _platformVersion = platformVersion;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Malayalam PDF Example'),
        ),
        body: Builder(
          builder: (context) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Running on: $_platformVersion\n'),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    const stressTestText = """
🧪 Malayalam Ultimate Stress Test 🔥

1. ചില്ലക്ഷരങ്ങൾ:
ൺ, ൻ, ർ, ൽ, ൾ, ക്

2. സ്വരചിഹ്നങ്ങൾ ('ക'):
കാ, കി, കീ, കു, കൂ, കൃ, കെ, കേ, കൈ, കൊ, കോ, കൗ, കം, കഃ

3. ഒരേ അക്ഷരങ്ങൾ ചേർന്ന കൂട്ടക്ഷരങ്ങൾ:
ക്ക, ങ്ങ, ച്ച, ഞ്ഞ, ട്ട, ണ്ണ, ത്ത, ന്ന, പ്പ, മ്മ, യ്യ, ല്ല, വ്വ, ശ്ശ, സ്സ, ള്ള, റ്റ

4. വ്യത്യസ്ത അക്ഷരങ്ങൾ ചേർന്ന പ്രധാന കൂട്ടക്ഷരങ്ങൾ:
ങ്ക, ഞ്ച, ണ്ട, ന്ത, മ്പ, ന്റ, ക്ഷ, ക്ത, ഗ്ദ, ഗ്ധ, ങ്ക, ച്ചി, ഞ്ജ, ട്ട, ണ്ണ, ത്ഥ, ദ്ദ, ദ്ധ, ന്ധ, പ്ത, ബ്ദ, ബ്ധ, മ്പ, സ്ല, ശ്ച, ശ്ല, ഷ്ട, ഷ്ണ, സ്ത, സ്ഥ, സ്ന, സ്പ, സ്മ, സ്വ, ഹ്ന, ഹ്മ, ഹ്ല, ഹ്വ

5. 'യ' ചേർന്ന രൂപങ്ങൾ (യ-രൂപം):
ക്യ, ഖ്യ, ഗ്യ, ഘ്യ, ച്യ, ജ്യ, ട്യ, ണ്യ, ത്യ, ദ്യ, ധ്യ, ന്യ, പ്യ, ബ്യ, മ്യ, ല്യ, വ്യ, ശ്യ, ഷ്യ, സ്യ, ഹ്യ, ള്യ

6. 'ര' ചേർന്ന രൂപങ്ങൾ (ര-രൂപം):
ക്ര, ഗ്ര, പ്ര, ബ്ര, മ്ര, സ്ര, ഹ്ര, ക്ര, ട്ര, പ്ര

7. 'ല' ചേർന്ന രൂപങ്ങൾ (ല-രൂപം):
ക്ല, ഗ്ല, പ്ല, ബ്ല, സ്ല

8. 'വ' ചേർന്ന രൂപങ്ങൾ (വ-രൂപം):
ക്വ, ഗ്വ, ത്വ, ദ്വ, ധ്വ, ന്വ, പ്വ, സ്വ, ഹ്വ

9. മറ്റു പ്രധാനപ്പെട്ടവ:
ക്സ, പ്സ, സ്ക, സ്ഫ, ല്പ, ല്ഭ, ൽക്ക, ൽപ, ൾക്ക, ൾപ്പ

10. Mixed Test:
കേരളം is awesome — مرحبا بكم في Kerala — ഞങ്ങൾ coding ചെയ്യുന്നു!
""";

                    final pdfBytes = await _malayalamPdfPlugin.generate(
                      text: stressTestText,
                    );
                    if (pdfBytes != null) {
                      debugPrint("PDF Generated! Size: ${pdfBytes.length} bytes");
                      
                      final directory = await getTemporaryDirectory();
                      final file = File('${directory.path}/malayalam_stress_test.pdf');
                      await file.writeAsBytes(pdfBytes);
                      
                      await Share.shareXFiles([XFile(file.path)], text: 'Malayalam Stress Test');

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Stress Test PDF Open")),
                        );
                      }
                    }
                  },
                  child: const Text("Generate Malayalam PDF"),
                ),
                ElevatedButton(
                onPressed: () async {
                  const htmlContent = """
                  <h1 style='color: #2e7d32;'>മലയാളം HTML-to-PDF</h1>
                  <p>ഇത് <b>HTML</b> ഉപയോഗിച്ച് നിർമ്മിച്ചതാണ്.</p>
                  <table border='1' style='width: 100%; border-collapse: collapse;'>
                    <tr style='background-color: #f1f1f1;'>
                      <th>അക്ഷരം</th>
                      <th>വിവരണം</th>
                    </tr>
                    <tr>
                      <td>ക്ക</td>
                      <td>Double Consonant</td>
                    </tr>
                    <tr>
                      <td>ക്ഷ</td>
                      <td>Conjunct</td>
                    </tr>
                  </table>
                  <p style='margin-top: 20px;'>ഇവിടെ Copy/Paste കൃത്യമായി വർക്ക് ചെയ്യും! 'കേരളം' എന്ന് കോപ്പി ചെയ്ത് നോക്കൂ.</p>
                  """;

                  final pdfBytes = await _malayalamPdfPlugin.generateFromHtml(
                    html: htmlContent,
                  );
                  if (pdfBytes != null) {
                    final directory = await getTemporaryDirectory();
                    final file = File('${directory.path}/malayalam_html_test.pdf');
                    await file.writeAsBytes(pdfBytes);
                    await Share.shareXFiles([XFile(file.path)], text: 'Malayalam HTML PDF');
                  }
                },
                child: const Text("Generate from HTML (Copy/Paste OK)"),
              ),
              const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    "Text: നമസ്കാരം, ഇത് മലയാളം PDF ആണ്.",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
