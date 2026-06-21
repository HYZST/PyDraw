import 'dart:math';
import 'package:flutter/material.dart';

enum ChartType { bar, line, pie, scatter, tree, area, ring, histogram, graph, shape }

class ChartDataPoint {
  final String label; final double value; final Color color;
  ChartDataPoint({required this.label, required this.value, this.color = const Color(0xFF58A6FF)});
}

class ChartTreeNode {
  final String label; final List<ChartTreeNode> children; Color color;
  ChartTreeNode({required this.label, this.children = const [], this.color = const Color(0xFF58A6FF)});
}

class GraphNode {
  final String id, label; final Color color;
  GraphNode({required this.id, required this.label, this.color = const Color(0xFF58A6FF)});
}

class GraphEdge {
  final String from, to, label;
  GraphEdge({required this.from, required this.to, this.label = ''});
}

class ShapeDef {
  final String kind; // circle rect line text
  final double x,y,w,h,r,x1,y1,x2,y2,size,strokeWidth;
  final String text,colorStr;
  final bool fill;
  Color get color {
    try { return Color(int.parse('FF${colorStr.replaceFirst('#','')}', radix: 16)); }
    catch (_) { return Colors.white; }
  }
  ShapeDef({required this.kind, this.x=0,this.y=0,this.w=0,this.h=0,this.r=0,
    this.x1=0,this.y1=0,this.x2=0,this.y2=0,this.size=14,this.strokeWidth=2,
    this.text='',this.colorStr='#58A6FF',this.fill=true});
}

class ChartInput {
  final ChartType type; final String title;
  final List<ChartDataPoint>? data; final ChartTreeNode? treeRoot;
  final List<GraphNode>? graphNodes; final List<GraphEdge>? graphEdges;
  final List<ShapeDef>? shapes;
  ChartInput({required this.type, required this.title, this.data, this.treeRoot, this.graphNodes, this.graphEdges, this.shapes});
}

class ChartPainter extends CustomPainter {
  final ChartInput input;
  ChartPainter({required this.input});

  @override void paint(Canvas c, Size s) {
    switch (input.type) {
      case ChartType.bar: _bar(c, s); break;
      case ChartType.line: _line(c, s); break;
      case ChartType.pie: _pie(c, s); break;
      case ChartType.scatter: _scatter(c, s); break;
      case ChartType.area: _area(c, s); break;
      case ChartType.ring: _ring(c, s); break;
      case ChartType.histogram: _hist(c, s); break;
      case ChartType.graph: _graph(c, s); break;
      case ChartType.shape: _shapes(c, s); break;
      case ChartType.tree: _tree(c, s, input.treeRoot, 0, s.width, 0, s.height); break;
    }
  }

  void _bar(Canvas c, Size s) {
    final d = input.data; if (d == null || d.isEmpty) return;
    final n = d.length, g = s.width / (n * 2 + 1), bw = g * 0.7, mx = d.map((x) => x.value).reduce((a, b) => a > b ? a : b), h = s.height - 30;
    for (var i = 0; i < n; i++) {
      final x = g * (i + 1) + bw * i, bh = (d[i].value / mx) * h, y = h - bh;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, bw, bh), const Radius.circular(3)), Paint()..color = d[i].color);
      _t(c, '${d[i].value.toInt()}', Offset(x + bw / 2, y - 4), Colors.white, 11, true);
      _t(c, d[i].label, Offset(x + bw / 2, h + 14), Colors.white70, 9, true);
    }
  }

  void _line(Canvas c, Size s) {
    final d = input.data; if (d == null || d.isEmpty) return;
    final n = d.length, mx = d.map((x) => x.value).reduce((a, b) => a > b ? a : b), ch = s.height - 40, cw = s.width - 40, sx = cw / (n - 1);
    final p = Path();
    for (var i = 0; i < n; i++) {
      final x = 20 + sx * i, y = ch - (d[i].value / mx) * ch;
      if (i == 0) p.moveTo(x, y); else p.lineTo(x, y);
      c.drawCircle(Offset(x, y), 4, Paint()..color = d[i].color);
      c.drawCircle(Offset(x, y), 5, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 1);
      _t(c, '${d[i].value.toInt()}', Offset(x, y - 10), Colors.white70, 10, true);
      _t(c, d[i].label, Offset(x, ch + 16), Colors.white70, 9, true);
    }
    c.drawPath(p, Paint()..color = const Color(0xFF58A6FF)..strokeWidth = 2.5);
  }

