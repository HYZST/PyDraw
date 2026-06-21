# PyDraw v1.18 — Blob URL 全注入方案

## Context

v1.17 尝试通过 `<script src="file:///android_asset/...">` 加载 pyodide.js，让 `import.meta.url` 正确指向 file:// 路径。但 30% 处仍报 "Failed to fetch"——说明 `shouldInterceptRequest` **不拦截 fetch() 调用**，只拦截导航和子资源请求。Pyodide 内部用 `fetch()` 加载 pyodide.asm.wasm，这个 fetch 完全绕过了 shouldInterceptRequest。

## 方案：全 Blob URL 注入

**核心思路**：所有资源（pyodide.js、pyodide.asm.js、pyodide.asm.wasm）全部通过 Dart 读取文件 → base64 → JS 中创建 blob URL。Pyodide 从 blob URL 加载，完全不经过 fetch/file://。

### 1. Dart ViewModel 改动

`_loadPyodide()`:
- 读取所有文件后，用 blob URL 替换 __pydraw_assets 缓存方案
- 注入一个全局配置对象 `window.__pydraw_blob_urls`，包含：
  - `pyodide_js_url`: blob URL for pyodide.js
  - `asm_js_url`: blob URL for pyodide.asm.js  
  - `asm_wasm_url`: blob URL for pyodide.asm.wasm
  - `index_url`: blob URL for 目录（用于 loadPackage 等）

```dart
// 每个文件都创建 blob URL
final jsBlobUrl = await _createBlobUrl(jsBytes, 'application/javascript');
final asmJsBlobUrl = await _createBlobUrl(asmJsBytes, 'application/javascript');
final wasmBlobUrl = wasmBytes != null ? await _createBlobUrl(wasmBytes, 'application/wasm') : null;

await _runJs('''
window.__pydraw_blob_urls = {
  pyodide_js: "$jsBlobUrl",
  asm_js: "$asmJsBlobUrl",
  asm_wasm: "$wasmBlobUrl",
};
''');
```

实际上 `_createBlobUrl` 不存在于 MethodChannel 中。更简单的方式是直接在 JS 中创建：

```dart
// 在 JS 中创建 blob URL
final jsB64 = base64Encode(jsBytes);
await _runJs('''
(function(){
  var bytes = Uint8Array.from(atob('$jsB64'), c => c.charCodeAt(0));
  var blob = new Blob([bytes], {type: 'application/javascript'});
  window.__pydraw_blob_pyodide_js = URL.createObjectURL(blob);
})();
''');
```

### 2. HTML 改动

修改 `__startPyodide()` 使用 blob URL：

```javascript
window.__startPyodide = async function() {
  _progress(10, 'Initializing Python kernel');
  
  try {
    // 从 blob URL 加载 pyodide.js
    _progress(15, 'Loading pyodide.js from blob');
    await loadScriptFromBlob(window.__pydraw_blob_pyodide_js);
    
    _progress(20, 'Loading Python kernel (WASM)');
    
    // 关键：设置 indexURL 为 blob URL 的目录
    // 但 loadPyodide 需要一个 URL 作为 indexURL
    // 我们需要重写 loadPyodide 的 fetch/import 行为
    
    var p = await loadPyodide({ 
      indexURL: window.__pydraw_blob_pyodide_js.substring(0, 
        window.__pydraw_blob_pyodide_js.lastIndexOf('/') + 1) 
    });
    // ...
  }
};
```

**问题**：`loadPyodide({indexURL})` 内部会 `fetch(indexURL + 'pyodide.asm.js')` 和 `import(indexURL + 'pyodide.asm.js')`。如果 indexURL 是 blob URL，这些 fetch/import 仍然会失败。

### 3. 真正可行的方案：预加载 + 猴子补丁

最可靠的方案：
1. Dart 把所有文件注入为 ArrayBuffer 到 `window.__pydraw_assets`
2. HTML 中，在 `loadPyodide()` 之前，**猴子补丁 `window.fetch`**，让它对 pyodide 相关文件返回缓存的 ArrayBuffer
3. 对于 `import()`，由于无法拦截，需要把 asm.js 也注入为 blob URL 并设置全局变量让 pyodide.js 使用

**最终方案**：

```javascript
// 1. pyodide.js 通过 file:// script 标签加载（这个能工作）
// 2. 在 pyodide.js 加载后、loadPyodide() 调用前：
//    - 猴子补丁 fetch：对 pyodide 相关文件返回 ArrayBuffer
//    - 设置全局变量让 pyodide 的 import() 使用预加载的模块

// pyodide.js 内部的 import 逻辑（简化）：
// const R = async e => await import(e)
// 它 import 的是 indexURL + 'pyodide.asm.js'

// 解决方案：覆盖 window.import 不可能，但可以：
// 在 pyodide.js 加载前，定义一个 Service Worker 或使用 import map
```

**实际上最简单可靠的方案**：使用 `<script type="importmap">` 

```html
<script type="importmap">
{
  "imports": {
    "./pyodide.asm.js": "blob:..."
  }
}
</script>
```

但 importmap 必须在 pyodide.js 加载前设置，且只能设置一次。

### 4. 最终决定：Service Worker 方案

使用 Service Worker 拦截所有 fetch 请求，包括 import() 内部的请求：

不，Service Worker 需要 HTTPS 或 localhost，在 WebView 中不可用。

### 5. 最终方案：预加载 asm.js 为 ES Module

1. pyodide.js 通过 file:// script 加载 ✅（已验证可行）
2. 在 pyodide.js 执行前，通过 importmap 把 `./pyodide.asm.js` 指向 blob URL
3. pyodide.asm.wasm 通过 fetch 包装器返回 ArrayBuffer

