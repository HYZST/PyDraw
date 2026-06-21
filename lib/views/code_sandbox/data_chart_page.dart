import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/charts/chart_painter.dart';
import '../../utils/theme.dart';

class DataChartPage extends StatefulWidget {
  const DataChartPage({super.key});
  @override State<DataChartPage> createState() => _State();
}

class _State extends State<DataChartPage> {
  final _ctrl = TextEditingController();
  List<ChartDataPoint> _parseDataPoints(List<dynamic>? list, Map<String, dynamic> json) {
    if (list != null && list.isNotEmpty) {
      // 标准格式：[{"label":"A","value":10}]
      if (list[0] is Map) return list.map((d) {
        final m = d as Map<String, dynamic>;
        return ChartDataPoint(
          label: (m['label'] ?? m['name'] ?? m['x'] ?? '') as String,
          value: (m['value'] ?? m['y'] ?? 0).runtimeType == String ? double.tryParse(m['value']?.toString() ?? '0') ?? 0 : (m['value'] ?? 0).toDouble(),
          color: _pc(m['color'] as String?),        );
      }).toList();
    }
    // 简化格式：["A","B","C"] 只有标签没有数值时用默认值
    if (json['values'] != null) {
      final vals = json['values'] as List<dynamic>;
      if (list != null) return List.generate(list.length, (i) => ChartDataPoint(
        label: list[i].toString(),
        value: i < vals.length ? (vals[i] as num).toDouble() : 0,
      ));
    }
    return [];
  }

  String _autoDetectType(Map<String, dynamic> json) {
    var t = json['type'] as String?;
    if (t != null) return t;
    // 自动推断：根据字段名匹配
    if (json['tree'] != null || json['root'] != null || json['children'] != null) return 'tree';
    if (json['nodes'] != null && json['edges'] != null) return 'graph';
    if (json['nodes'] != null) return 'graph';
    if (json['mermaid'] != null || json['edges'] != null) return 'graph';
    if (json['shapes'] != null) return 'shape';
    if (json['input'] != null || json['output'] != null) return 'graph';
    if (json['data'] != null) return 'bar';
    if (json['labels'] != null && json['values'] != null) return 'bar';
    return 'bar';  // 默认柱状图
  }

  ChartInput? _chart;
  String? _error;

