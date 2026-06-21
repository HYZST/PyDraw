import 'package:flutter/foundation.dart';

enum SandboxStatus { idle, init, loading, running, done, error }

class CodeSandboxViewModel extends ChangeNotifier {
  static const examples = <(String, String)>[];
  String get code => '';
  SandboxStatus get status => SandboxStatus.init;
  String? get outputBase64 => null;
  String? get errorMessage => null;
  void updateCode(String newCode) {}
  void loadExample(int i) {}
  void clearResult() {}
  Future<void> executeCode() async {
    throw UnsupportedError('仅 Web 平台支持');
  }
}

  void setWebViewController(dynamic c) {}
  void notifyReady() {}
  void setError(String e) {}
  void setResult(String r) {}