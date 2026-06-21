import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/code_sandbox_viewmodel.dart';
import '../../utils/theme.dart';

class CodeSandboxPage extends StatefulWidget {
  const CodeSandboxPage({super.key});
  @override State<CodeSandboxPage> createState() => _State();
}

class _State extends State<CodeSandboxPage> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final vm = CodeSandboxViewModel();
        vm.init();
        return vm;
      },
      child: Scaffold(
        backgroundColor: AppTheme.bg,
        appBar: AppBar(
          backgroundColor: AppTheme.surface,
          title: const Text('Python 代码运行器'),
          actions: [
            Consumer<CodeSandboxViewModel>(builder: (_, vm, __) =>
              PopupMenuButton<int>(
                icon: const Icon(Icons.code, size: 18, color: AppTheme.textSecondary),
                tooltip: '示例代码',
                onSelected: (i) => vm.loadExample(i),
                itemBuilder: (_) => List.generate(
                  CodeSandboxViewModel.examples.length,
                  (i) => PopupMenuItem(value: i, child: Text(CodeSandboxViewModel.examples[i].$1, style: const TextStyle(fontSize: 13))),
                ),
              ),
            ),
          ],
        ),
        body: Consumer<CodeSandboxViewModel>(
          builder: (_, vm, __) => Column(children: [
            _Editor(vm: vm),
            _BtnBar(vm: vm),
            Expanded(child: _Result(vm: vm)),
            if (!kIsWeb) const SizedBox(
              width: 1, height: 1,
              child: AndroidView(viewType: 'com.algovisual.pydraw/pyodide_webview'),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Editor extends StatelessWidget {
  final CodeSandboxViewModel vm;
  const _Editor({required this.vm});
  @override Widget build(BuildContext context) => Container(
    height: 160, margin: const EdgeInsets.all(8),
    decoration: BoxDecoration(color: AppTheme.surface2, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppTheme.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.border))),
        child: Row(children: [
          const Icon(Icons.terminal, size: 14, color: AppTheme.textSecondary),
          const SizedBox(width: 6),
          const Text('Python 代码', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
          const Spacer(),
          GestureDetector(
            onTap: () => vm.clearCode(),
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: AppTheme.barSwapping.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.clear_all, size: 14, color: AppTheme.textSecondary),
                SizedBox(width: 4),
                Text('清除', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
              ]),
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () => vm.pasteFromClipboard(),
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.paste, size: 14, color: AppTheme.primary),
                SizedBox(width: 4),
                Text('粘贴', style: TextStyle(color: AppTheme.primary, fontSize: 11)),
              ]),
            ),
          ),
        ]),
      ),
      Expanded(child: TextField(
        controller: TextEditingController(text: vm.code),
        onChanged: (v) => vm.updateCode(v),
        maxLines: null, expands: true, textAlignVertical: TextAlignVertical.top,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppTheme.codeText, height: 1.5),
        decoration: const InputDecoration(contentPadding: EdgeInsets.all(10), border: InputBorder.none, hintText: '粘贴 Python 代码...', hintStyle: TextStyle(color: AppTheme.codeLineNum, fontSize: 12)),
        cursorColor: AppTheme.primary,
      )),
    ]),
  );
}

class _BtnBar extends StatelessWidget {
  final CodeSandboxViewModel vm;
  const _BtnBar({required this.vm});
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: SizedBox(height: 36, child: ElevatedButton.icon(
      onPressed: (vm.status == SandboxStatus.idle) ? () => vm.executeCode() : null,
      icon: (vm.status == SandboxStatus.running) ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.play_arrow, size: 18),
      label: Text(vm.status == SandboxStatus.loading ? '加载中 (${(vm.progress * 100).round()}%)' : vm.status == SandboxStatus.running ? '运行中...' : '运行代码'),
      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
    )),
  );
}

class _Result extends StatelessWidget {
  final CodeSandboxViewModel vm;
  const _Result({required this.vm});
  @override Widget build(BuildContext context) {
    if (vm.status == SandboxStatus.loading) return _LoadingPanel(vm: vm);
    if (vm.status == SandboxStatus.error) return _ErrorPanel(vm: vm);
    if (vm.textOutput != null) return _TextOutput(text: vm.textOutput!);
    if (vm.images.isNotEmpty) return _ImageList(images: vm.images);
    return const Center(child: Text('粘贴 Python 代码并点击运行', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)));
  }
}

