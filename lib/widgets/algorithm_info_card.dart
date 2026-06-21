import 'package:flutter/material.dart';
import '../models/algorithm.dart';
import '../utils/theme.dart';

/// [AlgorithmInfoCard] 可折叠的算法说明卡片。
/// 显示复杂度对比表（最好/最差/平均）和中文原理解释。
class AlgorithmInfoCard extends StatelessWidget {
  final Algorithm algorithm;
  final bool initiallyExpanded;

  const AlgorithmInfoCard({
    super.key,
    required this.algorithm,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        shape: const Border(),
        collapsedShape: const Border(),
        leading: const Icon(Icons.info_outline, size: 18, color: AppTheme.primary),
        title: const Text('算法说明',
            style: TextStyle(color: AppTheme.textPrimary, fontSize: 13)),
        children: [
          // 复杂度对比表
          _Row(label: '最优时间复杂度', value: algorithm.bestTime, accent: AppTheme.barSorted),
          _Row(label: '最差时间复杂度', value: algorithm.worstTime, accent: AppTheme.barSwapping),
          _Row(label: '平均时间复杂度', value: algorithm.avgTime, accent: AppTheme.primary),
          _Row(label: '空间复杂度', value: algorithm.spaceComplexity, accent: AppTheme.accent),
          const SizedBox(height: 12),
          // 原理说明
          Text(
            algorithm.principle,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label, value;
  final Color accent;
  const _Row({required this.label, required this.value, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: accent, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        const Spacer(),
        Text(value, style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
