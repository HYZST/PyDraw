import 'package:flutter/widgets.dart';
enum SandboxStatus { idle, loading, running, done, error }

class CodeSandboxViewModel extends ChangeNotifier {
  static const examples = <(String, String)>[('Not supported on Web', '')];
  String get code => '';
  SandboxStatus get status => SandboxStatus.loading;
  List<String> get images => [];
  String? get errorMessage => 'Web not supported. Open python_test.html directly.';
  late final textCtrl = TextEditingController();
  void updateCode(String c) {}
  void loadExample(int i) {}
  void clearResult() {}
  void initBridge() {}
  Future<void> executeCode() async {}
}
