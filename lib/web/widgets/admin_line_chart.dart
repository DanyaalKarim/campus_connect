import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';

/// One series in an [AdminLineChart]. Values must be supplied in the same
/// order as the chart's x-axis labels — they always come from Firestore data.
class AdminLineSeries {
  final String name;
  final Color color;
  final List<double> values;

  const AdminLineSeries({
    required this.name,
    required this.color,
    required this.values,
  });
}

/// Dependency-free smooth line chart with grid lines, labelled axes, legend
/// and a hover tooltip. All values are provided by the caller; nothing is
/// generated or sampled.
class AdminLineChart extends StatefulWidget {
  final List<String> labels;
  final List<AdminLineSeries> series;
  final double height;
  final String unit;

  const AdminLineChart({
    super.key,
    required this.labels,
    required this.series,
    this.height = 230,
    this.unit = '',
  });

  @override
  State<AdminLineChart> createState() => _AdminLineChartState();
}

class _AdminLineChartState extends State<AdminLineChart> {
  int? _hoverIndex;

  static const double _left = 34;
  static const double _right = 14;
  static const double _top = 12;
  static const double _bottom = 30;

  @override
  Widget build(BuildContext context) {
    final labels = widget.labels;
    final series = widget.series;
    final hasData = labels.isNotEmpty &&
        series.isNotEmpty &&
        series.any((s) => s.values.any((v) => v > 0));

    if (!hasData) {
      return SizedBox(
        height: widget.height,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: AdminColors.lightGrey,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.show_chart,
                    size: 24, color: AdminColors.textMuted),
              ),
              const SizedBox(height: 12),
              const Text(
                'No data for this period yet',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AdminColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final maxValue = series
        .expand((s) => s.values)
        .fold<double>(0, (max, value) => math.max(max, value));
    final niceMax = _niceCeiling(maxValue);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final plotWidth = math.max(width - _left - _right, 1.0);
        final step = labels.length > 1 ? plotWidth / (labels.length - 1) : 0.0;

        final hoverX = _hoverIndex == null
            ? null
            : _left + (_hoverIndex! * step);
        final maxTooltipLeft = math.max(0.0, width - 144.0);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MouseRegion(
              onHover: (event) {
                final localX = event.localPosition.dx;
                if (localX < _left || step <= 0) {
                  if (_hoverIndex != null) setState(() => _hoverIndex = null);
                  return;
                }
                final rawIndex = ((localX - _left) / step).round();
                final index = rawIndex < 0
                    ? 0
                    : (rawIndex >= labels.length ? labels.length - 1 : rawIndex);
                if (index != _hoverIndex) setState(() => _hoverIndex = index);
              },
              onExit: (_) {
                if (_hoverIndex != null) setState(() => _hoverIndex = null);
              },
              child: SizedBox(
                width: double.infinity,
                height: widget.height,
                child: Stack(
                  children: [
                    CustomPaint(
                      size: Size(width, widget.height),
                      painter: _LineChartPainter(
                        labels: labels,
                        series: series,
                        maxValue: niceMax,
                        hoverIndex: _hoverIndex,
                        left: _left,
                        right: _right,
                        top: _top,
                        bottom: _bottom,
                      ),
                    ),
                    if (_hoverIndex != null && hoverX != null)
                      Positioned(
                        left: (hoverX - 72).clamp(0.0, maxTooltipLeft),
                        top: 0,
                        child: _Tooltip(
                          label: labels[_hoverIndex!],
                          series: series,
                          index: _hoverIndex!,
                          unit: widget.unit,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                for (final s in series)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: s.color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        s.name,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AdminColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// Rounds an axis maximum up to a readable value (5, 10, 20, 50 ...).
  static double _niceCeiling(double value) {
    if (value <= 5) return 5;
    final magnitude = math.pow(10, (math.log(value) / math.ln10).floor()).toDouble();
    final normalized = value / magnitude;
    final nice = normalized <= 1
        ? 1.0
        : normalized <= 2
            ? 2.0
            : normalized <= 5
                ? 5.0
                : 10.0;
    return nice * magnitude;
  }
}

class _Tooltip extends StatelessWidget {
  final String label;
  final List<AdminLineSeries> series;
  final int index;
  final String unit;

  const _Tooltip({
    required this.label,
    required this.series,
    required this.index,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: 144,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AdminColors.navy,
          borderRadius: BorderRadius.circular(10),
          boxShadow: AdminShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFFB9C6E4),
              ),
            ),
            const SizedBox(height: 5),
            for (final s in series)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: s.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        s.name,
                        style: const TextStyle(
                            fontSize: 10, color: Colors.white70),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${s.values[index].round()}$unit',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<String> labels;
  final List<AdminLineSeries> series;
  final double maxValue;
  final int? hoverIndex;
  final double left;
  final double right;
  final double top;
  final double bottom;

  const _LineChartPainter({
    required this.labels,
    required this.series,
    required this.maxValue,
    required this.hoverIndex,
    required this.left,
    required this.right,
    required this.top,
    required this.bottom,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final plotWidth = size.width - left - right;
    final plotHeight = size.height - top - bottom;
    if (plotWidth <= 0 || plotHeight <= 0) return;

    final bottomY = top + plotHeight;
    final step = labels.length > 1 ? plotWidth / (labels.length - 1) : 0.0;
    double yFor(double value) =>
        bottomY - (value / maxValue).clamp(0.0, 1.0).toDouble() * plotHeight;

    // Horizontal grid lines and y-axis labels.
    for (var i = 0; i <= 4; i++) {
      final y = top + (plotHeight / 4) * i;
      canvas.drawLine(
        Offset(left, y),
        Offset(left + plotWidth, y),
        Paint()..color = AdminColors.lightGrey,
      );
      final labelValue = (maxValue * (1 - i / 4)).round();
      _drawText(
        canvas,
        '$labelValue',
        Offset(left - 8, y),
        TextAlign.right,
      );
    }

    // X-axis labels.
    for (var i = 0; i < labels.length; i++) {
      final x = left + i * step;
      _drawText(
        canvas,
        labels[i],
        Offset(x, bottomY + 9),
        TextAlign.center,
      );
    }

    // Hover guide.
    if (hoverIndex != null) {
      final x = left + hoverIndex! * step;
      canvas.drawLine(
        Offset(x, top),
        Offset(x, bottomY),
        Paint()
          ..color = AdminColors.blue.withValues(alpha: 0.35)
          ..strokeWidth = 1,
      );
    }

    for (final s in series) {
      if (s.values.isEmpty) continue;
      final points = <Offset>[
        for (var i = 0; i < s.values.length; i++)
          Offset(left + i * step, yFor(s.values[i])),
      ];

      // Soft area fill under the curve.
      if (points.length > 1) {
        final fillPath = _smoothPath(points)
          ..lineTo(points.last.dx, bottomY)
          ..lineTo(points.first.dx, bottomY)
          ..close();
        canvas.drawPath(
          fillPath,
          Paint()..color = s.color.withValues(alpha: 0.10),
        );
      }

      // Smooth curve.
      canvas.drawPath(
        _smoothPath(points),
        Paint()
          ..color = s.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

      // Data points.
      for (var i = 0; i < points.length; i++) {
        final isHovered = hoverIndex == i;
        canvas.drawCircle(
          points[i],
          isHovered ? 5.5 : 3.5,
          Paint()..color = s.color,
        );
        canvas.drawCircle(
          points[i],
          isHovered ? 2.5 : 1.5,
          Paint()..color = AdminColors.surface,
        );
      }
    }
  }

  Path _smoothPath(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = i > 0 ? points[i - 1] : points[i];
      final p1 = points[i];
      final p2 = points[i + 1];
      final p3 = i + 2 < points.length ? points[i + 2] : p2;
      final c1 = Offset(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
      );
      final c2 = Offset(
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
      );
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset anchor,
    TextAlign align,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 10,
          color: AdminColors.textMuted,
        ),
      ),
      textAlign: align,
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = switch (align) {
      TextAlign.right => anchor.dx - painter.width,
      TextAlign.center => anchor.dx - painter.width / 2,
      _ => anchor.dx,
    };
    painter.paint(canvas, Offset(dx, anchor.dy - painter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    if (oldDelegate.hoverIndex != hoverIndex ||
        oldDelegate.maxValue != maxValue ||
        oldDelegate.labels.length != labels.length ||
        oldDelegate.series.length != series.length) {
      return true;
    }
    for (var i = 0; i < series.length; i++) {
      final oldValues = oldDelegate.series[i].values;
      final newValues = series[i].values;
      if (oldValues.length != newValues.length) return true;
      for (var j = 0; j < newValues.length; j++) {
        if (oldValues[j] != newValues[j]) return true;
      }
    }
    return false;
  }
}
