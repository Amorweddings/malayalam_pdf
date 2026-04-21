package com.example.malayalam_pdf

import android.content.Context
import android.graphics.Paint
import android.graphics.pdf.PdfDocument
import android.os.Handler
import android.os.Looper
import android.webkit.WebView
import android.webkit.WebViewClient
import android.view.View
import android.app.Activity
import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.io.ByteArrayOutputStream
import java.io.File

/** MalayalamPdfPlugin */
class MalayalamPdfPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {
    private val TAG = "MalayalamPdfPlugin"
    
    companion object {
        init {
            System.loadLibrary("malayalam_pdf")
            WebView.enableSlowWholeDocumentDraw()
        }
    }

    private lateinit var channel: MethodChannel
    private var context: Context? = null
    private var activity: Activity? = null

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
                val options = call.arguments as Map<String, Any>
                val pdfBytes = generateMalayalamPdf(text, options)
                result.success(pdfBytes)
            }
            "generateFromHtml" -> {
                val html = call.argument<String>("html") ?: ""
                val options = call.arguments as Map<String, Any>
                generateFromHtml(html, options, result)
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    private fun getDouble(map: Map<String, Any>, key: String, default: Double): Double {
        return when (val v = map[key]) {
            is Double -> v
            is Float -> v.toDouble()
            is Int -> v.toDouble()
            is Long -> v.toDouble()
            else -> default
        }
    }

    private fun generateFromHtml(html: String, options: Map<String, Any>, result: Result) {
        val useCtx = activity ?: context ?: return
        val marginLeft = getDouble(options, "marginLeft", 20.0).toInt()
        val marginTop = getDouble(options, "marginTop", 20.0).toInt()
        val marginRight = getDouble(options, "marginRight", 20.0).toInt()
        val marginBottom = getDouble(options, "marginBottom", 20.0).toInt()

        Log.d(TAG, "Starting generateFromHtml")
        
        Handler(Looper.getMainLooper()).post {
            try {
                val webView = WebView(useCtx)
                webView.settings.javaScriptEnabled = true
                webView.settings.domStorageEnabled = true
                
                // Track loading state
                var isFinished = false
                
                webView.webViewClient = object : WebViewClient() {
                    override fun onPageFinished(view: WebView, url: String) {
                        if (isFinished) return
                        isFinished = true
                        Log.d(TAG, "WebView onPageFinished. Waiting 2s for script shaping...")
                        view.postDelayed({
                            createPdfFromWebView(view, options, result)
                        }, 2000)
                    }

                    override fun onReceivedError(view: WebView?, errorCode: Int, description: String?, failingUrl: String?) {
                        Log.e(TAG, "WebView error: $description")
                    }
                }
                
                val styledHtml = """
                    <html>
                    <head>
                    <meta charset="UTF-8">
                    <style>
                    body { 
                        font-family: 'Meera', 'Rachana', 'Kartika', sans-serif; 
                        font-size: 14px; 
                        padding: ${marginTop}px ${marginRight}px ${marginBottom}px ${marginLeft}px;
                        margin: 0;
                    }
                    h1 { color: #333; }
                    table { width: 100%; border-collapse: collapse; }
                    th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
                    </style>
                    </head>
                    <body>$html</body>
                    </html>
                """.trimIndent()
                
                Log.d(TAG, "Loading HTML content into WebView")
                webView.loadDataWithBaseURL("https://localhost/", styledHtml, "text/html", "UTF-8", null)

                // Safety timeout: 10 seconds
                Handler(Looper.getMainLooper()).postDelayed({
                    if (!isFinished) {
                        isFinished = true
                        Log.w(TAG, "WebView loading timed out, attempting PDF generation anyway")
                        createPdfFromWebView(webView, options, result)
                    }
                }, 10000)

            } catch (e: Exception) {
                Log.e(TAG, "Exception in UI Thread: ${e.message}")
                result.error("UI_THREAD_ERROR", e.message, null)
            }
        }
    }

    private fun createPdfFromWebView(webView: WebView, options: Map<String, Any>, result: Result) {
        val ctx = context ?: return
        
        try {
            val pageSizeStr = options["pageSize"] as? String ?: "A4"
            // Default A4
            var pageWidth = 595
            var pageHeight = 842

            if (pageSizeStr == "Letter") {
                pageWidth = 612
                pageHeight = 792
            }
            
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
            
            Log.d(TAG, "Content dimensions: ${contentWidth}x${contentHeight} (density: $density)")
            
            if (contentWidth <= 0 || contentHeight <= 0) {
                Log.e(TAG, "Invalid WebView dimensions: ${contentWidth}x${contentHeight}")
                result.error("PDF_ERROR", "WebView dimensions are invalid: ${contentWidth}x${contentHeight}", null)
                return
            }
            
            val scale = pageWidth.toFloat() / contentWidth.toFloat()
            val pageHeightInContentPixels = (pageHeight / scale)
            
            val totalPages = Math.ceil((contentHeight / pageHeightInContentPixels).toDouble()).toInt()
            Log.d(TAG, "Total pages to generate: $totalPages")
            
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

    private fun generateMalayalamPdf(text: String, options: Map<String, Any>): ByteArray {
        val pageSizeStr = options["pageSize"] as? String ?: "A4"
        var pageWidth = 595
        var pageHeight = 842

        if (pageSizeStr == "Letter") {
            pageWidth = 612
            pageHeight = 792
        }

        val marginLeft = getDouble(options, "marginLeft", 50.0).toFloat()
        val marginTop = getDouble(options, "marginTop", 50.0).toFloat()
        val marginRight = getDouble(options, "marginRight", 50.0).toFloat()

        val document = PdfDocument()
        val pageInfo = PdfDocument.PageInfo.Builder(pageWidth, pageHeight, 1).create()
        val page = document.startPage(pageInfo)
        val canvas = page.canvas
        
        val textPaint = android.text.TextPaint()
        textPaint.textSize = 18f
        textPaint.isAntiAlias = true
        
        val width = pageWidth - marginLeft - marginRight
        
        val builder = android.text.StaticLayout.Builder.obtain(text, 0, text.length, textPaint, width.toInt())
            .setAlignment(android.text.Layout.Alignment.ALIGN_NORMAL)
            .setLineSpacing(0f, 1.2f)
            .setIncludePad(false)
            
        val staticLayout = builder.build()
        
        canvas.save()
        canvas.translate(marginLeft, marginTop)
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
        context = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }
}