  static const _examples = [
    ('排序算法性能对比', r'''{
  "type": "bar",
  "title": "排序算法性能对比（随机数组 1000 元素）",
  "data": [
    {"label": "冒泡排序", "value": 45, "color": "#F85149"},
    {"label": "选择排序", "value": 35, "color": "#F85149"},
    {"label": "插入排序", "value": 30, "color": "#F0C929"},
    {"label": "快速排序", "value": 12, "color": "#3FB950"},
    {"label": "归并排序", "value": 15, "color": "#3FB950"},
    {"label": "堆排序",   "value": 18, "color": "#58A6FF"},
    {"label": "基数排序", "value": 22, "color": "#BC8CFF"}
  ]
}'''),
    ('算法分类树', r'''{
  "type": "tree",
  "title": "算法分类树",
  "tree": {
    "label": "算法", "color": "#58A6FF",
    "children": [
      {"label": "排序算法", "color": "#3FB950",
       "children": [
         {"label": "冒泡排序", "color": "#F85149", "children": []},
         {"label": "快速排序", "color": "#F0C929", "children": []},
         {"label": "归并排序", "color": "#58A6FF", "children": []}
       ]},
      {"label": "搜索算法", "color": "#F0C929",
       "children": [
         {"label": "线性搜索", "color": "#BC8CFF", "children": []},
         {"label": "二分搜索", "color": "#79C0FF", "children": []}
       ]},
      {"label": "图算法", "color": "#BC8CFF",
       "children": [
         {"label": "DFS", "color": "#3FB950", "children": []},
         {"label": "BFS", "color": "#F85149", "children": []}
       ]}
    ]
  }
}'''),
    ('状态转移图示例', r'''{
  "type": "tree",
  "title": "DFA 状态转移图：是否包含 'ab'",
  "tree": {
    "label": "q0 (起始)", "color": "#58A6FF",
    "children": [
      {"label": "q1 (读a)", "color": "#F0C929",
       "children": [
         {"label": "q2 (已读ab ✅)", "color": "#3FB950", "children": []}
       ]
      },
      {"label": "q3 (读其他)", "color": "#8B949E", "children": [
        {"label": "q3 (其他)", "color": "#8B949E", "children": []}
      ]}
    ]
  }
}'''),
    ('数据结构树', r'''{
  "type": "tree",
  "title": "数据结构分类",
  "tree": {
    "label": "数据结构", "color": "#58A6FF",
    "children": [
      {"label": "线性结构", "color": "#3FB950",
       "children": [
         {"label": "数组", "color": "#79C0FF", "children": []},
         {"label": "链表", "color": "#79C0FF", "children": []},
         {"label": "栈", "color": "#79C0FF", "children": []},
         {"label": "队列", "color": "#79C0FF", "children": []}
       ]},
      {"label": "树形结构", "color": "#F0C929",
       "children": [
         {"label": "二叉树", "color": "#BC8CFF", "children": []},
         {"label": "堆", "color": "#BC8CFF", "children": []},
         {"label": "Trie", "color": "#BC8CFF", "children": []}
       ]},
      {"label": "图", "color": "#F85149",
       "children": [
         {"label": "有向图", "color": "#F85149", "children": []},
         {"label": "无向图", "color": "#F85149", "children": []},
         {"label": "加权图", "color": "#F85149", "children": []}
       ]}
    ]
  }
}'''),
    ('SR 触发器逻辑图', r'''{
  "type": "graph",
  "title": "SR 触发器逻辑图",
  "nodes": [
    {"id": "S",  "label": "S",   "color": "#F85149"},
    {"id": "R",  "label": "R",   "color": "#F85149"},
    {"id": "G1", "label": "\u4e0e\u975e\u95e81", "color": "#58A6FF"},
    {"id": "G2", "label": "\u4e0e\u975e\u95e82", "color": "#58A6FF"},
    {"id": "Q",  "label": "Q",   "color": "#3FB950"},
    {"id": "Qb", "label": "Q\u0305", "color": "#BC8CFF"}
  ],
  "edges": [
    {"from": "S",  "to": "G1"},
    {"from": "R",  "to": "G2"},
    {"from": "G1", "to": "Q"},
    {"from": "G2", "to": "Qb"},
    {"from": "G1", "to": "G2"},
    {"from": "G2", "to": "G1"}
  ]
}'''),
    ('基础图形组合', r'''{
  "type": "shape",
  "title": "小房子",
  "shapes": [
    {"kind": "rect", "x": 20, "y": 60, "w": 160, "h": 120, "fill": true, "color": "#58A6FF"},
    {"kind": "line", "x1": 100, "y1": 20, "x2": 20, "y2": 60, "color": "#F85149", "strokeWidth": 3},
    {"kind": "line", "x1": 100, "y1": 20, "x2": 180, "y2": 60, "color": "#F85149", "strokeWidth": 3},
    {"kind": "rect", "x": 40, "y": 120, "w": 30, "h": 60, "fill": true, "color": "#8B949E"},
    {"kind": "rect", "x": 120, "y": 80, "w": 25, "h": 25, "fill": true, "color": "#F0C929"},
    {"kind": "rect", "x": 150, "y": 80, "w": 25, "h": 25, "fill": true, "color": "#F0C929"},
    {"kind": "circle", "x": 100, "y": 230, "r": 10, "fill": true, "color": "#3FB950"}
  ]
}'''),
  ];

  @override void initState() { super.initState(); _ctrl.text = _examples[0].$2; }
  @override void dispose() { _ctrl.dispose(); super.dispose(); }

