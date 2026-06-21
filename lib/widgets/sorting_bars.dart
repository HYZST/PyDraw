import 'package:flutter/material.dart';
import '../models/sorting_state.dart';
import '../utils/theme.dart';

/// [SortingBars] 可动画柱状图组件。
/// 使用 AnimatedContainer 实现柱子高度和颜色的平滑过渡。
class SortingBars extends StatelessWidget {
  final SortingState state;
  final Duration duration;
  final Curve curve;

  const SortingBars({
    super.key,
    required this.state,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeInOutCubic,
  });

  @override
  Widget build(BuildContext context) {
    final arr = state.array;
    if (arr.isEmpty) return const SizedBox.shrink();

    final max = arr.reduce((a, b) => a > b ? a : b);
    if (max == 0) return const SizedBox.shrink();

    return LayoutBuilder(builder: (ctx, c) {
      final n = arr.length;
      final gap = 4.0;
      final bw = (c.maxWidth - gap * (n + 1)) / n;
      final ah = c.maxHeight - 28;

      return Stack(children: [
        Positioned.fill(
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children:
            List.generate(n, (i) {
              final v = arr[i];
              final h = (v / max) * ah;
              return Padding(
                padding: EdgeInsets.only(left: i == 0 ? gap : 0, right: gap),
                child: AnimatedContainer(
                  duration: duration, curve: curve,
                  width: bw, height: h,
                  decoration: BoxDecoration(
                    color: _color(i),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: AnimatedDefaultTextStyle(
                      duration: duration, curve: curve,
                      style: TextStyle(
                        color: h > ah * 0.5 ? Colors.white : Colors.white70,
                        fontSize: bw > 40 ? 11 : (bw > 25 ? 9 : 7),
                        fontWeight: FontWeight.w600,
                      ),
                      child: Text('$v'),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        Positioned(bottom: 0, left: 0, right: 0,
          child: Container(height: 1, color: AppTheme.border)),
      ]);
    });
  }

  Color _color(int i) {
    if (i == state.swapIndex1 || i == state.swapIndex2) return AppTheme.barSwapping;
    if (i == state.compareIndex1 || i == state.compareIndex2) return AppTheme.barComparing;
    if (i == state.pivotIndex) return AppTheme.barPivot;
    if (state.sortedIndices.contains(i)) return AppTheme.barSorted;
    return AppTheme.barDefault;
  }
}
