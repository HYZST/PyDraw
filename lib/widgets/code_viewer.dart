import 'package:flutter/material.dart';
import '../utils/theme.dart';

/// [CodeViewer] 算法伪代码展示与同步高亮组件。
///
/// 接收 [codeLines]（伪代码行列表）和 [highlightedLine]（当前高亮行号），
/// 自动滚动到高亮行并高亮展示。
/// 宽度自适应：窄屏时折叠为可滑动的对话框/底部弹出。
///
/// ## 性能
/// 使用 [ListView.builder] + [Scrollable] 仅渲染可视行，高亮行变化
/// 时通过 [ScrollController] 自动滚动到对应位置。
class CodeViewer extends StatefulWidget {
  final List<String> codeLines;
  final int highlightedLine;

  const CodeViewer({
    super.key,
    required this.codeLines,
    this.highlightedLine = -1,
  });

  @override
  State<CodeViewer> createState() => _CodeViewerState();
}

class _CodeViewerState extends State<CodeViewer> {
  final _scrollCtrl = ScrollController();
  int _prevLine = -1;

  @override
  void didUpdateWidget(CodeViewer old) {
    super.didUpdateWidget(old);
    final line = widget.highlightedLine;
    if (line != _prevLine && line >= 0 && line < widget.codeLines.length) {
      _prevLine = line;
      // 计算目标偏移：每行 28px，滚动到可视区域居中
      final target = (line * 28.0) - 40;
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          target.clamp(0.0, _scrollCtrl.position.maxScrollExtent),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lines = widget.codeLines;
    if (lines.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface2,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题栏
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.border, width: 0.5)),
            ),
            child: const Row(children: [
              Icon(Icons.code, size: 14, color: AppTheme.textSecondary),
              SizedBox(width: 6),
              Text('算法伪代码', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
            ]),
          ),
          // 代码行
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemCount: lines.length,
              itemBuilder: (_, i) {
                final highlighted = i == widget.highlightedLine;
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  color: highlighted ? AppTheme.codeHighlightBg : Colors.transparent,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 行号
                      SizedBox(
                        width: 24,
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            color: highlighted ? AppTheme.textPrimary : AppTheme.codeLineNum,
                            fontSize: 11,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                      // 代码文本
                      Expanded(
                        child: Text(
                          lines[i],
                          style: TextStyle(
                            color: highlighted ? AppTheme.primary : AppTheme.codeText,
                            fontSize: 12,
                            fontFamily: 'monospace',
                            fontWeight: highlighted ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