  void _pie(Canvas c, Size s) {
    final d = input.data; if (d == null || d.isEmpty) return;
    final t = d.fold<double>(0, (a, b) => a + b.value), cx = s.width / 2, cy = s.height / 2, r = min(cx, cy) - 30;
    double sa = -pi / 2;
    for (var i = 0; i < d.length; i++) {
      final sw = (d[i].value / t) * 2 * pi, pct = (d[i].value / t * 100).toStringAsFixed(1);
      c.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), sa, sw, true, Paint()..color = d[i].color);
      c.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), sa, sw, true, Paint()..color = Colors.white24..style = PaintingStyle.stroke..strokeWidth = 1);
      _t(c, '$pct%', Offset(cx + cos(sa + sw / 2) * (r - 20), cy + sin(sa + sw / 2) * (r - 20)), Colors.white, 12, true);
      sa += sw;
    }
  }

  void _scatter(Canvas c, Size s) {
    final d = input.data; if (d == null || d.isEmpty) return;
    final mx = d.map((x) => x.value).reduce((a, b) => a > b ? a : b), ch = s.height - 40, cw = s.width - 30;
    for (var i = 0; i < d.length; i++) {
      final x = 15 + (i / (d.length - 1)) * cw, y = ch - (d[i].value / mx) * ch;
      c.drawCircle(Offset(x, y), 6, Paint()..color = d[i].color);
      _t(c, d[i].label, Offset(x, ch + 14), Colors.white70, 8, true);
    }
  }

  void _area(Canvas c, Size s) {
    final d = input.data; if (d == null || d.isEmpty) return;
    final n = d.length, mx = d.map((x) => x.value).reduce((a, b) => a > b ? a : b), ch = s.height - 40, cw = s.width - 40, sx = cw / (n - 1);
    final p = Path();
    for (var i = 0; i < n; i++) {
      final x = 20 + sx * i, y = ch - (d[i].value / mx) * ch;
      if (i == 0) p.moveTo(x, y); else p.lineTo(x, y);
      c.drawCircle(Offset(x, y), 3, Paint()..color = d[i].color);
      _t(c, '${d[i].value.toInt()}', Offset(x, y - 8), Colors.white70, 9, true);
    }
    p.lineTo(20 + sx * (n - 1), ch); p.lineTo(20, ch); p.close();
    c.drawPath(p, Paint()..color = const Color(0xFF58A6FF).withValues(alpha: 0.3)..style = PaintingStyle.fill);
    c.drawPath(p, Paint()..color = const Color(0xFF58A6FF)..strokeWidth = 2);
    for (var i = 0; i < n; i++) _t(c, d[i].label, Offset(20 + sx * i, ch + 16), Colors.white70, 8, true);
  }

  void _ring(Canvas c, Size s) {
    final d = input.data; if (d == null || d.isEmpty) return;
    final t = d.fold<double>(0, (a, b) => a + b.value), cx = s.width / 2, cy = s.height / 2, r = min(cx, cy) - 30, ir = r * 0.55;
    double sa = -pi / 2;
    for (var i = 0; i < d.length; i++) {
      final sw = (d[i].value / t) * 2 * pi;
      c.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), sa, sw, true, Paint()..color = d[i].color);
      sa += sw;
    }
    c.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: ir), -pi / 2, 2 * pi, true, Paint()..color = const Color(0xFF1E1E1E));
    _t(c, '${t.toInt()}', Offset(cx, cy), Colors.white, 16, true);
  }

  void _hist(Canvas c, Size s) {
    final d = input.data; if (d == null || d.isEmpty) return;
    final n = d.length, g = s.width / (n + 1), bw = g * 0.5, mx = d.map((x) => x.value).reduce((a, b) => a > b ? a : b), ch = s.height - 30;
    for (var i = 0; i < n; i++) {
      final x = g * (i + 0.5) - bw / 2, bh = (d[i].value / mx) * ch, y = ch - bh;
      c.drawRect(Rect.fromLTWH(x, y, bw, bh), Paint()..color = d[i].color);
      _t(c, d[i].label, Offset(x + bw / 2, ch + 12), Colors.white70, 8, true);
    }
  }

  void _graph(Canvas c, Size s) {
    final nodes = input.graphNodes, edges = input.graphEdges;
    if (nodes == null || nodes.isEmpty) return;
    final cols = (sqrt(nodes.length).ceil()), rows = (nodes.length / cols).ceil();
    final gw = s.width / (cols + 1), gh = s.height / (rows + 2);
    final pos = <String, Offset>{};
    for (var i = 0; i < nodes.length; i++) pos[nodes[i].id] = Offset(gw * ((i % cols) + 1), gh * ((i ~/ cols) + 1) + 30);
    if (edges != null) for (final e in edges) {
      final isFB = e.label.startsWith('Q') || e.from.startsWith('G') && e.to.startsWith('G');
      final f = pos[e.from], t = pos[e.to];
      if (f == null || t == null) continue;
      c.drawLine(f, t, Paint()..color = Colors.white38..strokeWidth = 1.5);
      if (e.label.isNotEmpty) _t(c, e.label, Offset((f.dx + t.dx) / 2, (f.dy + t.dy) / 2), Colors.white60, 9, true);
    }
    for (final n in nodes) {
      final p = pos[n.id]; if (p == null) continue;
      final nw = s.width / cols * 0.5;
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: p, width: nw, height: 32), const Radius.circular(6));
      c.drawRRect(r, Paint()..color = n.color.withValues(alpha: 0.3));
      c.drawRRect(r, Paint()..color = n.color..style = PaintingStyle.stroke..strokeWidth = 1.5);
      _t(c, n.label, p, Colors.white, 11, true);
    }
  }

  void _tree(Canvas c, Size s, ChartTreeNode? n, double l, double r, double t, double b) {
    if (n == null) return;
    final mx = (l + r) / 2, bh = 28.0, y = t + 10;
    if (n.children.isNotEmpty) {
      final sp = (r - l) / (n.children.length + 1);
      for (var i = 0; i < n.children.length; i++) c.drawLine(Offset(mx, y + bh), Offset(l + sp * (i + 1), y + bh + 25), Paint()..color = Colors.white38..strokeWidth = 1);
    }
    final p = Paint()..color = n.color.withValues(alpha: 0.3);
    final rr = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(mx, y + bh / 2), width: r - l - 10, height: bh), const Radius.circular(5));
    c.drawRRect(rr, p); c.drawRRect(rr, Paint()..color = n.color..style = PaintingStyle.stroke..strokeWidth = 1.5);
    _t(c, n.label, Offset(mx, y + bh / 2), Colors.white, 10, true);
    if (n.children.isNotEmpty) {
      final ch = (r - l) / (n.children.length + 1);
      for (var i = 0; i < n.children.length; i++) _tree(c, s, n.children[i], l + ch * i, l + ch * (i + 2), y + bh + 30, b);
    }
  }

  void _t(Canvas c, String txt, Offset o, Color cl, double sz, bool center) {
    final tp = TextPainter(text: TextSpan(text: txt, style: TextStyle(color: cl, fontSize: sz)), textDirection: TextDirection.ltr)..layout();
    final dx = center ? o.dx - tp.width / 2 : o.dx;
    tp.paint(c, Offset(dx, o.dy - tp.height / 2));
  }

  @override bool shouldRepaint(ChartPainter old) => true;

  void _shapes(Canvas c, Size s) {
    final shapes = input.shapes;
    if (shapes == null || shapes.isEmpty) return;
    // 画布基准尺寸 200x250，自动缩放坐标系
    final sx = s.width / 200, sy = s.height / 250, sc = (sx + sy) / 2;
    for (final sh in shapes) {
      final paint = Paint()..color = sh.color..style = sh.fill ? PaintingStyle.fill : PaintingStyle.stroke..strokeWidth = sh.strokeWidth * sc;
      switch (sh.kind) {
        case 'circle': c.drawCircle(Offset(sh.x * sx, sh.y * sy), sh.r * sc, paint); break;
        case 'ellipse': c.drawOval(Rect.fromCenter(center: Offset(sh.x * sx, sh.y * sy), width: sh.w * sx, height: sh.h * sy), paint); break;
        case 'rect': c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(sh.x * sx, sh.y * sy, sh.w * sx, sh.h * sy), Radius.circular(sh.r * sc > 0 ? sh.r * sc : 0)), paint); break;
        case 'line': c.drawLine(Offset(sh.x1 * sx, sh.y1 * sy), Offset(sh.x2 * sx, sh.y2 * sy), paint); break;
        case 'text': _t(c, sh.text, Offset(sh.x * sx, sh.y * sy), sh.color, sh.size * sc, true); break;
        case 'arc': c.drawArc(Rect.fromLTWH(sh.x * sx, sh.y * sy, sh.w * sx, sh.h * sy), 0, 2*3.14159, sh.fill, paint); break;
      }
    }
  }

}

class ChartWidget extends StatelessWidget {
  final ChartInput input; final double? height;
  const ChartWidget({super.key, required this.input, this.height});
  @override Widget build(BuildContext context) => Container(height: height ?? 300,
    decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFF30363D))),
    child: Column(children: [
      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF30363D)))),
        child: Row(children: [const Icon(Icons.bar_chart, size: 14, color: Color(0xFF8B949E)), const SizedBox(width: 6), Text(input.title, style: const TextStyle(color: Color(0xFF8B949E), fontSize: 11))]),
      ),
      Expanded(child: Padding(padding: const EdgeInsets.all(12), child: CustomPaint(painter: ChartPainter(input: input), size: Size.infinite))),
    ]),
  );
}