class _TextOutput extends StatelessWidget {
  final String text;
  const _TextOutput({required this.text});
  @override Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.all(8), padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppTheme.surface2, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppTheme.border)),
    child: SingleChildScrollView(child: SelectableText(text, style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppTheme.codeText, height: 1.5)),
    ),
  );
}

class _LoadingPanel extends StatelessWidget {
  final CodeSandboxViewModel vm;
  const _LoadingPanel({required this.vm});
  String _formatTime(int s) {
    if (s < 60) return '${s}秒';
    return '${s ~/ 60}分${s % 60}秒';
  }
  @override Widget build(BuildContext context) {
    final pct = (vm.progress * 100).round();
    final isEarly = vm.progress < 0.3;
    return Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.terminal, size: 40, color: AppTheme.primary),
      const SizedBox(height: 24),
      ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(
        value: vm.progress > 0 ? vm.progress : null, minHeight: 8,
        backgroundColor: AppTheme.surface2, valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
      )),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('$pct%', style: const TextStyle(color: AppTheme.primary, fontSize: 14, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
        Text('已等待 ${_formatTime(vm.elapsedSeconds)}', style: const TextStyle(color: AppTheme.codeLineNum, fontSize: 12, fontFamily: 'monospace')),
      ]),
      const SizedBox(height: 16),
      Text(vm.stageText, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13), textAlign: TextAlign.center),
      const SizedBox(height: 20),
      if (isEarly) ...[
        const Text('首次加载需要初始化 Python 环境 (~20MB)', style: TextStyle(color: AppTheme.codeLineNum, fontSize: 11)),
        const SizedBox(height: 4),
        const Text('请耐心等待，手机上可能需要 30-90 秒', style: TextStyle(color: AppTheme.codeLineNum, fontSize: 11)),
      ],
    ])));
  }
}

class _ErrorPanel extends StatelessWidget {
  final CodeSandboxViewModel vm;
  const _ErrorPanel({required this.vm});
  @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(16), child: Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppTheme.barSwapping.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppTheme.barSwapping.withValues(alpha: 0.3))),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.error_outline, color: Color(0xFFF85149), size: 20),
        const SizedBox(width: 8),
        const Expanded(child: Text('加载失败', style: TextStyle(color: Color(0xFFF85149), fontWeight: FontWeight.bold, fontSize: 15))),
        if (vm.errorCode != null) Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: AppTheme.barSwapping.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4), border: Border.all(color: AppTheme.barSwapping.withValues(alpha: 0.4))),
          child: Text(vm.errorCode!, style: const TextStyle(color: Color(0xFFF85149), fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
        ),
      ]),
      const SizedBox(height: 12),
      Text(vm.errorMessage ?? '未知错误', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
      const SizedBox(height: 8),
      if (vm.errorHint != null) Text(vm.errorHint!, style: const TextStyle(color: AppTheme.codeLineNum, fontSize: 11)),
      const SizedBox(height: 16),
      SizedBox(width: double.infinity, height: 40, child: ElevatedButton.icon(
        onPressed: vm.retryLoading, icon: const Icon(Icons.refresh, size: 18), label: const Text('重新加载'),
        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.surface2, foregroundColor: AppTheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6), side: const BorderSide(color: AppTheme.border)),
        ),
      )),
    ]),
  )));
}

class _ImageList extends StatelessWidget {
  final List<String> images;
  const _ImageList({required this.images});
  @override Widget build(BuildContext context) => ListView.builder(
    padding: const EdgeInsets.all(8), itemCount: images.length,
    itemBuilder: (_, i) {
      try { final bytes = base64Decode(images[i]);
        return Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
          child: InteractiveViewer(maxScale: 4, child: Image.memory(Uint8List.fromList(bytes), fit: BoxFit.contain)));
      } catch (_) { return const SizedBox.shrink(); }
    },
  );
}