  void _render() {
    setState(() { _chart = null; _error = null; });
    try {
      final json = jsonDecode(_ctrl.text) as Map<String, dynamic>;
      final t = _autoDetectType(json);
      final title = json['title'] as String? ?? '图表';
      if (t == 'bar') {
        final list = json['data'] as List<dynamic>?;
        if (list == null || list.isEmpty) throw 'data 为空';
        final pts = list.map((d) {
          final m = d as Map<String, dynamic>;
          return ChartDataPoint(
            label: m['label'] as String? ?? '',
            value: (m['value'] as num).toDouble(),
            color: _pc(m['color'] as String?),
          );
        }).toList();
        _chart = ChartInput(type: ChartType.bar, title: title, data: pts);
      } else if (t == 'line') {
        final list = json['data'] as List<dynamic>?;
        if (list == null || list.isEmpty) throw 'data 为空';
        final pts = list.map((d) {
          final m = d as Map<String, dynamic>;
          return ChartDataPoint(label: m['label'] as String? ?? '', value: (m['value'] as num).toDouble(), color: _pc(m['color'] as String?));
        }).toList();
        _chart = ChartInput(type: ChartType.line, title: title, data: pts);
      } else if (t == 'pie') {
        final list = json['data'] as List<dynamic>?;
        if (list == null || list.isEmpty) throw 'data 为空';
        final pts = list.map((d) {
          final m = d as Map<String, dynamic>;
          return ChartDataPoint(label: m['label'] as String? ?? '', value: (m['value'] as num).toDouble(), color: _pc(m['color'] as String?));
        }).toList();
        _chart = ChartInput(type: ChartType.pie, title: title, data: pts);
      } else if (t == 'scatter') {
        final list = json['data'] as List<dynamic>?;
        if (list == null) throw 'Missing data array';
        final pts = _parseDataPoints(list, json);
        _chart = ChartInput(type: ChartType.scatter, title: title, data: pts);
      } else if (t == 'area') {
        final list = json['data'] as List<dynamic>?;
        if (list == null || list.isEmpty) throw 'data 为空';
        _chart = ChartInput(type: ChartType.area, title: title, data: list.map((d) { final m = d as Map<String, dynamic>; return ChartDataPoint(label: m['label'] as String? ?? '', value: (m['value'] as num).toDouble(), color: _pc(m['color'] as String?)); }).toList());
      } else if (t == 'ring') {
        final list = json['data'] as List<dynamic>?;
        if (list == null || list.isEmpty) throw 'data 为空';
        _chart = ChartInput(type: ChartType.ring, title: title, data: list.map((d) { final m = d as Map<String, dynamic>; return ChartDataPoint(label: m['label'] as String? ?? '', value: (m['value'] as num).toDouble(), color: _pc(m['color'] as String?)); }).toList());
      } else if (t == 'histogram') {
        final list = json['data'] as List<dynamic>?;
        if (list == null || list.isEmpty) throw 'data 为空';
        _chart = ChartInput(type: ChartType.histogram, title: title, data: list.map((d) { final m = d as Map<String, dynamic>; return ChartDataPoint(label: m['label'] as String? ?? '', value: (m['value'] as num).toDouble(), color: _pc(m['color'] as String?)); }).toList());
      } else if (t == 'shape') {
        final list = json['shapes'] as List<dynamic>?;
        if (list == null || list.isEmpty) throw 'Missing shapes array';
        final defs = list.map((d) {
          final m = d as Map<String, dynamic>;
          return ShapeDef(
            kind: m['kind'] as String? ?? 'rect',
            x: (m['x'] ?? 0).toDouble(), y: (m['y'] ?? 0).toDouble(),
            w: (m['w'] ?? 0).toDouble(), h: (m['h'] ?? 0).toDouble(),
            r: (m['r'] ?? 0).toDouble(), size: (m['size'] ?? 14).toDouble(),
            x1: (m['x1'] ?? 0).toDouble(), y1: (m['y1'] ?? 0).toDouble(),
            x2: (m['x2'] ?? 0).toDouble(), y2: (m['y2'] ?? 0).toDouble(),
            strokeWidth: (m['strokeWidth'] ?? 2).toDouble(),
            text: m['text'] as String? ?? '',
            colorStr: m['color'] as String? ?? '#58A6FF',
            fill: m['fill'] as bool? ?? true,
          );
        }).toList();
        _chart = ChartInput(type: ChartType.shape, title: title, shapes: defs);
      } else if (t == 'graph') {
        var nodes = (json['nodes'] as List<dynamic>?)?.map((n) { final m = n as Map<String, dynamic>; return GraphNode(id: m['id'] as String? ?? '', label: m['label'] as String? ?? '', color: _pc(m['color'] as String?)); }).toList();
        var edges = (json['edges'] as List<dynamic>?)?.map((e) { final m = e as Map<String, dynamic>; return GraphEdge(from: m['from'] as String? ?? '', to: m['to'] as String? ?? '', label: m['label'] as String? ?? ''); }).toList();
        // 自动从 input/output 构建交叉耦合触发器结构
        if (nodes == null || nodes.isEmpty) {
          nodes = []; edges = [];
          final inputs = (json['input'] ?? json['inputs']) as List<dynamic>? ?? [];
          final outputs = (json['output'] ?? json['outputs']) as List<dynamic>? ?? [];
          // 核心逻辑门节点（与非门）
          nodes!.add(GraphNode(id: 'G1', label: '与非门1', color: Color(0xFF58A6FF)));
          nodes!.add(GraphNode(id: 'G2', label: '与非门2', color: Color(0xFF58A6FF)));
          // 输入节点
          for (var i = 0; i < inputs.length && i < 2; i++) {
            final label = inputs[i].toString().replaceAll(RegExp(r'\\overline|{|}'), '').replaceAll('置位', '').replaceAll('复位', '').replaceAll('低有效', '').replaceAll('(', '').replaceAll(')', '').trim();
            if (label.isNotEmpty) nodes!.add(GraphNode(id: 'IN$i', label: label, color: const Color(0xFFF85149)));
          }
          // 输出节点
          for (var i = 0; i < outputs.length && i < 2; i++) {
            var label = outputs[i].toString().replaceAll(RegExp(r'\\overline|{|}'), '').replaceAll('现态', '').replaceAll('反相输出', '').trim();
            if (label.startsWith('Q')) label = label.substring(0, 1);
            if (label.isNotEmpty) nodes!.add(GraphNode(id: 'OUT$i', label: label, color: const Color(0xFF3FB950)));
          }
          // 交叉耦合连线: IN→G1, G1→OUT1, IN→G2, G2→OUT2, G1↔G2
          edges!.add(GraphEdge(from: 'IN0', to: 'G1'));
          edges!.add(GraphEdge(from: 'IN1', to: 'G2'));
          edges!.add(GraphEdge(from: 'G1', to: 'OUT0'));
          edges!.add(GraphEdge(from: 'G2', to: 'OUT1'));
          edges!.add(GraphEdge(from: 'G1', to: 'G2', label: 'Q'));
          edges!.add(GraphEdge(from: 'G2', to: 'G1', label: 'Q' + String.fromCharCode(773)));
        }
        if (nodes == null || nodes.isEmpty) throw 'nodes 为空，请提供 nodes 和 edges 字段';
        _chart = ChartInput(type: ChartType.graph, title: title, graphNodes: nodes, graphEdges: edges);
      } else if (t == 'tree') {
        final tj = json['tree'] as Map<String, dynamic>?;
        if (tj == null) throw 'tree 字段缺失';
        _chart = ChartInput(type: ChartType.tree, title: title, treeRoot: _pt(tj));
      } else throw 'Unsupported chart type: $t. Use: bar/line/pie/scatter/tree/area/ring/histogram/graph';
    } catch (e) { _error = '$e'; }
  }

