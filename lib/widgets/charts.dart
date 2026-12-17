import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme.dart';

void drawDashedPath(Canvas canvas, Path path, Paint paint,
    {double dash = 3, double gap = 3}) {
  for (final metric in path.computeMetrics()) {
    var d = 0.0;
    while (d < metric.length) {
      final next = math.min(d + dash, metric.length);
      canvas.drawPath(metric.extractPath(d, next), paint);
      d = next + gap;
    }
  }
}

TextPainter _layoutText(String text, TextStyle style) =>
    TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)
      ..layout();

// ───────────────────────── Mini curva del encabezado ─────────────────────────

class Sparkline extends StatelessWidget {
  const Sparkline({super.key, this.height = 44});
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: _SparklinePainter()),
      );
}

class _SparklinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Mismas curvas que el SVG del prototipo (viewBox 160x44), escaladas.
    final m = Matrix4.diagonal3Values(size.width / 160, size.height / 44, 1).storage;
    final real = (Path()
          ..moveTo(0, 38)
          ..cubicTo(20, 20, 30, 12, 45, 14)
          ..cubicTo(60, 16, 70, 8, 85, 9)
          ..cubicTo(100, 10, 120, 6, 160, 6))
        .transform(m);
    final plan = (Path()
          ..moveTo(0, 40)
          ..cubicTo(20, 24, 32, 16, 46, 17)
          ..cubicTo(60, 18, 72, 12, 86, 12)
          ..cubicTo(100, 12, 122, 9, 160, 8))
        .transform(m);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF7FB8FF);
    canvas.drawPath(real, paint);
    drawDashedPath(canvas, plan, paint..color = const Color(0xFF7CCB6A));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ───────────────────────── Medidor semicircular ─────────────────────────

class SemiGauge extends StatelessWidget {
  const SemiGauge({super.key, required this.fraction, required this.color});
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 80,
        height: 46,
        child: CustomPaint(painter: _GaugePainter(fraction, color)),
      );
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.fraction, this.color);
  final double fraction;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height - 6),
      radius: size.width / 2 - 10,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, paint..color = AppColors.segmentBg);
    canvas.drawArc(rect, math.pi, math.pi * fraction.clamp(0.0, 1.0), false,
        paint..color = color);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.fraction != fraction || old.color != color;
}

// ───────────────────────── Gráfico de avance ─────────────────────────

/// Barras real/previsto por quincena con curva acumulada (eje derecho).
/// Si [onSelect] no es nulo, se puede tocar o arrastrar para ver el detalle.
class ProgressChart extends StatelessWidget {
  const ProgressChart({
    super.key,
    required this.data,
    this.height = 240,
    this.showAxes = true,
    this.showCumulative = true,
    this.selected,
    this.onSelect,
  });

  final List<Period> data;
  final double height;
  final bool showAxes, showCumulative;
  final int? selected;
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = Size(constraints.maxWidth, height);
      final layout = _ChartLayout(size, data.length, showAxes);
      void pick(Offset p) => onSelect?.call(layout.indexAt(p.dx));
      final p = selected == null ? null : data[selected!];
      return Semantics(
        label: p == null
            ? 'Gráfico de avance real y previsto por quincena'
            : 'Quincena ${p.label}: real ${fmt(p.real)}, previsto ${fmt(p.plan)}',
        child: GestureDetector(
          onTapDown: onSelect == null ? null : (d) => pick(d.localPosition),
          onHorizontalDragUpdate:
              onSelect == null ? null : (d) => pick(d.localPosition),
          child: CustomPaint(
            size: size,
            painter: _ProgressPainter(
              data: data,
              layout: layout,
              showAxes: showAxes,
              showCumulative: showCumulative,
              selected: selected,
            ),
          ),
        ),
      );
    });
  }
}

class _ChartLayout {
  _ChartLayout(this.size, this.count, bool axes)
      : left = axes ? 24 : 2,
        right = axes ? 30 : 2,
        top = axes ? 10 : 4,
        bottom = axes ? 20 : 0;

  static const maxBar = 16.0;

  final Size size;
  final int count;
  final double left, right, top, bottom;

