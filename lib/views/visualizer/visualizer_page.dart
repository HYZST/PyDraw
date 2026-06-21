import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/algorithm.dart';
import '../../viewmodels/base_sort_viewmodel.dart';
import '../../viewmodels/bubble_sort_viewmodel.dart';
import '../../viewmodels/quick_sort_viewmodel.dart';
import '../../widgets/sorting_bars.dart';
import '../../widgets/code_viewer.dart';
import '../../widgets/algorithm_info_card.dart';
import '../../utils/theme.dart';

/// [VisualizerPage] 算法可视化页面（最终版）。
///
/// ## 布局策略（响应式）
/// - 宽屏（>560px）：左右分栏，左侧柱状图 + 右侧代码区
/// - 窄屏（≤560px）：上下布局，代码区折叠为可切换面板
///
/// ## 区域划分
///   顶部：算法说明折叠卡
///   中间：柱状图（主） | 代码高亮（辅）
///   底部：控制面板 + 步骤进度
class VisualizerPage extends StatefulWidget {
  const VisualizerPage({super.key});
  @override
  State<VisualizerPage> createState() => _VisualizerPageState();
}

class _VisualizerPageState extends State<VisualizerPage> {
  BaseSortViewModel? _vm;
  bool _initialized = false;
  bool _showCode = true;        // 窄屏时切换代码面板

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final algo = ModalRoute.of(context)!.settings.arguments as Algorithm;
      _vm = _create(algo.id)..generateRandomArray();
      _initialized = true;
    }
  }

  BaseSortViewModel _create(String id) {
    switch (id) {
      case 'bubble_sort': return BubbleSortViewModel();
      case 'quick_sort': return QuickSortViewModel();
      default: return BubbleSortViewModel();
    }
  }

  @override
  void dispose() { _vm?.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final algo = ModalRoute.of(context)!.settings.arguments as Algorithm;
    return ChangeNotifierProvider.value(
      value: _vm!,
      child: Scaffold(
        backgroundColor: AppTheme.bg,
        appBar: AppBar(
          backgroundColor: AppTheme.surface,
          title: Text(algo.name),
          actions: [
            // 窄屏时：切换代码面板显示
            if (MediaQuery.of(context).size.width <= 560)
              Consumer<BaseSortViewModel>(
                builder: (_, vm, _) => IconButton(
                  icon: Icon(_showCode ? Icons.visibility_off : Icons.code, size: 18, color: AppTheme.textSecondary),
                  tooltip: _showCode ? '隐藏代码' : '显示代码',
                  onPressed: () => setState(() => _showCode = !_showCode),
                ),
              ),
          ],
        ),
        body: Consumer<BaseSortViewModel>(
          builder: (_, vm, _) => Column(children: [
            // 算法说明卡片
            AlgorithmInfoCard(algorithm: algo),
            const SizedBox(height: 4),

            // 主内容区（响应式）
            Expanded(child: _buildContent(context, vm)),

            // 控制面板
            _Controls(vm: vm),
          ]),
        ),
      ),
    );
  }

  /// 根据屏幕宽度选择布局
  Widget _buildContent(BuildContext context, BaseSortViewModel vm) {
    final isWide = MediaQuery.of(context).size.width > 560;
    if (isWide) {
      // ---- 宽屏：左右分栏 ----
      return Row(children: [
        Expanded(flex: 3, child: _chartArea(vm)),
        const VerticalDivider(width: 1, color: AppTheme.border),
        Expanded(flex: 2, child: _codeArea(context, vm)),
      ]);
    } else {
      // ---- 窄屏：叠加/切换 ----
      return Stack(children: [
        _chartArea(vm),
        if (_showCode)
          Positioned.fill(
            child: Container(
              color: AppTheme.bg.withValues(alpha: 0.85),
              child: _codeArea(context, vm),
            ),
          ),
      ]);
    }
  }

  /// 柱状图区域
  Widget _chartArea(BaseSortViewModel vm) {
    if (vm.state.array.isEmpty) {
      return const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.bar_chart, size: 64, color: Colors.white24),
          SizedBox(height: 16),
          Text('请点击「随机数组」生成数据', style: TextStyle(color: Colors.white38)),
        ]),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
      child: SortingBars(
        state: vm.state,
        duration: Duration(milliseconds: ((1.05 - vm.speed) * 500).round().clamp(80, 500)),
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  /// 代码展示区
  Widget _codeArea(BuildContext context, BaseSortViewModel vm) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: CodeViewer(codeLines: vm.codeLines, highlightedLine: vm.state.highlightedCodeLine),
    );
  }
}

// ---- 控制面板 ----
class _Controls extends StatelessWidget {
  final BaseSortViewModel vm;
  const _Controls({required this.vm});

  @override
  Widget build(BuildContext context) {
    final running = vm.isRunning && !vm.isPaused;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(top: BorderSide(color: AppTheme.border, width: 0.5)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _Btn(Icons.shuffle, '随机数组', () => vm.generateRandomArray()),
          _Btn(running ? Icons.pause : Icons.play_arrow, running ? '暂停' : '开始', () {
            running ? vm.pause() : vm.start();
          }),
          _Btn(Icons.skip_next, '步进', () => vm.step()),
          _Btn(Icons.restart_alt, '重置', () => vm.reset()),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          const Icon(Icons.slow_motion_video, color: AppTheme.textSecondary, size: 16),
          Expanded(
            child: Slider(
              value: vm.speed, min: 0.1, max: 1.0, divisions: 9,
              activeColor: AppTheme.primary,
              inactiveColor: AppTheme.border,
              label: '${(vm.speed * 10).round()}/10',
              onChanged: (v) => vm.setSpeed(v),
            ),
          ),
          const Icon(Icons.speed, color: AppTheme.textSecondary, size: 16),
        ]),
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text('第 ${vm.currentStepIndex + 1} / 共 ${vm.totalSteps} 步',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
        ),
      ]),
    );
  }
}

class _Btn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Btn(this.icon, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
    IconButton(
      icon: Icon(icon, color: AppTheme.primary, size: 20),
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: AppTheme.btnBg,
        minimumSize: const Size(44, 36),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: AppTheme.border, width: 0.5),
        ),
      ),
    ),
    const SizedBox(height: 4),
    Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 9)),
  ]);
}
