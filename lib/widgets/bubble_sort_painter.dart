import 'package:flutter/material.dart';
import '../models/sorting_state.dart';
import '../utils/theme.dart';

/// [BubbleSortPainter] 冒泡排序柱状图绘制器。
///
/// 根据 [SortingState] 绘制一组彩色柱状图：
/// - 默认状态：蓝色 ([AppTheme.barDefault])
/// - 正在比较：黄色 ([AppTheme.barComparing])
/// - 正在交换：红色 ([AppTheme.barSwapping])
/// - 已排序完成：绿色 ([AppTheme.barSorted])
///
/// ## 性能优化
/// - 重写 [shouldRepaint]，仅在 [SortingState] 发生变化时才触发重绘。
/// - 使用 [PaintingStyle.fill] 直接填充，避免额外描边开销。
class BubbleSortPainter extends CustomPainter {
  /// 当前排序状态快照
  final SortingState state;

  /// 柱状图之间和边距的间距（逻辑像素）
  final double barSpacing;

  /// 圆角半径
  final double borderRadius;

  BubbleSortPainter({
    required this.state,
    this.barSpacing = 4.0,
    this.borderRadius = 4.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (state.array.isEmpty) return;

    final n = state.array.length;
    if (n == 0) return;

    // 计算每根柱子的宽度
    final totalSpacing = barSpacing * (n + 1);
    final barWidth = (size.width - totalSpacing) / n;

    // 找出数组中的最大值，用于归一化柱高
    final maxValue = state.array.reduce((a, b) => a > b ? a : b);
    if (maxValue == 0) return;

    // 可用绘制高度（留出底部标签空间）
    final paintHeight = size.height - 20;

    for (var i = 0; i < n; i++) {
      final value = state.array[i];

      // 计算柱子的位置和高度
      final x = barSpacing + i * (barWidth + barSpacing);
      final barHeight = (value / maxValue) * paintHeight;
      final y = paintHeight - barHeight;

      // 根据状态确定颜色
      final color = _getBarColor(i);

      // 绘制柱子
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, barWidth, barHeight),
        Radius.circular(borderRadius),
      );

      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      canvas.drawRRect(rect, paint);

      // 绘制柱子顶部的数值标签
      final textPainter = TextPainter(
        text: TextSpan(
          text: value.toString(),
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: _getFontSize(barWidth),
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout(maxWidth: barWidth);
      textPainter.paint(
        canvas,
        Offset(x + (barWidth - textPainter.width) / 2, y - textPainter.height - 2),
      );
    }
  }

  /// 根据当前步骤状态返回柱子的颜色
  Color _getBarColor(int index) {
    // 优先检查：正在交换 → 红色
    if (index == state.swapIndex1 || index == state.swapIndex2) {
      return AppTheme.barSwapping;
    }
    // 正在比较 → 黄色
    if (index == state.compareIndex1 || index == state.compareIndex2) {
      return AppTheme.barComparing;
    }
    // 已排序 → 绿色
    if (state.sortedIndices.contains(index)) {
      return AppTheme.barSorted;
    }
    // 默认 → 蓝色
    return AppTheme.barDefault;
  }

  /// 根据柱子宽度自动调整字体大小
  double _getFontSize(double barWidth) {
    if (barWidth > 60) return 14;
    if (barWidth > 40) return 12;
    if (barWidth > 25) return 10;
    return 8;
  }

  /// ## 性能关键：shouldRepaint
  /// 仅当新旧 [SortingState] 不同时才触发重绘。
  /// 避免因父组件无关的重建导致不必要的 paint 调用。
  @override
  bool shouldRepaint(covariant BubbleSortPainter oldDelegate) {
    return oldDelegate.state != state;
  }
}
