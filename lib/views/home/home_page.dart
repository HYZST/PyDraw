import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/algorithm.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../utils/theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('算法可视化演示器'),
        backgroundColor: AppTheme.surface,
        actions: [
          IconButton(
    icon: const Icon(Icons.terminal, size: 20, color: AppTheme.accent),
    tooltip: 'Python 代码执行',
    onPressed: () { if (!kIsWeb) Navigator.pushNamed(context, '/code_sandbox'); },
  ),
          // 数据可视化入口
          IconButton(
            icon: const Icon(Icons.bar_chart, size: 20, color: AppTheme.primary),
            tooltip: '数据可视化',
            onPressed: () => Navigator.pushNamed(context, '/data_chart'),
          ),
        ],
      ),
      body: Consumer<HomeViewModel>(
        builder: (_, vm, _) {
          if (vm.algorithms.isEmpty) return const Center(child: CircularProgressIndicator());
          return Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, childAspectRatio: 0.85,
                crossAxisSpacing: 12, mainAxisSpacing: 12,
              ),
              itemCount: vm.algorithms.length,
              itemBuilder: (_, i) => _Card(algo: vm.algorithms[i]),
            ),
          );
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Algorithm algo;
  const _Card({required this.algo});
  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => Navigator.pushNamed(context, '/visualizer', arguments: algo),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(_icon(), size: 48, color: AppTheme.primary),
          const SizedBox(height: 12),
          Text(algo.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: AppTheme.textPrimary), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(algo.nameEn, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _Chip(algo.timeComplexity), const SizedBox(width: 8), _Chip(algo.spaceComplexity),
          ]),
        ]),
      ),
    ),
  );

  IconData _icon() {
    switch (algo.icon) {
      case 'bubble_chart': return Icons.bubble_chart;
      case 'speed': return Icons.speed;
      default: return Icons.code;
    }
  }
}

class _Chip extends StatelessWidget {
  final String text;
  const _Chip(this.text);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
    child: Text(text, style: const TextStyle(color: AppTheme.primary, fontSize: 11)),
  );
}
