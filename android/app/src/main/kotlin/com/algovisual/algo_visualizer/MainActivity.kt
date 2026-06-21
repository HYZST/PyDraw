package com.algovisual.algo_visualizer

import android.annotation.SuppressLint
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.view.View
import android.webkit.JavascriptInterface
import android.webkit.MimeTypeMap
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.FrameLayout
import fi.iki.elonen.NanoHTTPD
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {

    companion object {
        private const val CHANNEL = "com.algovisual.pydraw/webview"
        private const val VIEW_TYPE = "com.algovisual.pydraw/pyodide_webview"
        private const val ASSET_SERVER_PORT = 8899
        // 静态变量，跨 Activity 重建保持服务器引用
        @Volatile var assetServer: PyodideAssetServer? = null
        private val serverLock = Any()
    }

    private var pyodideWebView: PyodideWebView? = null
    private var methodChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // 启动本地 HTTP 服务器（跨 Activity 重建只启动一次）
        synchronized(serverLock) {
            if (assetServer == null || !assetServer!!.isAlive) {
                try {
                    // 如果旧服务器存在但已死，先停止
                    assetServer?.stop()
                } catch (_: Exception) {}

                try {
                    assetServer = PyodideAssetServer(applicationContext, ASSET_SERVER_PORT)
                    assetServer!!.start()
                    // 等待服务器就绪
                    var retries = 0
                    while (!assetServer!!.isAlive && retries < 20) {
                        Thread.sleep(100)
                        retries++
                    }
                    android.util.Log.d("PyDraw", "Asset server started on port $ASSET_SERVER_PORT (alive=${assetServer!!.isAlive})")
                } catch (e: Exception) {
                    android.util.Log.e("PyDraw", "Failed to start asset server: ${e.message}")
                    // 尝试其他端口
                    try {
                        assetServer = PyodideAssetServer(applicationContext, ASSET_SERVER_PORT + 1)
                        assetServer!!.start()
                        var retries = 0
                        while (!assetServer!!.isAlive && retries < 20) {
                            Thread.sleep(100)
                            retries++
                        }
                        android.util.Log.d("PyDraw", "Asset server started on port ${ASSET_SERVER_PORT + 1} (alive=${assetServer!!.isAlive})")
                    } catch (e2: Exception) {
                        android.util.Log.e("PyDraw", "Failed to start on alternative port: ${e2.message}")
                    }
                }
            } else {
                android.util.Log.d("PyDraw", "Asset server already running on port $ASSET_SERVER_PORT")
            }
        }

        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)

        flutterEngine.platformViewsController.registry.registerViewFactory(
            VIEW_TYPE, PyodideWebViewFactory { webView ->
                pyodideWebView = webView
                webView.setChannel(methodChannel!!)
            }
        )

        methodChannel!!.setMethodCallHandler { call, result ->
            when (call.method) {
                "runJavaScript" -> {
                    val code = call.argument<String>("code") ?: ""
                    pyodideWebView?.runJs(code)
                    result.success(null)
                }
                "readAsset" -> {
                    val path = call.argument<String>("path") ?: ""
                    try {
                        val bytes = readAsset(path)
                        if (bytes != null) result.success(bytes)
                        else result.error("not_found", "Asset not found: $path", null)
                    } catch (e: Exception) {
                        result.error("read_error", e.message, null)
                    }
                }
                "getMime" -> {
                    val path = call.argument<String>("path") ?: ""
                    val ext = path.substringAfterLast('.', "")
                    val mime = MimeTypeMap.getSingleton()
                        .getMimeTypeFromExtension(ext) ?: getDefaultMime(ext)
                    result.success(mime)
                }
                "loadAssetPage" -> {
                    val path = call.argument<String>("path") ?: "python_runtime.html"
                    pyodideWebView?.loadAssetPage(path)
                    result.success(null)
                }
                "enableFileAccess" -> {
                    try {
                        WebView.setWebContentsDebuggingEnabled(true)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("error", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun readAsset(path: String): ByteArray? {
        return try {
            assets.open(path).use { input ->
                val buffer = ByteArrayOutputStream()
                val data = ByteArray(16384)
                var read: Int
                while (input.read(data).also { read = it } != -1) {
                    buffer.write(data, 0, read)
                }
                buffer.toByteArray()
            }
        } catch (e: Exception) { null }
    }

    private fun getDefaultMime(ext: String): String {
        return when (ext) {
            "js", "mjs" -> "application/javascript"
            "wasm" -> "application/wasm"
            "whl" -> "application/octet-stream"
            "html" -> "text/html"
            "css" -> "text/css"
            else -> "application/octet-stream"
        }
    }
}

// 本地 HTTP 服务器，从 Android assets 提供文件
class PyodideAssetServer(
    private val context: Context,
    port: Int
) : NanoHTTPD("127.0.0.1", port) {

    // Android 系统中文字体路径（按优先级排列）
    private val systemFontPaths = listOf(
        "/system/fonts/NotoSansCJK-Regular.ttc",
        "/system/fonts/NotoSansSC-Regular.otf",
        "/system/fonts/DroidSansFallback.ttf",
        "/system/fonts/NotoSansSC-Regular.ttf",
        "/system/fonts/wqy-microhei.ttc"
    )

    override fun serve(session: IHTTPSession): Response {
        val uri = session.uri.removePrefix("/")
        android.util.Log.d("PyDraw-Server", "Request: $uri")

        // 特殊处理：字体请求
        if (uri.startsWith("fonts/")) {
            return try {
                // 优先从 APK assets 读取（simhei.ttf 已打包）
                val fontFilename = uri.removePrefix("fonts/")
                var bytes: ByteArray? = null
                var source = ""
                try {
                    bytes = context.assets.open("fonts/$fontFilename").use { input ->
                        ByteArrayOutputStream().apply {
                            val buf = ByteArray(16384)
                            var read: Int
                            while (input.read(buf).also { read = it } != -1) write(buf, 0, read)
                        }.toByteArray()
                    }
                    source = "apk_asset"
                } catch (_: Exception) {}

                // APK 中没有，尝试系统字体
                if (bytes == null || bytes.isEmpty()) {
                    val sysFontPath = systemFontPaths.firstOrNull { java.io.File(it).exists() }
                    if (sysFontPath != null) {
                        bytes = java.io.File(sysFontPath).readBytes()
                        source = "system:$sysFontPath"
                    }
                }

                if (bytes != null && bytes.isNotEmpty()) {
                    android.util.Log.d("PyDraw-Server", "Serving font: $fontFilename from $source (${bytes.size} bytes)")
                    newChunkedResponse(Response.Status.OK, "application/octet-stream", bytes.inputStream())
                } else {
                    android.util.Log.e("PyDraw-Server", "No font found for: $fontFilename")
                    newFixedLengthResponse(Response.Status.NOT_FOUND, "text/plain", "No font found")
                }
            } catch (e: Exception) {
                android.util.Log.e("PyDraw-Server", "Font serve error: ${e.message}")
                newFixedLengthResponse(Response.Status.INTERNAL_ERROR, "text/plain", "Error: ${e.message}")
            }
        }

        return try {
            val bytes = context.assets.open(uri).use { input ->
                ByteArrayOutputStream().apply {
                    val buf = ByteArray(16384)
                    var read: Int
                    while (input.read(buf).also { read = it } != -1) write(buf, 0, read)
                }.toByteArray()
            }
            val mime = getMime(uri)
            android.util.Log.d("PyDraw-Server", "Serving: $uri (${bytes.size} bytes, $mime)")
            newChunkedResponse(Response.Status.OK, mime, bytes.inputStream())
        } catch (e: Exception) {
            android.util.Log.e("PyDraw-Server", "Not found: $uri - ${e.message}")
            newFixedLengthResponse(
                Response.Status.NOT_FOUND, "text/plain", "Not found: $uri"
            )
        }
    }

    private fun getMime(path: String): String {
        val ext = path.substringAfterLast('.', "")
        return MimeTypeMap.getSingleton().getMimeTypeFromExtension(ext)
            ?: when(ext) {
                "js", "mjs" -> "application/javascript"
                "wasm" -> "application/wasm"
                "whl" -> "application/octet-stream"
                else -> "application/octet-stream"
            }
    }
}

class PyodideWebViewFactory(
    private val onCreated: (PyodideWebView) -> Unit
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        val webView = PyodideWebView(context)
        onCreated(webView)
        return webView
    }
}

@SuppressLint("SetJavaScriptEnabled", "AddJavascriptInterface")
class PyodideWebView(private val context: Context) : PlatformView {

    private val webView: WebView
    private val frameLayout: FrameLayout
    private var channel: MethodChannel? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    init {
        webView = WebView(context)
        frameLayout = FrameLayout(context)
        frameLayout.addView(webView, FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.MATCH_PARENT
        ))

        webView.settings.apply {
            javaScriptEnabled = true
            domStorageEnabled = true
            allowFileAccess = true
            allowContentAccess = true
            allowUniversalAccessFromFileURLs = true
            allowFileAccessFromFileURLs = true
            mixedContentMode = WebSettings.MIXED_CONTENT_ALWAYS_ALLOW
            mediaPlaybackRequiresUserGesture = false
            setSupportMultipleWindows(false)
            loadWithOverviewMode = true
            useWideViewPort = true
        }

        webView.webViewClient = object : WebViewClient() {
            override fun shouldInterceptRequest(
                view: WebView?, request: WebResourceRequest?
            ): WebResourceResponse? {
                val url = request?.url?.toString() ?: return null
                android.util.Log.d("PyDraw", "Intercept: $url (method=${request.method})")
                if (url.startsWith("file:///android_asset/")) {
                    val assetPath = url.removePrefix("file:///android_asset/")
                    return try {
                        val bytes = context.assets.open(assetPath).use { input ->
                            val buffer = ByteArrayOutputStream()
                            val data = ByteArray(16384)
                            var read: Int
                            while (input.read(data).also { read = it } != -1) {
                                buffer.write(data, 0, read)
                            }
                            buffer.toByteArray()
                        }
                        val ext = assetPath.substringAfterLast('.', "")
                        val mime = MimeTypeMap.getSingleton()
                            .getMimeTypeFromExtension(ext) ?: getDefaultMime(ext)
                        android.util.Log.d("PyDraw", "Serving: $assetPath (${bytes.size} bytes, $mime)")
                        WebResourceResponse(mime, "utf-8", bytes.inputStream())
                    } catch (e: Exception) {
                        android.util.Log.e("PyDraw", "Failed to serve: $assetPath - ${e.message}")
                        null
                    }
                }
                return null
            }
        }

        webView.addJavascriptInterface(JsBridge(), "FlutterBridge")

        // 添加 console 日志桥接 — 用于调试
        webView.webChromeClient = object : android.webkit.WebChromeClient() {
            override fun onConsoleMessage(consoleMessage: android.webkit.ConsoleMessage?): Boolean {
                if (consoleMessage != null) {
                    android.util.Log.d("PyDraw-JS", "${consoleMessage.message()} at ${consoleMessage.sourceId()}:${consoleMessage.lineNumber()}")
                }
                return true
            }
        }
    }

    fun setChannel(ch: MethodChannel) { channel = ch }

    fun loadAssetPage(path: String) {
        webView.loadUrl("file:///android_asset/$path")
    }

    fun runJs(code: String) {
        mainHandler.post { webView.evaluateJavascript(code, null) }
    }

    override fun getView(): View = frameLayout
    override fun dispose() { webView.destroy() }

    private fun getDefaultMime(ext: String): String {
        return when (ext) {
            "js", "mjs" -> "application/javascript"
            "wasm" -> "application/wasm"
            "whl" -> "application/octet-stream"
            else -> "application/octet-stream"
        }
    }

    inner class JsBridge {
        @JavascriptInterface
        fun postMessage(message: String) {
            mainHandler.post {
                channel?.invokeMethod("onJsMessage", message)
            }
        }
    }
}
