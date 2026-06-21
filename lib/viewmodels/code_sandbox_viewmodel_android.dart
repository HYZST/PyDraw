import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum SandboxStatus { idle, loading, running, done, error }

const Map<String, String> _errorDescriptions = {
  'ERR-001': '无法读取 Python 资源文件',
  'ERR-002': 'HTML 运行模板缺失',
  'ERR-003': 'Python 核心文件 (pyodide.js) 缺失',
  'ERR-004': 'WASM 汇编文件 (pyodide.asm.js) 缺失',
  'ERR-005': 'WebView 加载页面失败',
  'ERR-006': 'WebAssembly 编译失败，您的设备可能不支持 WASM',
  'ERR-007': '资源加载失败（fetch 被阻止）',
  'ERR-008': '加载超时（90秒未响应）',
  'ERR-009': '依赖包安装失败 (matplotlib/numpy)',
  'ERR-010': '内存不足，请关闭其他应用后重试',
  'ERR-011': 'Python 运行时初始化失败',
  'ERR-012': '多次重试后仍超时，请重启应用',
  'ERR-013': 'WebView JavaScript 未执行，页面加载可能失败',
  'ERR-099': '未知错误',
};

const Map<String, String> _errorHints = {
  'ERR-001': 'APK 打包时可能遗漏了资源文件，请重新构建',
  'ERR-002': 'python_runtime.html 未被正确打包到 APK',
  'ERR-003': 'pyodide/pyodide.js 文件大小约 15KB，请检查 assets 目录',
  'ERR-004': 'pyodide/pyodide.asm.js 文件大小约 1.2MB，请检查 assets 目录',
  'ERR-005': 'WebView 版本过旧或设备兼容性问题',
  'ERR-006': '该设备浏览器内核可能不支持 WebAssembly',
  'ERR-007': 'Pyodide 的 fetch 请求被 WebView 阻止，需要通过 JS 包装器拦截',
  'ERR-008': '手机性能较低时 Pyodide 初始化可能超过 90 秒',
  'ERR-009': 'matplotlib 的 .whl 包可能损坏或缺失',
  'ERR-010': 'Pyodide + matplotlib 需要约 200MB 内存',
  'ERR-011': 'Pyodide WASM 运行时加载异常',
  'ERR-012': '已重试 2 次均失败，建议重启应用或检查设备存储空间',
  'ERR-013': '自定义 WebView 未能正确加载 HTML，请检查 Android assets 目录',
  'ERR-099': '请截图此错误并反馈给开发者',
};

const Map<String, String> _stageTranslations = {
  'Initializing Python kernel': '正在初始化 Python 内核',
  'Loading Python kernel': '正在加载 Python 内核',
  'Loading Python kernel (WASM)': '正在加载 Python 内核 (WASM)',
  'Downloading WASM runtime (~10MB)': '正在下载 WASM 运行时 (~10MB)',
  'Compiling WebAssembly module': '正在编译 WebAssembly 模块',
  'WebAssembly compiled, initializing Python': 'WASM 编译完成，初始化 Python 解释器',
  'Python kernel ready, installing packages': 'Python 内核就绪，正在安装依赖包',
  'Installing packages': '正在安装依赖包',
  'Installing numpy': '正在安装 numpy',
  'Installing matplotlib': '正在安装 matplotlib',
  'Installing dependencies': '正在安装依赖项',
  'Packages installed, finalizing setup': '依赖包安装完成，正在完成设置',
  'Finalizing setup': '正在完成最终设置',
  'Ready': '就绪',
  'Checking assets': '正在检查资源文件',
  'Loading HTML into WebView': '正在加载 HTML 到 WebView',
  'Starting Pyodide via HTTP': '正在通过 HTTP 启动 Pyodide',
  'Loading pyodide.js from HTTP': '正在从 HTTP 加载 pyodide.js',
};

class CodeSandboxViewModel extends ChangeNotifier {
  String _code = _barExample;
  String get code => _code;
  SandboxStatus _status = SandboxStatus.loading;
  SandboxStatus get status => _status;
  List<String> _images = [];
  List<String> get images => _images;
  String? _textOutput;
  String? get textOutput => _textOutput;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;
  String? _errorCode;
  String? get errorCode => _errorCode;
  String? _errorHint;
  String? get errorHint => _errorHint;