```html
<!-- 在 pyodide.js 加载前 -->
<script type="importmap" id="pydraw-importmap">
{
  "imports": {}
}
</script>

<script>
// 在 Dart 注入 blob URL 后，动态更新 importmap
// 但 importmap 必须在模块加载前设置...
</script>
```

**importmap 的限制**：必须在任何模块加载前设置，且只能设置一次。这在我们的场景中是可行的，因为 pyodide.js 是 Dart 注入 blob URL 后才加载的。

### 6. 最终实现

1. Dart 读取所有文件
2. Dart 通过 MethodChannel 调用 JS：
   - 创建 pyodide.js 的 blob URL → `window.__pydraw_blob_js`
   - 创建 pyodide.asm.js 的 blob URL → `window.__pydraw_blob_asm_js`
   - 创建 pyodide.asm.wasm 的 blob URL → `window.__pydraw_blob_wasm`
3. HTML 中：
   ```html
   <script type="importmap">
   { "imports": { "./pyodide.asm.js": "__PLACEHOLDER_ASM_BLOB__" } }
   </script>
   <script src="__PLACEHOLDER_JS_BLOB__"></script>
   ```
   Dart 替换这两个占位符为实际的 blob URL（但 blob URL 在 JS 执行时才能创建...）

**循环依赖**：blob URL 需要在 JS 中创建，但 importmap 需要在 JS 执行前设置。

### 7. 打破循环：分两步

步骤 1：Dart 注入 base64 数据到 `window.__pydraw_assets`
步骤 2：JS 创建 blob URL，但此时 importmap 已经无法修改

**替代方案**：不使用 import()，让 pyodide.js 使用预编译的模块。

### 8. 最简方案：直接修改 pyodide.js

不行，pyodide.js 是第三方库。

### 9. 实际可行的最终方案

**放弃 import() 拦截，改用完整的 fetch 包装 + 预加载**：

1. pyodide.js 通过 file:// script 加载 ✅
2. 在 pyodide.js 加载后，monkey-patch `fetch` 返回缓存的 ArrayBuffer ✅
3. 对于 `import('./pyodide.asm.js')`，我们需要让它使用缓存。

查看 pyodide.js 源码，它使用动态 import：
```js
const R = async e => await import(e);
```

**关键发现**：如果 `import.meta.url` 是 `file:///android_asset/pyodide/pyodide.js`，那么 `import('./pyodide.asm.js')` 会请求 `file:///android_asset/pyodide/pyodide.asm.js`。

**问题是**：这个请求是模块加载请求，不是 fetch。`shouldInterceptRequest` 不拦截它。

**但是**：在某些 Android WebView 版本中，模块加载会触发 `shouldInterceptRequest`。如果不行，我们需要：

### 10. 终极方案：使用 data URL 作为 pyodide.js 的 src

```html
<script src="data:application/javascript;base64,${base64(pyodide.js)}"></script>
```

这样 `import.meta.url = data:application/javascript;base64,...`，`import('./pyodide.asm.js')` 会解析为 `data:application/javascript;base64,.../pyodide.asm.js`，仍然无效。

### 11. 真正可行的方案：预编译 + eval

不使用 `import()`，而是：
1. 把 pyodide.asm.js 的内容作为字符串注入
2. 用 `eval()` 或 `new Function()` 执行它
3. 手动注册模块到 pyodide.js 期望的位置

这需要深入理解 pyodide.js 的内部结构。

### 12. 最简单的可行方案：使用 http://localhost 服务器

在 Android 上启动一个本地 HTTP 服务器，把所有资源通过 HTTP 提供：

```kotlin
// MainActivity.kt
val server = LocalHttpServer(assets)
server.start(8080)
```

```javascript
// HTML
await loadPyodide({ indexURL: 'http://localhost:8080/pyodide/' });
```

**优点**：
- HTTP 请求可以被 `shouldInterceptRequest` 拦截 ✅
- `import()` 会触发 HTTP 请求 ✅
- `fetch()` 也会被拦截 ✅
- 不需要 blob URL、importmap 等复杂方案

**缺点**：
- 需要在 Android 上实现一个简单的 HTTP 服务器
- 可能触发网络安全限制

但实际上，Android WebView 访问 localhost 是允许的，且不需要网络权限。

### 13. 最终决定：NanoHTTPD 方案

使用 NanoHTTPD（一个轻量级 Java HTTP 服务器库）在 Android 上启动本地服务器。

1. 添加 NanoHTTPD 依赖到 `build.gradle.kts`
2. 在 MainActivity 中创建 `PyodideAssetServer extends NanoHTTPD`
3. 服务器从 Android assets 读取文件并提供 HTTP 响应
4. HTML 中使用 `http://127.0.0.1:PORT/pyodide/` 作为 indexURL
5. `shouldInterceptRequest` 拦截这些请求并从 assets 返回

这个方案：
- ✅ 所有请求（fetch、import、导航）都通过 HTTP
- ✅ 可以被 shouldInterceptRequest 拦截
- ✅ 不需要复杂的 JS 注入
- ✅ MIME 类型正确设置

让我实现这个方案。

## 修改文件

| 文件 | 改动 |
|---|---|
| `android/app/build.gradle.kts` | 添加 NanoHTTPD 依赖 |
| `android/app/src/main/kotlin/.../MainActivity.kt` | 添加 PyodideAssetServer 类 |
| `android/app/src/main/assets/python_runtime.html` | 使用 http://127.0.0.1/pyodide/ |
| `assets/python_runtime.html` | 同上 |
| `lib/viewmodels/code_sandbox_viewmodel_android.dart` | 调用 server 启动，使用 HTTP URL |

## 验证

1. 构建 APK 安装到手机
2. 观察进度条是否顺利通过 30%
3. 检查图表是否正常生成
