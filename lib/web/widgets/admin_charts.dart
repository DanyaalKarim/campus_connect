import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/admin_theme.dart';

/// Dependency-free donut chart drawn with a CustomPainter.
class AdminDonutChart extends StatelessWidget {
  final List<String> labels;
  final List<int> values;
  final List<Color> colors;
  final String centerLabel;
  final String? centerValue;

  const AdminDonutChart({
    super.key,
    required this.labels,
    required this.values,
    required this.colors,
    required this.centerLabel,
    this.centerValue,
  });

  @override
  Widget build(BuildContext context) {
    final total = values.fold<int>(0, (sum, value) => sum + value);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: '$centerLabel: $total',
          child: SizedBox(
            width: 190,
            height: 190,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  painter: _DonutPainter(
                    values: values,
                    colors: colors,
                    total: total,
                  ),
                  child: const SizedBox.expand(),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      centerValue ?? total.toString(),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AdminColors.navy,
                      ),
                    ),
                    Text(
                      centerLabel,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AdminColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 14,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < labels.length; i++)
              Tooltip(
                message: '${labels[i]}: ${values[i]}',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: colors[i % colors.length],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '${labels[i]}  ${values[i]}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AdminColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<int> values;
  final List<Color> colors;
  final int total;

  const _DonutPainter({
    required this.values,
    required this.colors,
    required this.total,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.width / 2 - 12,
    );
    canvas.drawCircle(
      rect.center,
      rect.width / 2,
      Paint()
        ..color = AdminColors.lightGrey
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20,
    );

    if (total == 0) return;

    var startAngle = -math.pi / 2;
    const fullCircle = math.pi * 2;
    for (var i = 0; i < values.length; i++) {
      if (values[i] <= 0) {
        continue;
      }
      final sweep = (values[i] / total) * fullCircle;
      final gap = values[i] / total >= 0.98 ? 0.0 : 0.025;
      canvas.drawArc(
        rect,
        startAngle + gap / 2,
        sweep - gap,
        false,
        Paint()
          ..color = colors[i % colors.length]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 20
          ..strokeCap = StrokeCap.round,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    if (oldDelegate.total != total ||
        oldDelegate.values.length != values.length ||
        oldDelegate.colors.length != colors.length) {
      return true;
    }
    for (var i = 0; i < values.length; i++) {
      if (oldDelegate.values[i] != values[i] ||
          oldDelegate.colors[i] != colors[i]) {
        return true;
      }
    }
    return false;
  }
}

/// Horizontal bar chart with rounded coloured bars. Works at any width.
class AdminBarChart extends StatelessWidget {
  final Map<String, int> data;
  final Color color;
  final List<Color>? colors;
  final int maxBars;
  final String unit;

  const AdminBarChart({
    super.key,
    required this.data,
    this.color = AdminColors.blue,
    this.colors,
    this.maxBars = 8,
    this.unit = '',
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: Text(
            'No data available yet',
            style: TextStyle(fontSize: 12.5, color: AdminColors.textMuted),
          ),
        ),
      );
    }

    final entries = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final displayed = entries.take(maxBars).toList();
    final max = displayed.first.value == 0 ? 1 : displayed.first.value;
    final palette = colors ?? const <Color>[];

    return Column(
      children: [
        for (final entry in displayed) ...[
          Row(
            children: [
              SizedBox(
                width: 108,
                child: Tooltip(
                  message: entry.key,
                  child: Text(
                    entry.key,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AdminColors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 14,
                    color: AdminColors.lightGrey,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final index = displayed.indexOf(entry);
                          final barColor = palette.isEmpty
                              ? color
                              : palette[index % palette.length];
                          final barWidth =
                              constraints.maxWidth * (entry.value / max);
                          return Container(
                            width: barWidth < 2 && entry.value > 0 ? 2 : barWidth,
                            height: 14,
                            decoration: BoxDecoration(
                              color: barColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 38,
                child: Text(
                  '${entry.value}$unit',
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AdminColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}
