import Flutter
import UIKit
import WebKit

public class MalayalamPdfPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "malayalam_pdf", binaryMessenger: registrar.messenger())
    let instance = MalayalamPdfPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("iOS " + UIDevice.current.systemVersion)
    case "generate":
      guard let args = call.arguments as? [String: Any],
            let text = args["text"] as? String else {
        result(FlutterError(code: "INVALID_ARGS", message: "Text is missing", details: nil))
        return
      }
      let pdfData = generateMalayalamPdf(text: text)
      result(FlutterStandardTypedData(bytes: pdfData))
    case "generateFromHtml":
      guard let args = call.arguments as? [String: Any],
            let html = args["html"] as? String else {
        result(FlutterError(code: "INVALID_ARGS", message: "HTML is missing", details: nil))
        return
      }
      generateFromHtml(html: html, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func generateMalayalamPdf(text: String) -> Data {
    let format = UIGraphicsPDFRendererFormat()
    let pageWidth = 595.2
    let pageHeight = 841.8
    let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight), format: format)
    
    let data = renderer.pdfData { (context) in
      context.beginPage()
      let attributes: [NSAttributedString.Key: Any] = [
        .font: UIFont.systemFont(ofSize: 18)
      ]
      let attributedString = NSAttributedString(string: text, attributes: attributes)
      attributedString.draw(at: CGPoint(x: 50, y: 50))
    }
    return data
  }

  private func generateFromHtml(html: String, result: @escaping FlutterResult) {
    let webView = WKWebView()
    
    let styledHtml = """
    <html>
    <head>
    <style>
    body { font-family: -apple-system, sans-serif; font-size: 16px; padding: 20px; }
    </style>
    </head>
    <body>\(html)</body>
    </html>
    """
    
    webView.loadHTMLString(styledHtml, baseURL: nil)
    
    // We need to wait for the webview to finish loading
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
      let renderer = UIPrintPageRenderer()
      renderer.addPrintFormatter(webView.viewPrintFormatter(), startingAtPageAt: 0)
      
      let paperRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8) // A4
      let printableRect = paperRect.insetBy(dx: 0, dy: 0)
      
      renderer.setValue(NSValue(cgRect: paperRect), forKey: "paperRect")
      renderer.setValue(NSValue(cgRect: printableRect), forKey: "printableRect")
      
      let pdfData = NSMutableData()
      UIGraphicsBeginPDFContextToData(pdfData, paperRect, nil)
      
      for i in 0..<renderer.numberOfPages {
        UIGraphicsBeginPDFPage()
        renderer.drawPage(at: i, in: UIGraphicsGetPDFContextBounds())
      }
      
      UIGraphicsEndPDFContext()
      result(FlutterStandardTypedData(bytes: pdfData as Data))
    }
  }
}