  double _progress = 0.0;
  double get progress => _progress;
  String _stageText = '正在准备运行环境...';
  String get stageText => _stageText;
  int _elapsedSeconds = 0;
  int get elapsedSeconds => _elapsedSeconds;

  bool _ready = false;
  Timer? _readyTimer;
  Timer? _elapsedTimer;
  int _retryCount = 0;
  static const int _maxRetries = 2;
  static const int _readyTimeoutSec = 120;

  static const _platform = MethodChannel('com.algovisual.pydraw/webview');

  static const examples = <(String, String)>[
    ('Bar Chart', _barExample),
    ('Line Chart', _lineExample),
    ('Pie Chart', _pieExample),
  ];

  static const _barExample = "import matplotlib\nmatplotlib.use('agg')\nimport matplotlib.pyplot as plt\n\nlabels = ['A','B','C','D']\nvalues = [45,12,30,18]\nplt.figure(figsize=(5,4))\nplt.bar(labels, values, color=['#F85149','#3FB950','#58A6FF','#F0C929'])\nfor i,v in enumerate(values):\n    plt.text(i, v+1, str(v), ha='center')\nplt.title('Bar Chart')\nplt.tight_layout()";

  static const _lineExample = "import matplotlib\nmatplotlib.use('agg')\nimport matplotlib.pyplot as plt\n\nx = [1,2,3,4,5]\ny = [2,5,3,7,4]\nplt.figure(figsize=(5,3))\nplt.plot(x,y,marker='o',color='#58A6FF',linewidth=2)\nplt.title('Line Chart')\nplt.xlabel('X')\nplt.ylabel('Y')\nplt.tight_layout()";

  static const _pieExample = "import matplotlib\nmatplotlib.use('agg')\nimport matplotlib.pyplot as plt\n\nsizes = [30,25,20,15,10]\nlabels = ['A','B','C','D','E']\ncolors = ['#F85149','#3FB950','#58A6FF','#F0C929','#BC8CFF']\nplt.figure(figsize=(4,4))\nplt.pie(sizes,labels=labels,colors=colors,autopct='%1.0f%%')\nplt.title('Pie Chart')\nplt.tight_layout()";

  void init() {
    // 监听 JS → Dart 消息
    _platform.setMethodCallHandler((call) async {
      if (call.method == 'onJsMessage') {
        _onBridgeMessage(call.arguments as String);
      }
    });
    _loadPyodide();
    _startElapsedTimer();
  }

  void updateCode(String c) { _code = c; notifyListeners(); }

  void clearCode() {
    _code = '';
    notifyListeners();
  }