  ChartTreeNode _pt(Map<String, dynamic> j) {
    final ch = (j['children'] as List<dynamic>?)?.map((c) => _pt(c as Map<String, dynamic>)).toList() ?? [];
    return ChartTreeNode(label: j['label'] as String? ?? '', color: _pc(j['color'] as String?), children: ch);
  }

  Color _pc(String? hex) {
    if (hex == null) return const Color(0xFF58A6FF);
    try { return Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16)); } catch (_) { return const Color(0xFF58A6FF); }
  }

  @override Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.bg,
    appBar: AppBar(backgroundColor: AppTheme.surface, title: const Text('数据可视化'), actions: [  PopupMenuButton<int>(    icon: const Icon(Icons.auto_graph, size: 18, color: AppTheme.textSecondary),    tooltip: '选择示例',    onSelected: (i) { _ctrl.text = _examples[i].$2; _render(); },    itemBuilder: (_) => List.generate(_examples.length, (i) => PopupMenuItem(value: i, child: Text(_examples[i].$1, style: const TextStyle(fontSize: 13)))),  ),]),
    body: Column(children: [
      Expanded(flex: 4, child: _Editor(ctrl: _ctrl)),
      Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), child: SizedBox(height: 36, child: ElevatedButton.icon(
        onPressed: _render,
        icon: const Icon(Icons.play_arrow, size: 18),
        label: const Text('渲染图表'),
        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
      ))),
      Expanded(flex: 6, child: _Result(chart: _chart, error: _error)),
    ]),
  );
}

class _Editor extends StatelessWidget {
  final TextEditingController ctrl;
  const _Editor({required this.ctrl});
  @override Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.all(8),
    decoration: BoxDecoration(color: AppTheme.surface2, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppTheme.border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.border))),
        child: const Row(children: [Icon(Icons.terminal, size: 14, color: AppTheme.textSecondary), SizedBox(width: 6), Text('JSON Data', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11))]),
      ),
      Expanded(child: TextField(controller: ctrl, maxLines: null, expands: true, textAlignVertical: TextAlignVertical.top,
        style: const TextStyle(fontFamily: 'Consolas,monospace', fontSize: 12, color: AppTheme.codeText, height: 1.5),
        decoration: const InputDecoration(contentPadding: EdgeInsets.all(10), border: InputBorder.none, hintText: '输入 JSON 数据', hintStyle: TextStyle(color: AppTheme.codeLineNum, fontSize: 12)),
        cursorColor: AppTheme.primary,
      )),
    ]),
  );
}

class _Result extends StatelessWidget {
  final ChartInput? chart;
  final String? error;
  const _Result({this.chart, this.error});
  @override Widget build(BuildContext context) {
    if (error != null) return Container(margin: const EdgeInsets.all(8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppTheme.barSwapping.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: AppTheme.barSwapping.withValues(alpha: 0.3))),
      child: Text(error!, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)));
    if (chart != null) return Padding(padding: const EdgeInsets.all(8), child: ChartWidget(input: chart!));
    return const Center(child: Text('输入 JSON 数据，点击「渲染图表」查看', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)));
  }
}
