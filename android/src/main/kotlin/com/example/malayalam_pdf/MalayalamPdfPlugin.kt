package com.example.malayalam_pdf

import android.content.Context
import android.graphics.Paint
import android.graphics.pdf.PdfDocument
import android.os.Handler
import android.os.Looper
import android.webkit.WebView
import android.webkit.WebViewClient
import android.view.View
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
            WebView.enableSlowWholeDocumentDraw()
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
                    // Give a small delay for the layout engine to settle
                    view.postDelayed({
                        createPdfFromWebView(view, result)
                    }, 500)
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
        val ctx = context ?: return
        
        try {
            // A4 dimensions in points (1/72 inch)
            val pageWidth = 595
            val pageHeight = 842
            
            val document = PdfDocument()
            
            // Force measure
            webView.measure(
                View.MeasureSpec.makeMeasureSpec(pageWidth, View.MeasureSpec.EXACTLY),
                View.MeasureSpec.makeMeasureSpec(0, View.MeasureSpec.UNSPECIFIED)
            )
            webView.layout(0, 0, webView.measuredWidth, webView.measuredHeight)

            // Measure the content
            val density = ctx.resources.displayMetrics.density
            val contentWidth = if (webView.measuredWidth > 0) webView.measuredWidth else pageWidth
            val contentHeight = (webView.contentHeight * density).toInt()
            
            if (contentWidth <= 0 || contentHeight <= 0) {
                result.error("PDF_ERROR", "WebView dimensions are invalid", null)
                return
            }
            
            val scale = pageWidth.toFloat() / contentWidth.toFloat()
            val pageHeightInContentPixels = (pageHeight / scale)
            
            val totalPages = Math.ceil((contentHeight / pageHeightInContentPixels).toDouble()).toInt()
            
            for (i in 0 until totalPages) {
                val pageInfo = PdfDocument.PageInfo.Builder(pageWidth, pageHeight, i + 1).create()
                val page = document.startPage(pageInfo)
                val canvas = page.canvas
                
                canvas.scale(scale, scale)
                canvas.translate(0f, -(i * pageHeightInContentPixels))
                
                webView.draw(canvas)
                document.finishPage(page)
            }
            
            val outputStream = ByteArrayOutputStream()
            document.writeTo(outputStream)
            document.close()
            
            result.success(outputStream.toByteArray())
        } catch (e: Exception) {
            result.error("PDF_ERROR", e.message ?: "Failed to generate PDF", null)
        }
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
