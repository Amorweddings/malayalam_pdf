# Malayalam PDF Generator

A professional Flutter plugin for generating PDFs with perfect **Malayalam script shaping** and Unicode support.

## Features

- ✅ **Perfect Malayalam Rendering**: Uses native shaping engines (HarfBuzz on Android, CoreText on iOS) via WebView backends to ensure all conjuncts and chillus render correctly.
- ✅ **HTML to PDF**: Convert complex HTML layouts, including tables and images, into PDFs.
- ✅ **Customizable Layout**: Configure margins, paper sizes (A4, Letter), and padding.
- ✅ **Copy-Paste Optimized**: Generates PDFs with proper Unicode CMap mapping, making the text searchable and copy-pasteable.
- ✅ **Silent Generation**: Generate PDFs in the background without showing any print dialogs.

## Installation

Add this to your `pubspec.yaml`:

```yaml
dependencies:
  malayalam_pdf:
    path: ../malayalam_pdf
```

## Usage

### Simple Text PDF

```dart
final pdfPlugin = MalayalamPdf();
final bytes = await pdfPlugin.generate(
  text: "നമസ്കാരം, ഇത് മലയാളം PDF ആണ്.",
  options: const PdfOptions(
    marginLeft: 50,
    pageSize: 'A4',
  ),
);
```

### HTML to PDF

```dart
final htmlContent = """
  <h1 style='color: #2e7d32;'>മലയാളം HTML</h1>
  <p>ഇത് <b>കൂട്ടക്ഷരങ്ങൾ</b> കൃത്യമായി കാണിക്കും: <i>ക്ക, ക്ഷ, ണ്ട</i>.</p>
""";

final bytes = await pdfPlugin.generateFromHtml(
  html: htmlContent,
  options: const PdfOptions(
    marginTop: 40,
  ),
);
```