  double get plotW => size.width - left - right;
  double get plotH => size.height - top - bottom;
  double get group => plotW / count;
  double centerX(int i) => left + group * (i + .5);
  int indexAt(double x) => ((x - left) / group).floor().clamp(0, count - 1);
  double yBar(double v) => top + plotH * (1 - v / maxBar);
  double yCum(double v) => top + plotH * (1 - v / 100);
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter({
    required this.data,
    required this.layout,
    required this.showAxes,
    required this.showCumulative,
    required this.selected,
  });

  final List<Period> data;
  final _ChartLayout layout;
  final bool showAxes, showCumulative;
  final int? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final l = layout;
    const axisStyle = TextStyle(fontSize: 10, color: AppColors.muted);

    if (showAxes) {
      final grid = Paint()
        ..color = AppColors.divider
        ..strokeWidth = 1;
      for (var k = 0; k <= 4; k++) {
        final y = l.top + l.plotH * (1 - k / 4);
        canvas.drawLine(Offset(l.left, y), Offset(size.width - l.right, y), grid);
        if (k == 0) continue;
        _layoutText('${k * 4}', axisStyle).paint(canvas, Offset(0, y - 6));
        if (showCumulative) {
          _layoutText('${k * 25}', axisStyle)
              .paint(canvas, Offset(size.width - l.right + 4, y - 6));
        }
      }
      final step = math.max(1, (data.length / 4).ceil());
      for (var i = 0; i < data.length; i += step) {
        final tp = _layoutText(data[i].label.substring(3), axisStyle.copyWith(fontSize: 9));
        tp.paint(canvas, Offset(l.centerX(i) - tp.width / 2, size.height - 13));
      }
    }

    // Barras
    final barW = math.min(l.group * 0.32, 12.0);
    final realPaint = Paint()..color = AppColors.barReal;
    final planPaint = Paint()..color = AppColors.barPlan;
    final base = l.yBar(0);
    for (var i = 0; i < data.length; i++) {
      final cx = l.centerX(i);
      canvas.drawRect(Rect.fromLTRB(cx - barW - 1, l.yBar(data[i].real), cx - 1, base), realPaint);
      canvas.drawRect(Rect.fromLTRB(cx + 1, l.yBar(data[i].plan), cx + barW + 1, base), planPaint);
    }

    // Curva acumulada
    if (showCumulative && data.length > 1) {
      final pts = [
        for (var i = 0; i < data.length; i++) Offset(l.centerX(i), l.yCum(data[i].cumulative)),
      ];
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        final a = pts[i - 1], b = pts[i];
        final mx = (a.dx + b.dx) / 2;
        path.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = AppColors.cumulative,
      );
    }

    // Selección + tooltip
    final s = selected;
    if (s != null && s >= 0 && s < data.length) {
      final cx = l.centerX(s);
      drawDashedPath(
        canvas,
        Path()
          ..moveTo(cx, l.top)
          ..lineTo(cx, base),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = AppColors.marker,
      );
      final p = data[s];
      final lines = [
        p.label,
        'Real ${fmt(p.real)} · Prev. ${fmt(p.plan)}',
        if (showCumulative) 'Acum. ${fmt(p.cumulative, 2)}%',
      ];
      final tp = _layoutText(
        lines.join('\n'),
        const TextStyle(fontSize: 11, color: Colors.white, height: 1.4),
      );
      final w = tp.width + 16, h = tp.height + 12;
      final x = (cx - w / 2).clamp(l.left, math.max(l.left, size.width - l.right - w)).toDouble();
      final box = RRect.fromRectAndRadius(Rect.fromLTWH(x, l.top - 4, w, h), const Radius.circular(8));
      canvas.drawRRect(box, Paint()..color = AppColors.navy);
      tp.paint(canvas, Offset(x + 8, l.top + 2));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key, this.showCumulative = true, this.cumulativeLabel = 'Acumulado'});
  final bool showCumulative;
  final String cumulativeLabel;

  @override
  Widget build(BuildContext context) {
    Widget item(Widget swatch, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            swatch,
            const SizedBox(width: 5),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.body)),
          ],
        );
    Widget box(Color c) => Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
        );
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        item(box(AppColors.barReal), 'Real'),
        item(box(AppColors.barPlan), 'Previsto'),
        if (showCumulative)
          item(Container(width: 12, height: 3, color: AppColors.cumulative), cumulativeLabel),
      ],
    );
  }
}
