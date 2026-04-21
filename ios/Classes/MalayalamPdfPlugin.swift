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
      let pdfData = generateMalayalamPdf(text: text, options: args)
      result(FlutterStandardTypedData(bytes: pdfData))
    case "generateFromHtml":
      guard let args = call.arguments as? [String: Any],
            let html = args["html"] as? String else {
        result(FlutterError(code: "INVALID_ARGS", message: "HTML is missing", details: nil))
        return
      }
      generateFromHtml(html: html, options: args, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func generateMalayalamPdf(text: String, options: [String: Any]) -> Data {
    let pageSizeStr = options["pageSize"] as? String ?? "A4"
    var pageWidth = 595.2
    var pageHeight = 841.8

    if pageSizeStr == "Letter" {
      pageWidth = 612.0
      pageHeight = 792.0
    }

    let format = UIGraphicsPDFRendererFormat()
    let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight), format: format)
    
    let marginLeft = CGFloat(options["marginLeft"] as? Double ?? 50.0)
    let marginTop = CGFloat(options["marginTop"] as? Double ?? 50.0)
    let marginRight = CGFloat(options["marginRight"] as? Double ?? 50.0)

    let data = renderer.pdfData { (context) in
      context.beginPage()
      let attributes: [NSAttributedString.Key: Any] = [
        .font: UIFont.systemFont(ofSize: 18)
      ]
      let attributedString = NSAttributedString(string: text, attributes: attributes)
      let rect = CGRect(x: marginLeft, y: marginTop, width: CGFloat(pageWidth) - marginLeft - marginRight, height: CGFloat(pageHeight) - marginTop)
      attributedString.draw(in: rect)
    }
    return data
  }

  private func generateFromHtml(html: String, options: [String: Any], result: @escaping FlutterResult) {
    let webView = WKWebView()
    let marginLeft = options["marginLeft"] as? Double ?? 20.0
    let marginTop = options["marginTop"] as? Double ?? 20.0
    let marginRight = options["marginRight"] as? Double ?? 20.0
    let marginBottom = options["marginBottom"] as? Double ?? 20.0

    let styledHtml = """
    <html>
    <head>
    <style>
    body { 
        font-family: -apple-system, sans-serif; 
        font-size: 16px; 
        padding: \(marginTop)px \(marginRight)px \(marginBottom)px \(marginLeft)px;
        margin: 0;
    }
    table { width: 100%; border-collapse: collapse; }
    th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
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