  void pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _code = data!.text!;
      notifyListeners();
    }
  }

  void loadExample(int i) {
    if (i >= examples.length) return;
    _code = examples[i].$2; _images = []; _errorMessage = null; _errorCode = null;
    // 如果当前是完成状态，重置为空闲状态以启用 Run 按钮
    if (_status == SandboxStatus.done) _status = SandboxStatus.idle;
    notifyListeners();
  }

  void clearResult() {
    _images = []; _textOutput = null; _errorMessage = null; _errorCode = null; _errorHint = null;
    _status = SandboxStatus.idle;
    notifyListeners();
  }

  void retryLoading() {
    if (_status != SandboxStatus.error) return;
    _progress = 0.0;
    _stageText = '正在准备运行环境...';
    _elapsedSeconds = 0;
    _errorCode = null; _errorHint = null; _errorMessage = null;
    _retryCount = 0;
    _status = SandboxStatus.loading;
    notifyListeners();
    _loadPyodide();
    _startElapsedTimer();
  }

  void _startElapsedTimer() {
    _elapsedTimer?.cancel();
    _elapsedSeconds = 0;
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_status == SandboxStatus.loading || _status == SandboxStatus.running) {
        _elapsedSeconds++;
        notifyListeners();
      } else { timer.cancel(); }
    });
  }

  void _updateProgress(double pct, String stageEn) {
    _progress = pct / 100.0;
    _stageText = _stageTranslations[stageEn] ?? stageEn;
    notifyListeners();
  }

  void _failWithCode(String code, [String? detail]) {
    _errorCode = code;
    _errorHint = _errorHints[code];
    _errorMessage = detail ?? _errorDescriptions[code] ?? '未知错误';
    _status = SandboxStatus.error;
    _readyTimer?.cancel();
    notifyListeners();
  }

  Future<void> _loadPyodide() async {
    try {
      debugPrint('[PyDraw] Loading pyodide via HTTP server...');
      _updateProgress(5, 'Checking assets');

      // 检查必要文件
      final htmlExists = await _readAsset('python_runtime.html') != null;
      if (!htmlExists) { _failWithCode('ERR-002'); return; }

      final jsExists = await _readAsset('pyodide/pyodide.js') != null;
      if (!jsExists) { _failWithCode('ERR-003'); return; }

      _updateProgress(10, 'Loading HTML into WebView');
      await _platform.invokeMethod('loadAssetPage', {'path': 'python_runtime.html'});
      debugPrint('[PyDraw] loadAssetPage called, waiting for HTML_READY...');

      // 不再等待固定时间，而是监听 HTML_READY 消息
      _startReadyTimeout();
    } catch (e) {
      debugPrint('[PyDraw] _loadPyodide failed: $e');
      _failWithCode('ERR-005', 'Failed to load runtime: $e');
    }
  }

  Future<void> _runJs(String code) async {
    try {
      await _platform.invokeMethod('runJavaScript', {'code': code});
    } catch (e) {
      debugPrint('[PyDraw] runJs failed: $e');
    }
  }

  Future<Uint8List?> _readAsset(String path) async {
    try {
      final result = await _platform.invokeMethod('readAsset', {'path': path});
      if (result is Uint8List) return result;
      if (result is List) return Uint8List.fromList(result.cast<int>());
      return null;
    } catch (e) { return null; }
  }

  void _startReadyTimeout() {
    _readyTimer?.cancel();
    int elapsed = 0;
    int lastProgressPct = 0;
    int stalledSeconds = 0;
    _readyTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      elapsed += 5;
      if (_ready) { timer.cancel(); return; }
      final currentPct = (_progress * 100).round();
      if (currentPct == lastProgressPct) { stalledSeconds += 5; }
      else { stalledSeconds = 0; lastProgressPct = currentPct; }
      if (stalledSeconds >= 30 && _progress > 0 && _progress < 1.0) {
        timer.cancel();
        _failWithCode('ERR-013', '进度卡在 ${( _progress * 100).round()}% 超过 30 秒，WebView 内的 JavaScript 可能未正常执行。');
        return;
      }
      if (elapsed >= _readyTimeoutSec) {
        timer.cancel();
        if (!_ready) {
          if (_retryCount < _maxRetries) {
            _retryCount++;
            _errorMessage = '加载超时，正在重试 ($_retryCount/$_maxRetries)...';
            _errorCode = 'ERR-008';
            _status = SandboxStatus.loading;
            notifyListeners();
            _loadPyodide();
            _startReadyTimeout();
          } else { _failWithCode('ERR-012'); }
        }
      } else { debugPrint('[PyDraw] Still loading... ${elapsed}s'); }
    });
  }

  void _onBridgeMessage(String msg) {
    debugPrint('[PyDraw] Bridge: ${msg.length > 80 ? msg.substring(0, 80) + '...' : msg}');

    if (msg.startsWith('PROGRESS:')) {
      final parts = msg.substring(9).split(':');
      if (parts.length >= 2) {
        final pct = double.tryParse(parts[0]) ?? 0;
        final stage = parts.length >= 3 ? parts.sublist(1).join(':') : parts[1];
        _updateProgress(pct, stage);
      }
      return;
    }

    // 诊断消息
    if (msg.startsWith('DIAG:')) {
      debugPrint('[PyDraw] DIAG: ${msg.substring(5)}');
      return;
    }

    // 字体诊断消息
    if (msg.startsWith('FONT_DIAG:')) {
      debugPrint('[PyDraw] FONT_DIAG: ${msg.substring(10)}');
      return;
    }

    // 字体检查消息（每次执行代码时）
    if (msg.startsWith('FONT_CHECK:')) {
      debugPrint('[PyDraw] FONT_CHECK: ${msg.substring(11)}');
      return;
    }

    // 纯文本输出
    if (msg.startsWith('TEXT_OUTPUT:')) {
      _textOutput = msg.substring(12);
      _images = [];
      _errorMessage = null;
      _errorCode = null;
      _status = SandboxStatus.done;
      notifyListeners();
      Future.delayed(const Duration(milliseconds: 500), () {
        if (_status == SandboxStatus.done) {
          _status = SandboxStatus.idle;
          notifyListeners();
        }
      });
      return;
    }

    if (msg == 'HTML_READY') {
      debugPrint('[PyDraw] HTML page loaded, calling __startPyodide()');
      _runJs("window.__startPyodide()");
      return;
    }

    if (msg == 'READY') {
      _ready = true;
      _readyTimer?.cancel();
      _elapsedTimer?.cancel();
      _retryCount = 0;
      _progress = 1.0;
      _stageText = '就绪';
      _status = SandboxStatus.idle;
      _errorMessage = null; _errorCode = null;
      notifyListeners();
      return;
    }

    if (msg.startsWith('ERR:')) {
      if (_status == SandboxStatus.error && _errorCode != null) return;
      final raw = msg.substring(4);
      if (raw.startsWith('ERR-')) {
        final firstColon = raw.indexOf(':');
        if (firstColon > 0) {
          final code = raw.substring(0, firstColon);
          final rest = raw.substring(firstColon + 1);
          final secondColon = rest.indexOf(':');
          if (secondColon > 0) {
            final detail = rest.substring(secondColon + 1);
            _errorCode = code;
            _errorHint = _errorHints[code];
            // 优先使用实际错误详情，其次使用预设描述
            _errorMessage = (detail.isNotEmpty && detail != code) ? detail : (_errorDescriptions[code] ?? '未知错误');
            _status = SandboxStatus.error;
            _readyTimer?.cancel();
            notifyListeners();
            return;
          }
        }
      }
      final inferred = _inferErrorCode(raw);
      _errorCode = inferred;
      _errorHint = _errorHints[inferred];
      _errorMessage = raw; // 旧格式：直接显示原始消息
      _status = SandboxStatus.error;
      _readyTimer?.cancel();
      notifyListeners();
      return;
    }

    final sep = String.fromCharCode(3);
    _images = msg.split(sep).where((l) => l.isNotEmpty).toList();
    if (_images.isEmpty) _images = [msg];
    _status = SandboxStatus.done;
    _elapsedTimer?.cancel();
    notifyListeners();
    // 执行完成后延迟回到 idle 状态，允许重复运行
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_status == SandboxStatus.done) {
        _status = SandboxStatus.idle;
        notifyListeners();
      }
    });
  }

  String _inferErrorCode(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('wasm') || lower.contains('webassembly')) return 'ERR-006';
    if (lower.contains('network') || lower.contains('fetch')) return 'ERR-007';
    if (lower.contains('memory') || lower.contains('oom')) return 'ERR-010';
    if (lower.contains('matplotlib') || lower.contains('package')) return 'ERR-009';
    if (lower.contains('pyodide') || lower.contains('python')) return 'ERR-011';
    if (lower.contains('script') || lower.contains('not loaded') || lower.contains('blob')) return 'ERR-013';
    return 'ERR-099';
  }

  Future<void> executeCode() async {
    if (_status != SandboxStatus.idle || !_ready) return;
    _status = SandboxStatus.running; _images = []; _textOutput = null; _errorMessage = null; _errorCode = null;
    _startElapsedTimer();
    notifyListeners();
    final b64 = base64Encode(utf8.encode(_code));
    try {
      await _platform.invokeMethod('runJavaScript', {'code': "exec(b64DecodeUnicode('$b64'))"});
    } catch (e) {
      _errorMessage = 'Execution failed: $e';
      _status = SandboxStatus.error;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _readyTimer?.cancel();
    _elapsedTimer?.cancel();
    super.dispose();
  }
}
