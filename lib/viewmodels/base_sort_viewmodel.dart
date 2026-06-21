import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/sorting_state.dart';

/// 排序动画状态机
enum PlayState { idle, running, paused, completed }

/// [BaseSortViewModel] 排序可视化抽象基类。
///
/// ## 子类职责
/// - 实现 [computeSteps]：预计算算法的全部步骤（含 [highlightedCodeLine]）
/// - 实现 [codeLines] getter：返回该算法的伪代码文本列表
abstract class BaseSortViewModel extends ChangeNotifier {
  // ---- 公开状态 ----
  SortingState _state = const SortingState(array: []);
  SortingState get state => _state;

  int _arraySize = 10;
  int get arraySize => _arraySize;

  bool _isRunning = false;
  bool get isRunning => _isRunning;

  bool _isPaused = false;
  bool get isPaused => _isPaused;

  double _speed = 0.5;
  double get speed => _speed;

  int get totalSteps => _steps.length;
  int get currentStepIndex => _currentStep;

  // ---- 抽象：子类必须提供伪代码 ----
  List<String> get codeLines;

  // ---- 内部状态 ----
  List<SortingState> _steps = [];
  int _currentStep = -1;
  Timer? _timer;
  PlayState _playState = PlayState.idle;

  int get _intervalMs => ((1.05 - _speed) * 1000).round().clamp(50, 1000);

  // ============================================================
  // 抽象方法
  // ============================================================
  List<SortingState> computeSteps(List<int> input);

  // ============================================================
  // 控制方法
  // ============================================================
  void generateRandomArray([int? size]) {
    _disposeTimer();
    if (size != null) _arraySize = size;
    final array = _generateRandomList(_arraySize);
    _steps = computeSteps(array);
    _currentStep = -1;
    _playState = PlayState.idle;
    _isRunning = false;
    _isPaused = false;
    _state = SortingState.initial(array);
    notifyListeners();
  }

  void start() {
    if (_steps.isEmpty) return;
    if (_playState == PlayState.completed) generateRandomArray();
    _playState = PlayState.running;
    _isRunning = true;
    _isPaused = false;
    _startTimer();
    notifyListeners();
  }

  void pause() {
    if (_playState != PlayState.running) return;
    _disposeTimer();
    _playState = PlayState.paused;
    _isPaused = true;
    notifyListeners();
  }

  void step() {
    if (_steps.isEmpty || _playState == PlayState.completed) return;
    _disposeTimer();
    if (_playState == PlayState.running) {
      _playState = PlayState.paused;
      _isPaused = true;
    }
    _advanceStep();
  }

  void reset() {
    _disposeTimer();
    _steps.clear();
    _currentStep = -1;
    _playState = PlayState.idle;
    _isRunning = false;
    _isPaused = false;
    final array = _generateRandomList(_arraySize);
    _steps = computeSteps(array);
    _state = SortingState.initial(array);
    notifyListeners();
  }

  void setSpeed(double newSpeed) {
    _speed = newSpeed.clamp(0.1, 1.0);
    if (_playState == PlayState.running) {
      _disposeTimer();
      _startTimer();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposeTimer();
    _steps.clear();
    super.dispose();
  }

  // ---- 内部 ----
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: _intervalMs), (_) => _advanceStep());
  }

  void _advanceStep() {
    if (_currentStep >= _steps.length - 1) {
      _disposeTimer();
      _playState = PlayState.completed;
      _isRunning = false;
      _isPaused = false;
      _state = _state.copyWith(isCompleted: true);
      notifyListeners();
      return;
    }
    _currentStep++;
    _state = _steps[_currentStep];
    notifyListeners();
  }

  void _disposeTimer() { _timer?.cancel(); _timer = null; }

  List<int> _generateRandomList(int length) {
    final rng = Random(DateTime.now().millisecondsSinceEpoch);
    return List.generate(length, (_) => rng.nextInt(91) + 10);
  }
}
