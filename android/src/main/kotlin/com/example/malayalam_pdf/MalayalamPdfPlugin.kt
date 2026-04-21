package com.example.malayalam_pdf

import android.content.Context
import android.graphics.Paint
import android.graphics.pdf.PdfDocument
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor
import android.print.PageRange
import android.print.PrintAttributes
import android.print.PrintDocumentAdapter
import android.webkit.WebView
import android.webkit.WebViewClient
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.io.ByteArrayOutputStream
import java.io.File

/** MalayalamPdfPlugin */
class MalayalamPdfPlugin : FlutterPlugin, MethodCallHandler {
    
    companion object {
        init {
            System.loadLibrary("malayalam_pdf")
        }
    }

    private lateinit var channel: MethodChannel
    private var context: Context? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "malayalam_pdf")
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getPlatformVersion" -> {
                result.success("Android ${android.os.Build.VERSION.RELEASE}")
            }
            "generate" -> {
                val text = call.argument<String>("text") ?: ""
                val pdfBytes = generateMalayalamPdf(text)
                result.success(pdfBytes)
            }
            "generateFromHtml" -> {
                val html = call.argument<String>("html") ?: ""
                generateFromHtml(html, result)
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    private fun generateFromHtml(html: String, result: Result) {
        val ctx = context ?: return
        
        Handler(Looper.getMainLooper()).post {
            val webView = WebView(ctx)
            webView.settings.javaScriptEnabled = true
            
            webView.webViewClient = object : WebViewClient() {
                override fun onPageFinished(view: WebView, url: String) {
                    createPdfFromWebView(view, result)
                }
            }
            
            val styledHtml = """
                <html>
                <head>
                <style>
                body { font-family: sans-serif; font-size: 14px; margin: 20px; }
                h1 { color: #333; }
                </style>
                </head>
                <body>$html</body>
                </html>
            """.trimIndent()
            
            webView.loadDataWithBaseURL(null, styledHtml, "text/html", "UTF-8", null)
        }
    }

    private fun createPdfFromWebView(webView: WebView, result: Result) {
        val printAdapter = webView.createPrintDocumentAdapter("MalayalamPDF")
        val printAttributes = PrintAttributes.Builder()
            .setMediaSize(PrintAttributes.MediaSize.ISO_A4)
            .setResolution(PrintAttributes.Resolution("pdf", "pdf", 600, 600))
            .setMinMargins(PrintAttributes.Margins.NO_MARGINS)
            .build()
            
        val pdfFile = File(context?.cacheDir, "output_${System.currentTimeMillis()}.pdf")
        val pfd = ParcelFileDescriptor.open(pdfFile, ParcelFileDescriptor.MODE_READ_WRITE or ParcelFileDescriptor.MODE_CREATE or ParcelFileDescriptor.MODE_TRUNCATE)
        
        printAdapter.onLayout(null, printAttributes, null, object : PrintDocumentAdapter.LayoutResultCallback() {
            override fun onLayoutFinished(info: android.print.PrintDocumentInfo?, changed: Boolean) {
                printAdapter.onWrite(arrayOf(PageRange.ALL_PAGES), pfd, null, object : PrintDocumentAdapter.WriteResultCallback() {
                    override fun onWriteFinished(pages: Array<out PageRange>?) {
                        val bytes = pdfFile.readBytes()
                        result.success(bytes)
                        pfd.close()
                        pdfFile.delete()
                    }
                    
                    override fun onWriteFailed(error: CharSequence?) {
                        result.error("PDF_FAILED", error?.toString() ?: "Unknown error", null)
                        pfd.close()
                    }
                })
            }
        }, null)
    }

    private fun generateMalayalamPdf(text: String): ByteArray {
        val document = PdfDocument()
        val pageInfo = PdfDocument.PageInfo.Builder(595, 842, 1).create()
        val page = document.startPage(pageInfo)
        val canvas = page.canvas
        
        val textPaint = android.text.TextPaint()
        textPaint.textSize = 18f
        textPaint.isAntiAlias = true
        
        val width = 595 - 100
        
        val builder = android.text.StaticLayout.Builder.obtain(text, 0, text.length, textPaint, width)
            .setAlignment(android.text.Layout.Alignment.ALIGN_NORMAL)
            .setLineSpacing(0f, 1.2f)
            .setIncludePad(false)
            
        val staticLayout = builder.build()
        
        canvas.save()
        canvas.translate(50f, 50f)
        staticLayout.draw(canvas)
        canvas.restore()
        
        document.finishPage(page)
        
        val stream = ByteArrayOutputStream()
        document.writeTo(stream)
        document.close()
        
        return stream.toByteArray()
    }

    private external fun shapeTextNative(text: String, fontPath: String): ByteArray

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
