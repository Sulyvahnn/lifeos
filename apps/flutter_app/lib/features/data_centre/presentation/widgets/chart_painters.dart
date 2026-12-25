import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lifeos_tokens.dart';
import '../../../atlas/domain/goal_progress_engine.dart';
import '../../domain/analytics_engine.dart';

const List<String> _heatmapMonthShort = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _heatmapDayLabels = <String>['M', '', 'W', '', 'F', '', 'S'];

// -----------------------------------------------------------------------------
// Line Chart (with subtle area fill, moving average & scrub tooltip)
// -----------------------------------------------------------------------------

class MetricLineChartWidget extends StatefulWidget {
  const MetricLineChartWidget({
    super.key,
    required this.series,
    this.height = 220,
    this.showMovingAverage = true,
  });

  final TimeSeriesResult series;
  final double height;
  final bool showMovingAverage;

  @override
  State<MetricLineChartWidget> createState() => _MetricLineChartWidgetState();
}

class _MetricLineChartWidgetState extends State<MetricLineChartWidget> {
  int? _selectedIndex;

  void _updateSelection(Offset localPos, double width) {
    final pts = widget.series.points;
    if (pts.isEmpty) return;
    const leftPad = 46.0;
    const rightPad = 14.0;
    final plotW = math.max(1.0, width - leftPad - rightPad);
    final fraction = ((localPos.dx - leftPad) / plotW).clamp(0.0, 1.0);
    final idx = pts.length == 1 ? 0 : (fraction * (pts.length - 1)).round();
    if (_selectedIndex != idx) {
      setState(() => _selectedIndex = idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final pts = widget.series.points;
    final activeIdx = (_selectedIndex != null && _selectedIndex! < pts.length)
        ? _selectedIndex!
        : null;
    final activePoint = activeIdx == null ? null : pts[activeIdx];
    final unitSuffix =
        (widget.series.unit != null && widget.series.unit!.isNotEmpty)
            ? ' ${widget.series.unit}'
            : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (activePoint != null)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.spaceSm),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spaceSm,
                vertical: tokens.spaceXs,
              ),
              decoration: BoxDecoration(
                color: tokens.surfaceSubtle,
                borderRadius: BorderRadius.circular(tokens.radiusSm),
                border: Border.all(
                  color: tokens.hairline,
                  width: tokens.borderWidth,
                ),
              ),
              child: Text(
                '${activePoint.label} · ${formatMetricNumber(activePoint.value)}$unitSuffix '
                '(${activePoint.count} ${activePoint.count == 1 ? 'entry' : 'entries'})',
                style: tokens.caption.copyWith(color: tokens.inkPrimary),
              ),
            ),
          )
        else
          Padding(
            padding: EdgeInsets.only(bottom: tokens.spaceSm),
            child: Text(
              'Tap or drag along the curve to inspect values.',
              style: tokens.caption,
            ),
          ),
        SizedBox(
          height: widget.height,
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onTapDown: (d) =>
                    _updateSelection(d.localPosition, constraints.maxWidth),
                onHorizontalDragUpdate: (d) =>
                    _updateSelection(d.localPosition, constraints.maxWidth),
                child: CustomPaint(
                  size: Size(constraints.maxWidth, widget.height),
                  painter: _MetricLineChartPainter(
                    series: widget.series,
                    tokens: tokens,
                    selectedIndex: activeIdx,
                    showMovingAverage: widget.showMovingAverage,
                  ),
                ),
              );
            },
          ),
        ),
        if (widget.showMovingAverage && pts.length >= 3) ...[
          SizedBox(height: tokens.spaceXs),
          Row(
            children: [
              _LegendSwatch(color: tokens.accent, label: widget.series.metricLabel),
              SizedBox(width: tokens.spaceMd),
              _LegendSwatch(
                color: tokens.inkMuted,
                label: '3-pt average',
                dashed: true,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _MetricLineChartPainter extends CustomPainter {
  _MetricLineChartPainter({
    required this.series,
    required this.tokens,
    required this.selectedIndex,
    required this.showMovingAverage,
  });

  final TimeSeriesResult series;
  final LifeOsTokens tokens;
  final int? selectedIndex;
  final bool showMovingAverage;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = series.points;
    if (pts.isEmpty) return;

    const leftPad = 46.0;
    const rightPad = 14.0;
    const topPad = 12.0;
    const bottomPad = 26.0;
    final plotW = math.max(1.0, size.width - leftPad - rightPad);
    final plotH = math.max(1.0, size.height - topPad - bottomPad);

    var minVal = double.infinity;
    var maxVal = double.negativeInfinity;
    for (final p in pts) {
      if (p.value < minVal) minVal = p.value;
      if (p.value > maxVal) maxVal = p.value;
    }
    if (showMovingAverage) {
      for (final ma in series.movingAverage) {
        if (ma != null) {
          if (ma < minVal) minVal = ma;
          if (ma > maxVal) maxVal = ma;
        }
      }
    }
    final range = (maxVal - minVal).abs();
    final pad = range < 1e-6 ? math.max(1.0, maxVal.abs() * 0.2) : range * 0.14;
    final yMin = math.max(0.0, minVal - pad);
    final yMax = maxVal + pad;
    final ySpan = math.max(1e-6, yMax - yMin);

    double xFor(int index) =>
        pts.length == 1 ? leftPad + plotW / 2 : leftPad + (index / (pts.length - 1)) * plotW;
    double yFor(double val) =>
        topPad + (1.0 - ((val - yMin) / ySpan).clamp(0.0, 1.0)) * plotH;

    // Gridlines + Y-axis labels.
    final gridPaint = Paint()
      ..color = tokens.hairline
      ..strokeWidth = tokens.borderWidth;
    for (var i = 0; i <= 3; i++) {
      final frac = i / 3.0;
      final val = yMin + frac * ySpan;
      final y = yFor(val);
      canvas.drawLine(Offset(leftPad, y), Offset(leftPad + plotW, y), gridPaint);
      _drawText(
        canvas,
        formatMetricNumber(val),
        Offset(0, y - 7),
        tokens.caption.copyWith(color: tokens.inkMuted),
        maxWidth: leftPad - 6,
        align: TextAlign.right,
      );
    }

    // Area fill.
    final linePath = Path();
    final areaPath = Path();
    for (var i = 0; i < pts.length; i++) {
      final x = xFor(i);
      final y = yFor(pts[i].value);
      if (i == 0) {
        linePath.moveTo(x, y);
        areaPath.moveTo(x, topPad + plotH);
        areaPath.lineTo(x, y);
      } else {
        linePath.lineTo(x, y);
        areaPath.lineTo(x, y);
      }
    }
    areaPath.lineTo(xFor(pts.length - 1), topPad + plotH);
    areaPath.close();

    final areaPaint = Paint()
      ..color = tokens.accentSoft.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;
    canvas.drawPath(areaPath, areaPaint);

    // Optional dashed 3-point moving average.
    if (showMovingAverage && pts.length >= 3) {
      final maPaint = Paint()
        ..color = tokens.inkMuted
        ..strokeWidth = 1.4
        ..style = PaintingStyle.stroke;
      for (var i = 1; i < pts.length; i++) {
        final prev = series.movingAverage[i - 1];
        final curr = series.movingAverage[i];
        if (prev != null && curr != null) {
          _drawDashedLine(
            canvas,
            Offset(xFor(i - 1), yFor(prev)),
            Offset(xFor(i), yFor(curr)),
            maPaint,
            dash: 4,
            gap: 4,
          );
        }
      }
    }

    // Primary curve.
    final linePaint = Paint()
      ..color = tokens.accent
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(linePath, linePaint);

    // Selected guide line + markers.
    if (selectedIndex != null) {
      final sx = xFor(selectedIndex!);
      final guidePaint = Paint()
        ..color = tokens.accent.withValues(alpha: 0.45)
        ..strokeWidth = 1.0;
      canvas.drawLine(Offset(sx, topPad), Offset(sx, topPad + plotH), guidePaint);
    }

    final dotPaint = Paint()..color = tokens.accent;
    final haloPaint = Paint()..color = tokens.surface;
    final drawAllDots = pts.length <= 24;
    for (var i = 0; i < pts.length; i++) {
      final isSelected = i == selectedIndex;
      if (!drawAllDots && !isSelected) continue;
      final center = Offset(xFor(i), yFor(pts[i].value));
      canvas.drawCircle(center, isSelected ? 6.0 : 3.5, haloPaint);
      canvas.drawCircle(center, isSelected ? 4.2 : 2.5, dotPaint);
    }

    // X-axis tick labels with collision skipping.
    final maxTicks = math.max(2, (plotW / 64).floor());
    final step = math.max(1, (pts.length / maxTicks).ceil());
    for (var i = 0; i < pts.length; i += step) {
      final x = xFor(i);
      _drawText(
        canvas,
        pts[i].label,
        Offset((x - 28).clamp(leftPad - 12, size.width - 56), topPad + plotH + 6),
        tokens.caption.copyWith(color: tokens.inkMuted),
        maxWidth: 56,
        align: TextAlign.center,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MetricLineChartPainter oldDelegate) {
    return oldDelegate.series != series ||
        oldDelegate.tokens != tokens ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.showMovingAverage != showMovingAverage;
  }
}

// -----------------------------------------------------------------------------
// Bar Chart (time-series or category breakdown)
// -----------------------------------------------------------------------------

@immutable
class BarDatum {
  const BarDatum({
    required this.label,
    required this.value,
    required this.count,
  });

  final String label;
  final double value;
  final int count;
}

class MetricBarChartWidget extends StatefulWidget {
  const MetricBarChartWidget({
    super.key,
    required this.bars,
    this.unit,
    this.height = 220,
  });

  final List<BarDatum> bars;
  final String? unit;
  final double height;

  @override
  State<MetricBarChartWidget> createState() => _MetricBarChartWidgetState();
}

class _MetricBarChartWidgetState extends State<MetricBarChartWidget> {
  int? _selectedIndex;

  void _selectAt(Offset localPos, double width) {
    if (widget.bars.isEmpty) return;
    const leftPad = 46.0;
    const rightPad = 12.0;
    final plotW = math.max(1.0, width - leftPad - rightPad);
    final rel = ((localPos.dx - leftPad) / plotW).clamp(0.0, 0.9999);
    final idx = (rel * widget.bars.length).floor();
    if (_selectedIndex != idx) {
      setState(() => _selectedIndex = idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bars = widget.bars;
    final activeIdx = (_selectedIndex != null && _selectedIndex! < bars.length)
        ? _selectedIndex!
        : null;
    final active = activeIdx == null ? null : bars[activeIdx];
    final unitSuffix =
        (widget.unit != null && widget.unit!.isNotEmpty) ? ' ${widget.unit}' : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: tokens.spaceSm),
          child: active != null
              ? Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens.spaceSm,
                    vertical: tokens.spaceXs,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.surfaceSubtle,
                    borderRadius: BorderRadius.circular(tokens.radiusSm),
                    border: Border.all(
                      color: tokens.hairline,
                      width: tokens.borderWidth,
                    ),
                  ),
                  child: Text(
                    '${active.label} · ${formatMetricNumber(active.value)}$unitSuffix '
                    '(${active.count} ${active.count == 1 ? 'entry' : 'entries'})',
                    style: tokens.caption.copyWith(color: tokens.inkPrimary),
                  ),
                )
              : Text(
                  'Tap any bar to inspect details.',
                  style: tokens.caption,
                ),
        ),
        SizedBox(
          height: widget.height,
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onTapDown: (d) =>
                    _selectAt(d.localPosition, constraints.maxWidth),
                child: CustomPaint(
                  size: Size(constraints.maxWidth, widget.height),
                  painter: _MetricBarChartPainter(
                    bars: bars,
                    tokens: tokens,
                    selectedIndex: activeIdx,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MetricBarChartPainter extends CustomPainter {
  _MetricBarChartPainter({
    required this.bars,
    required this.tokens,
    required this.selectedIndex,
  });

  final List<BarDatum> bars;
  final LifeOsTokens tokens;
  final int? selectedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;
    const leftPad = 46.0;
    const rightPad = 12.0;
    const topPad = 12.0;
    const bottomPad = 28.0;
    final plotW = math.max(1.0, size.width - leftPad - rightPad);
    final plotH = math.max(1.0, size.height - topPad - bottomPad);

    var maxVal = 0.0;
    for (final b in bars) {
      if (b.value > maxVal) maxVal = b.value;
    }
    final yMax = maxVal <= 0 ? 1.0 : maxVal * 1.15;

    final gridPaint = Paint()
      ..color = tokens.hairline
      ..strokeWidth = tokens.borderWidth;
    for (var i = 0; i <= 3; i++) {
      final val = (i / 3.0) * yMax;
      final y = topPad + (1.0 - (i / 3.0)) * plotH;
      canvas.drawLine(Offset(leftPad, y), Offset(leftPad + plotW, y), gridPaint);
      _drawText(
        canvas,
        formatMetricNumber(val),
        Offset(0, y - 7),
        tokens.caption.copyWith(color: tokens.inkMuted),
        maxWidth: leftPad - 6,
        align: TextAlign.right,
      );
    }

    final slotW = plotW / bars.length;
    final barW = (slotW * 0.64).clamp(4.0, 42.0);
    final labelStep = math.max(1, (bars.length / math.max(2, (plotW / 58).floor())).ceil());

    final fillSelected = Paint()..color = tokens.accent;
    final fillNormal = Paint()..color = tokens.accent.withValues(alpha: 0.72);
    final fillDim = Paint()..color = tokens.accentSoft;
    final strokePaint = Paint()
      ..color = tokens.accent.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = tokens.borderWidth;

    for (var i = 0; i < bars.length; i++) {
      final bar = bars[i];
      final barH = (bar.value.clamp(0.0, yMax) / yMax) * plotH;
      final left = leftPad + i * slotW + (slotW - barW) / 2;
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, topPad + plotH - barH, barW, barH),
        topLeft: Radius.circular(tokens.radiusSm / 2),
        topRight: Radius.circular(tokens.radiusSm / 2),
      );
      final isSelected = i == selectedIndex;
      if (selectedIndex == null) {
        canvas.drawRRect(rect, fillNormal);
      } else if (isSelected) {
        canvas.drawRRect(rect, fillSelected);
      } else {
        canvas.drawRRect(rect, fillDim);
        canvas.drawRRect(rect, strokePaint);
      }

      if (i % labelStep == 0 || isSelected) {
        final label = bar.label.length > 10
            ? '${bar.label.substring(0, 9)}…'
            : bar.label;
        _drawText(
          canvas,
          label,
          Offset(
            (left + barW / 2 - 28).clamp(leftPad - 8, size.width - 56),
            topPad + plotH + 6,
          ),
          tokens.caption.copyWith(
            color: isSelected ? tokens.inkPrimary : tokens.inkMuted,
          ),
          maxWidth: 56,
          align: TextAlign.center,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MetricBarChartPainter oldDelegate) {
    return oldDelegate.bars != bars ||
        oldDelegate.tokens != tokens ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}

// -----------------------------------------------------------------------------
// Calendar Heatmap (Monday-aligned weeks × 7 weekday rows)
// -----------------------------------------------------------------------------

class CalendarHeatmapWidget extends StatefulWidget {
  const CalendarHeatmapWidget({
    super.key,
    required this.grid,
    this.onOpenJournalDate,
  });

  final HeatmapGridData grid;
  final ValueChanged<String>? onOpenJournalDate;

  @override
  State<CalendarHeatmapWidget> createState() => _CalendarHeatmapWidgetState();
}

class _CalendarHeatmapWidgetState extends State<CalendarHeatmapWidget> {
  String? _selectedIso;

  HeatmapCell? get _selectedCell {
    final iso = _selectedIso;
    if (iso == null) return null;
    for (final c in widget.grid.cells) {
      if (c.isoDate == iso) return c;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final grid = widget.grid;
    const cellSize = 18.0;
    const gap = 3.0;
    const leftAxisW = 20.0;
    const topAxisH = 20.0;
    final gridW = leftAxisW + grid.weekCount * (cellSize + gap) + 4;
    const gridH = topAxisH + 7 * (cellSize + gap) + 4;
    final unitSuffix =
        (grid.unit != null && grid.unit!.isNotEmpty) ? ' ${grid.unit}' : '';
    final selected = _selectedCell;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          reverse: true,
          child: GestureDetector(
            onTapDown: (details) {
              final x = details.localPosition.dx - leftAxisW;
              final y = details.localPosition.dy - topAxisH;
              if (x < 0 || y < 0) return;
              final col = (x / (cellSize + gap)).floor();
              final row = (y / (cellSize + gap)).floor();
              if (col < 0 || col >= grid.weekCount || row < 0 || row >= 7) {
                return;
              }
              final idx = col * 7 + row;
              if (idx < grid.cells.length) {
                setState(() => _selectedIso = grid.cells[idx].isoDate);
              }
            },
            child: CustomPaint(
              size: Size(gridW, gridH),
              painter: _CalendarHeatmapPainter(
                grid: grid,
                tokens: tokens,
                selectedIso: _selectedIso,
                cellSize: cellSize,
                gap: gap,
                leftAxisW: leftAxisW,
                topAxisH: topAxisH,
              ),
            ),
          ),
        ),
        SizedBox(height: tokens.spaceSm),
        Row(
          children: [
            Text('Less', style: tokens.caption),
            SizedBox(width: tokens.spaceXs),
            for (var level = 0; level <= 4; level++) ...[
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _heatmapColor(level, tokens),
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(
                    color: tokens.hairline,
                    width: tokens.borderWidth * 0.6,
                  ),
                ),
              ),
              SizedBox(width: tokens.spaceXs / 2),
            ],
            SizedBox(width: tokens.spaceXs / 2),
            Text('More', style: tokens.caption),
            const Spacer(),
            Text(
              '${grid.totalActiveDays} active ${grid.totalActiveDays == 1 ? 'day' : 'days'}',
              style: tokens.caption,
            ),
          ],
        ),
        if (selected != null) ...[
          SizedBox(height: tokens.spaceSm),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spaceSm,
              vertical: tokens.spaceXs,
            ),
            decoration: BoxDecoration(
              color: tokens.surfaceSubtle,
              borderRadius: BorderRadius.circular(tokens.radiusSm),
              border: Border.all(
                color: tokens.hairline,
                width: tokens.borderWidth,
              ),
            ),
            child: Wrap(
              spacing: tokens.spaceSm,
              runSpacing: tokens.spaceXs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(selected.isoDate, style: tokens.mono),
                Text(
                  selected.value == null
                      ? 'No entry'
                      : '${formatMetricNumber(selected.value!)}$unitSuffix '
                          '(${selected.count})',
                  style: tokens.caption.copyWith(color: tokens.inkPrimary),
                ),
                if (widget.onOpenJournalDate != null)
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
                    ),
                    onPressed: () => widget.onOpenJournalDate!(selected.isoDate),
                    child: const Text('Open in Journal'),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CalendarHeatmapPainter extends CustomPainter {
  _CalendarHeatmapPainter({
    required this.grid,
    required this.tokens,
    required this.selectedIso,
    required this.cellSize,
    required this.gap,
    required this.leftAxisW,
    required this.topAxisH,
  });

  final HeatmapGridData grid;
  final LifeOsTokens tokens;
  final String? selectedIso;
  final double cellSize;
  final double gap;
  final double leftAxisW;
  final double topAxisH;

  @override
  void paint(Canvas canvas, Size size) {
    for (var r = 0; r < 7; r++) {
      final label = _heatmapDayLabels[r];
      if (label.isNotEmpty) {
        _drawText(
          canvas,
          label,
          Offset(0, topAxisH + r * (cellSize + gap) + 2),
          tokens.caption.copyWith(color: tokens.inkMuted),
          maxWidth: leftAxisW - 2,
        );
      }
    }

    int? lastMonth;
    final borderPaint = Paint()
      ..color = tokens.hairline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    final selectedBorderPaint = Paint()
      ..color = tokens.inkPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    for (var col = 0; col < grid.weekCount; col++) {
      final topCell = grid.cells[col * 7];
      if (lastMonth != topCell.date.month) {
        lastMonth = topCell.date.month;
        _drawText(
          canvas,
          _heatmapMonthShort[topCell.date.month - 1],
          Offset(leftAxisW + col * (cellSize + gap), 2),
          tokens.caption.copyWith(color: tokens.inkMuted),
          maxWidth: 36,
        );
      }

      for (var row = 0; row < 7; row++) {
        final cell = grid.cells[col * 7 + row];
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            leftAxisW + col * (cellSize + gap),
            topAxisH + row * (cellSize + gap),
            cellSize,
            cellSize,
          ),
          const Radius.circular(3),
        );
        final fill = Paint()..color = _heatmapColor(cell.intensityLevel, tokens);
        canvas.drawRRect(rect, fill);
        canvas.drawRRect(
          rect,
          cell.isoDate == selectedIso ? selectedBorderPaint : borderPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CalendarHeatmapPainter oldDelegate) {
    return oldDelegate.grid != grid ||
        oldDelegate.tokens != tokens ||
        oldDelegate.selectedIso != selectedIso;
  }
}

Color _heatmapColor(int level, LifeOsTokens tokens) {
  return switch (level) {
    1 => tokens.accentSoft,
    2 => Color.lerp(tokens.accentSoft, tokens.accent, 0.35)!,
    3 => Color.lerp(tokens.accentSoft, tokens.accent, 0.68)!,
    4 => tokens.accent,
    _ => tokens.surfaceSubtle,
  };
}

// -----------------------------------------------------------------------------
// Dual-Series Overlay Chart
// -----------------------------------------------------------------------------

class DualSeriesOverlayChartWidget extends StatefulWidget {
  const DualSeriesOverlayChartWidget({
    super.key,
    required this.correlation,
    this.height = 190,
  });

  final CorrelationResult correlation;
  final double height;

  @override
  State<DualSeriesOverlayChartWidget> createState() =>
      _DualSeriesOverlayChartWidgetState();
}

class _DualSeriesOverlayChartWidgetState
    extends State<DualSeriesOverlayChartWidget> {
  String? _selectedDate;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final corr = widget.correlation;
    final primaryMap = {
      for (final p in corr.primarySeries.points) p.startIso: p.value,
    };
    final secondaryMap = {
      for (final p in corr.secondarySeries.points) p.startIso: p.value,
    };
    final dateUnion = <String>{...primaryMap.keys, ...secondaryMap.keys}.toList()
      ..sort();
    final activeDate = (_selectedDate != null && dateUnion.contains(_selectedDate))
        ? _selectedDate
        : null;
    final unitA = (corr.primaryUnit != null && corr.primaryUnit!.isNotEmpty)
        ? ' ${corr.primaryUnit}'
        : '';
    final unitB = (corr.secondaryUnit != null && corr.secondaryUnit!.isNotEmpty)
        ? ' ${corr.secondaryUnit}'
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (activeDate != null)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.spaceSm),
            child: Text(
              '$activeDate · '
              'A: ${primaryMap[activeDate] == null ? '—' : '${formatMetricNumber(primaryMap[activeDate]!)}$unitA'} · '
              'B: ${secondaryMap[activeDate] == null ? '—' : '${formatMetricNumber(secondaryMap[activeDate]!)}$unitB'}',
              style: tokens.caption.copyWith(color: tokens.inkPrimary),
            ),
          ),
        SizedBox(
          height: widget.height,
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onTapDown: (d) {
                  if (dateUnion.isEmpty) return;
                  const pad = 16.0;
                  final plotW = math.max(1.0, constraints.maxWidth - pad * 2);
                  final frac = ((d.localPosition.dx - pad) / plotW).clamp(0.0, 1.0);
                  final idx = dateUnion.length == 1
                      ? 0
                      : (frac * (dateUnion.length - 1)).round();
                  setState(() => _selectedDate = dateUnion[idx]);
                },
                child: CustomPaint(
                  size: Size(constraints.maxWidth, widget.height),
                  painter: _DualSeriesOverlayPainter(
                    dates: dateUnion,
                    primaryValues: primaryMap,
                    secondaryValues: secondaryMap,
                    tokens: tokens,
                    selectedDate: activeDate,
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: tokens.spaceXs),
        Wrap(
          spacing: tokens.spaceMd,
          runSpacing: tokens.spaceXs,
          children: [
            _LegendSwatch(
              color: tokens.accent,
              label: corr.primarySeries.metricLabel,
            ),
            _LegendSwatch(
              color: tokens.inkSecondary,
              label: corr.secondarySeries.metricLabel,
              dashed: true,
            ),
          ],
        ),
      ],
    );
  }
}

class _DualSeriesOverlayPainter extends CustomPainter {
  _DualSeriesOverlayPainter({
    required this.dates,
    required this.primaryValues,
    required this.secondaryValues,
    required this.tokens,
    required this.selectedDate,
  });

  final List<String> dates;
  final Map<String, double> primaryValues;
  final Map<String, double> secondaryValues;
  final LifeOsTokens tokens;
  final String? selectedDate;

  @override
  void paint(Canvas canvas, Size size) {
    if (dates.isEmpty) return;
    const leftPad = 16.0;
    const rightPad = 16.0;
    const topPad = 12.0;
    const bottomPad = 24.0;
    final plotW = math.max(1.0, size.width - leftPad - rightPad);
    final plotH = math.max(1.0, size.height - topPad - bottomPad);

    final gridPaint = Paint()
      ..color = tokens.hairline
      ..strokeWidth = tokens.borderWidth;
    for (var i = 0; i <= 2; i++) {
      final y = topPad + (i / 2.0) * plotH;
      canvas.drawLine(Offset(leftPad, y), Offset(leftPad + plotW, y), gridPaint);
    }

    double xFor(int idx) => dates.length == 1
        ? leftPad + plotW / 2
        : leftPad + (idx / (dates.length - 1)) * plotW;

    void drawNormalizedSeries(
      Map<String, double> map,
      Color color, {
      required bool dashed,
    }) {
      if (map.isEmpty) return;
      var minV = double.infinity;
      var maxV = double.negativeInfinity;
      for (final v in map.values) {
        if (v < minV) minV = v;
        if (v > maxV) maxV = v;
      }
      final span = (maxV - minV).abs();
      double yFor(double v) {
        final norm = span < 1e-6 ? 0.5 : (v - minV) / span;
        return topPad + (1.0 - norm.clamp(0.0, 1.0)) * plotH;
      }

      final paint = Paint()
        ..color = color
        ..strokeWidth = dashed ? 1.8 : 2.2
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final dotPaint = Paint()..color = color;

      Offset? prev;
      for (var i = 0; i < dates.length; i++) {
        final val = map[dates[i]];
        if (val == null) continue;
        final pt = Offset(xFor(i), yFor(val));
        if (prev != null) {
          if (dashed) {
            _drawDashedLine(canvas, prev, pt, paint, dash: 5, gap: 4);
          } else {
            canvas.drawLine(prev, pt, paint);
          }
        }
        canvas.drawCircle(pt, 2.8, dotPaint);
        prev = pt;
      }
    }

    drawNormalizedSeries(secondaryValues, tokens.inkSecondary, dashed: true);
    drawNormalizedSeries(primaryValues, tokens.accent, dashed: false);

    if (selectedDate != null) {
      final idx = dates.indexOf(selectedDate!);
      if (idx >= 0) {
        final sx = xFor(idx);
        canvas.drawLine(
          Offset(sx, topPad),
          Offset(sx, topPad + plotH),
          Paint()
            ..color = tokens.inkMuted.withValues(alpha: 0.6)
            ..strokeWidth = 1.0,
        );
      }
    }

    // Start & end dates on X axis.
    _drawText(
      canvas,
      dates.first.length >= 10 ? dates.first.substring(5) : dates.first,
      Offset(leftPad, topPad + plotH + 6),
      tokens.caption.copyWith(color: tokens.inkMuted),
      maxWidth: 60,
    );
    if (dates.length > 1) {
      _drawText(
        canvas,
        dates.last.length >= 10 ? dates.last.substring(5) : dates.last,
        Offset(size.width - rightPad - 60, topPad + plotH + 6),
        tokens.caption.copyWith(color: tokens.inkMuted),
        maxWidth: 60,
        align: TextAlign.right,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DualSeriesOverlayPainter oldDelegate) {
    return oldDelegate.dates != dates ||
        oldDelegate.primaryValues != primaryValues ||
        oldDelegate.secondaryValues != secondaryValues ||
        oldDelegate.tokens != tokens ||
        oldDelegate.selectedDate != selectedDate;
  }
}

// -----------------------------------------------------------------------------
// Correlation Scatter Plot (with OLS regression line)
// -----------------------------------------------------------------------------

class CorrelationScatterWidget extends StatelessWidget {
  const CorrelationScatterWidget({
    super.key,
    required this.correlation,
    this.height = 190,
  });

  final CorrelationResult correlation;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _CorrelationScatterPainter(
          correlation: correlation,
          tokens: tokens,
        ),
      ),
    );
  }
}

class _CorrelationScatterPainter extends CustomPainter {
  _CorrelationScatterPainter({
    required this.correlation,
    required this.tokens,
  });

  final CorrelationResult correlation;
  final LifeOsTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = correlation.points;
    if (pts.isEmpty) return;

    const leftPad = 42.0;
    const rightPad = 14.0;
    const topPad = 12.0;
    const bottomPad = 24.0;
    final plotW = math.max(1.0, size.width - leftPad - rightPad);
    final plotH = math.max(1.0, size.height - topPad - bottomPad);

    var minX = double.infinity;
    var maxX = double.negativeInfinity;
    var minY = double.infinity;
    var maxY = double.negativeInfinity;
    for (final p in pts) {
      if (p.xValue < minX) minX = p.xValue;
      if (p.xValue > maxX) maxX = p.xValue;
      if (p.yValue < minY) minY = p.yValue;
      if (p.yValue > maxY) maxY = p.yValue;
    }
    final padX = (maxX - minX).abs() < 1e-6 ? 1.0 : (maxX - minX) * 0.12;
    final padY = (maxY - minY).abs() < 1e-6 ? 1.0 : (maxY - minY) * 0.12;
    final x0 = minX - padX;
    final x1 = maxX + padX;
    final y0 = minY - padY;
    final y1 = maxY + padY;

    double px(double x) => leftPad + ((x - x0) / math.max(1e-6, x1 - x0)) * plotW;
    double py(double y) =>
        topPad + (1.0 - ((y - y0) / math.max(1e-6, y1 - y0))) * plotH;

    final axisPaint = Paint()
      ..color = tokens.hairline
      ..strokeWidth = tokens.borderWidth;
    canvas.drawRect(Rect.fromLTWH(leftPad, topPad, plotW, plotH), axisPaint..style = PaintingStyle.stroke);

    // OLS trendline.
    if (correlation.slope != null && correlation.intercept != null) {
      final yStart = correlation.slope! * x0 + correlation.intercept!;
      final yEnd = correlation.slope! * x1 + correlation.intercept!;
      final start = Offset(leftPad, py(yStart).clamp(topPad, topPad + plotH));
      final end = Offset(leftPad + plotW, py(yEnd).clamp(topPad, topPad + plotH));
      _drawDashedLine(
        canvas,
        start,
        end,
        Paint()
          ..color = tokens.inkSecondary
          ..strokeWidth = 1.6,
        dash: 5,
        gap: 4,
      );
    }

    final dotPaint = Paint()..color = tokens.accent.withValues(alpha: 0.85);
    final haloPaint = Paint()..color = tokens.surface;
    for (final p in pts) {
      final center = Offset(px(p.xValue), py(p.yValue));
      canvas.drawCircle(center, 5.2, haloPaint);
      canvas.drawCircle(center, 4.0, dotPaint);
    }

    _drawText(
      canvas,
      formatMetricNumber(maxY),
      const Offset(0, topPad - 4),
      tokens.caption.copyWith(color: tokens.inkMuted),
      maxWidth: leftPad - 6,
      align: TextAlign.right,
    );
    _drawText(
      canvas,
      formatMetricNumber(minY),
      Offset(0, topPad + plotH - 12),
      tokens.caption.copyWith(color: tokens.inkMuted),
      maxWidth: leftPad - 6,
      align: TextAlign.right,
    );
    _drawText(
      canvas,
      formatMetricNumber(minX),
      Offset(leftPad, topPad + plotH + 6),
      tokens.caption.copyWith(color: tokens.inkMuted),
      maxWidth: 50,
    );
    _drawText(
      canvas,
      formatMetricNumber(maxX),
      Offset(leftPad + plotW - 50, topPad + plotH + 6),
      tokens.caption.copyWith(color: tokens.inkMuted),
      maxWidth: 50,
      align: TextAlign.right,
    );
  }

  @override
  bool shouldRepaint(covariant _CorrelationScatterPainter oldDelegate) {
    return oldDelegate.correlation != correlation ||
        oldDelegate.tokens != tokens;
  }
}

// -----------------------------------------------------------------------------
// Shared Painters & Legend Helpers
// -----------------------------------------------------------------------------

class _LegendSwatch extends StatelessWidget {
  const _LegendSwatch({
    required this.color,
    required this.label,
    this.dashed = false,
  });

  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: dashed ? 2 : 3,
          decoration: BoxDecoration(
            color: dashed ? color.withValues(alpha: 0.7) : color,
            borderRadius: BorderRadius.circular(tokens.radiusPill),
          ),
        ),
        SizedBox(width: tokens.spaceXs),
        Text(label, style: tokens.caption),
      ],
    );
  }
}

void _drawDashedLine(
  Canvas canvas,
  Offset start,
  Offset end,
  Paint paint, {
  required double dash,
  required double gap,
}) {
  final dx = end.dx - start.dx;
  final dy = end.dy - start.dy;
  final distance = math.sqrt(dx * dx + dy * dy);
  if (distance < 1e-3) return;
  final ux = dx / distance;
  final uy = dy / distance;
  var progress = 0.0;
  while (progress < distance) {
    final segEnd = math.min(distance, progress + dash);
    canvas.drawLine(
      Offset(start.dx + ux * progress, start.dy + uy * progress),
      Offset(start.dx + ux * segEnd, start.dy + uy * segEnd),
      paint,
    );
    progress += dash + gap;
  }
}

void _drawText(
  Canvas canvas,
  String text,
  Offset offset,
  TextStyle style, {
  double maxWidth = 100,
  TextAlign align = TextAlign.left,
}) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textAlign: align,
    maxLines: 1,
    ellipsis: '…',
  )..layout(minWidth: 0, maxWidth: maxWidth);
  double dx = offset.dx;
  if (align == TextAlign.right) {
    dx = offset.dx + (maxWidth - tp.width);
  } else if (align == TextAlign.center) {
    dx = offset.dx + (maxWidth - tp.width) / 2;
  }
  tp.paint(canvas, Offset(dx, offset.dy));
}
