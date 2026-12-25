import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/lifeos_tokens.dart';
import '../../../core/time/logical_date.dart';
import '../../data_centre/domain/saved_view_models.dart';
import '../domain/timeline_engine.dart';
import '../domain/timeline_models.dart';

const List<String> _axisMonthShort = <String>[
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

/// High-frequency `CustomPainter` rendering the Birth-to-Future Life Timeline.
///
/// Repaints directly from [viewportListenable] without rebuilding the Flutter
/// widget tree, and slices visible points via O(log N) binary search so panning
/// and pinch-zoom stay smooth at 120fps across 10,000+ entries.
class LifeTimelinePainter extends CustomPainter {
  LifeTimelinePainter({
    required this.dataset,
    required this.viewportListenable,
    required this.tokens,
  }) : super(repaint: viewportListenable);

  final TimelineDataset dataset;
  final ValueListenable<TimelineViewport> viewportListenable;
  final LifeOsTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final viewport = viewportListenable.value;
    final startDay = viewport.startDay;
    final endDay = viewport.endDay;
    final visibleDays = math.max(1.0, viewport.visibleDays);
    final zoomLevel = viewport.zoomLevel;

    double xForDay(double day) => ((day - startDay) / visibleDays) * size.width;

    // 1. Canvas background + subtle future-zone tint right of Today.
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = tokens.surfaceSubtle,
    );

    final todayX = xForDay(dataset.todayDay.toDouble());
    if (todayX < size.width) {
      final futureLeft = math.max(0.0, todayX);
      canvas.drawRect(
        Rect.fromLTRB(futureLeft, 0, size.width, size.height),
        Paint()..color = tokens.canvas.withValues(alpha: 0.72),
      );
    }

    // Band layout (vertical proportions scale cleanly with canvas height).
    const rulerH = 26.0;
    const eraTop = rulerH + 6;
    final visibleLaneCount = math.min(dataset.eraLaneCount, 3);
    final eraBandH = math.min(68.0, math.max(28.0, visibleLaneCount * 22.0));
    final markerTop = eraTop + eraBandH + 10;
    const markerH = 26.0;
    final densityTop = markerTop + markerH + 8;
    final densityH = math.max(24.0, size.height - densityTop - 10);

    // 2. Top axis ruler ticks (adaptive by zoom level).
    final hairlinePaint = Paint()
      ..color = tokens.hairline
      ..strokeWidth = tokens.borderWidth;
    canvas.drawLine(
      const Offset(0, rulerH),
      Offset(size.width, rulerH),
      hairlinePaint,
    );
    _paintAxisTicks(
      canvas,
      size: size,
      startDay: startDay,
      endDay: endDay,
      zoomLevel: zoomLevel,
      rulerH: rulerH,
      xForDay: xForDay,
    );

    // 3. Life Chapter / Era horizontal ribbons.
    final laneH = math.max(18.0, (eraBandH - (visibleLaneCount - 1) * 4) / visibleLaneCount);
    for (final span in dataset.eraSpans) {
      if (span.endDay < startDay || span.startDay > endDay) continue;
      final lane = span.laneIndex % visibleLaneCount;
      final left = math.max(0.0, xForDay(span.startDay.toDouble()));
      final right = math.min(size.width, xForDay(span.endDay.toDouble()));
      final width = right - left;
      if (width < 2) continue;

      final top = eraTop + lane * (laneH + 4);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, width, laneH),
        Radius.circular(tokens.radiusSm),
      );
      final isAccent = span.isOngoing || span.accentToken == 'accent';
      canvas.drawRRect(
        rect,
        Paint()..color = isAccent ? tokens.accentSoft : tokens.surface,
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = isAccent
              ? tokens.accent.withValues(alpha: 0.55)
              : tokens.hairline
          ..style = PaintingStyle.stroke
          ..strokeWidth = tokens.borderWidth,
      );

      if (width > 42) {
        _drawLabel(
          canvas,
          span.era.title,
          Offset(left + 6, top + (laneH - 13) / 2),
          tokens.caption.copyWith(
            color: isAccent ? tokens.inkPrimary : tokens.inkSecondary,
            fontWeight: isAccent ? FontWeight.w600 : FontWeight.w400,
          ),
          maxWidth: width - 12,
        );
      }
    }

    // 4. Event marker lane (Milestones & Appointments sliced by binary search).
    canvas.drawLine(
      Offset(0, markerTop + markerH / 2),
      Offset(size.width, markerTop + markerH / 2),
      hairlinePaint,
    );
    final intStart = startDay.floor() - 2;
    final intEnd = endDay.ceil() + 2;

    final msLo = lowerBoundDay(dataset.milestones, intStart, (i) => i.dayIndex);
    final msHi = upperBoundDay(dataset.milestones, intEnd, (i) => i.dayIndex);
    for (var i = msLo; i < msHi; i++) {
      final ms = dataset.milestones[i];
      final x = xForDay(ms.dayIndex.toDouble());
      final cy = markerTop + markerH / 2;
      final path = Path()
        ..moveTo(x, cy - 5.5)
        ..lineTo(x + 5.5, cy)
        ..lineTo(x, cy + 5.5)
        ..lineTo(x - 5.5, cy)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = ms.isHighlighted ? tokens.accent : tokens.inkPrimary,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = tokens.canvas
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }

    final apLo = lowerBoundDay(dataset.appointments, intStart, (i) => i.dayIndex);
    final apHi = upperBoundDay(dataset.appointments, intEnd, (i) => i.dayIndex);
    for (var i = apLo; i < apHi; i++) {
      final appt = dataset.appointments[i];
      final x = xForDay(appt.dayIndex.toDouble());
      final cy = markerTop + markerH / 2;
      canvas.drawCircle(
        Offset(x, cy),
        4.6,
        Paint()..color = tokens.canvas,
      );
      canvas.drawCircle(
        Offset(x, cy),
        3.4,
        Paint()
          ..color = appt.isFuture
              ? tokens.accent
              : tokens.inkSecondary,
      );
    }

    // 5. Density histogram (monthly for Decades/Years, daily for Months/Weeks).
    final baseLineY = densityTop + densityH;
    canvas.drawLine(
      Offset(0, baseLineY),
      Offset(size.width, baseLineY),
      hairlinePaint,
    );

    if (zoomLevel == TimelineZoomLevel.decades ||
        zoomLevel == TimelineZoomLevel.years) {
      if (dataset.maxMonthlyCount > 0) {
        final mLo = lowerBoundDay(
          dataset.monthlyDensity,
          intStart - 31,
          (m) => m.startDay,
        );
        final mHi = upperBoundDay(
          dataset.monthlyDensity,
          intEnd,
          (m) => m.startDay,
        );
        final barPaint = Paint()..color = tokens.accent.withValues(alpha: 0.65);
        for (var i = mLo; i < mHi; i++) {
          final bucket = dataset.monthlyDensity[i];
          final left = xForDay(bucket.startDay.toDouble());
          final right = xForDay((bucket.endDay + 1).toDouble());
          final w = math.max(2.0, right - left - 1.0);
          final h = math.max(
            3.0,
            (bucket.count / dataset.maxMonthlyCount) * (densityH - 4),
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(left, baseLineY - h, w, h),
              const Radius.circular(2),
            ),
            barPaint,
          );
        }
      }
    } else if (dataset.maxDailyCount > 0) {
      final dLo = lowerBoundDay(
        dataset.dailyDensity,
        intStart,
        (d) => d.dayIndex,
      );
      final dHi = upperBoundDay(
        dataset.dailyDensity,
        intEnd,
        (d) => d.dayIndex,
      );
      final dayPx = size.width / visibleDays;
      final barW = (dayPx * 0.72).clamp(2.5, 18.0);
      for (var i = dLo; i < dHi; i++) {
        final d = dataset.dailyDensity[i];
        final x = xForDay(d.dayIndex.toDouble()) - barW / 2;
        final h = math.max(
          4.0,
          (d.count / dataset.maxDailyCount) * (densityH - 4),
        );
        final color = d.hasMilestone || d.hasAppointment
            ? tokens.accent
            : (d.hasJournal
                ? tokens.inkSecondary
                : tokens.accent.withValues(alpha: 0.68));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, baseLineY - h, barW, h),
            const Radius.circular(2),
          ),
          Paint()..color = color,
        );
      }
    }

    // 6. Birth marker (when birthdate is configured and visible).
    if (dataset.birthDay != null) {
      final birthX = xForDay(dataset.birthDay!.toDouble());
      if (birthX >= -4 && birthX <= size.width + 4) {
        final birthPaint = Paint()
          ..color = tokens.inkSecondary
          ..strokeWidth = 1.4;
        canvas.drawLine(
          Offset(birthX, rulerH),
          Offset(birthX, size.height),
          birthPaint,
        );
        _drawLabel(
          canvas,
          'Birth',
          Offset(math.min(size.width - 36, math.max(2, birthX + 4)), rulerH + 2),
          tokens.caption.copyWith(color: tokens.inkSecondary),
          maxWidth: 36,
        );
      }
    }

    // 7. Today vertical line.
    if (todayX >= -2 && todayX <= size.width + 2) {
      final todayPaint = Paint()
        ..color = tokens.accent
        ..strokeWidth = 1.8;
      canvas.drawLine(
        Offset(todayX, 0),
        Offset(todayX, size.height),
        todayPaint,
      );
      canvas.drawCircle(
        Offset(todayX, rulerH),
        3.6,
        Paint()..color = tokens.accent,
      );
      _drawLabel(
        canvas,
        'Today',
        Offset(math.min(size.width - 42, math.max(4, todayX + 5)), 6),
        tokens.caption.copyWith(
          color: tokens.accent,
          fontWeight: FontWeight.w600,
        ),
        maxWidth: 42,
      );
    }

    // 8. Selected date cursor hairline.
    if (viewport.selectedDay != null) {
      final sx = xForDay(viewport.selectedDay!.toDouble());
      if (sx >= 0 && sx <= size.width) {
        canvas.drawLine(
          Offset(sx, rulerH),
          Offset(sx, size.height),
          Paint()
            ..color = tokens.inkPrimary.withValues(alpha: 0.65)
            ..strokeWidth = 1.2,
        );
      }
    }
  }

  void _paintAxisTicks(
    Canvas canvas, {
    required Size size,
    required double startDay,
    required double endDay,
    required TimelineZoomLevel zoomLevel,
    required double rulerH,
    required double Function(double day) xForDay,
  }) {
    final tickPaint = Paint()
      ..color = tokens.hairline
      ..strokeWidth = tokens.borderWidth;
    final labelStyle = tokens.caption.copyWith(color: tokens.inkMuted);

    final startDate = dayIndexToLogicalDate(startDay.floor());
    final endDate = dayIndexToLogicalDate(endDay.ceil());
    var lastLabelRight = -100.0;

    void maybeDrawTick(int dayIndex, String text) {
      final x = xForDay(dayIndex.toDouble());
      if (x < -10 || x > size.width + 10) return;
      canvas.drawLine(Offset(x, rulerH - 5), Offset(x, size.height), tickPaint);
      if (x > lastLabelRight + 8) {
        _drawLabel(canvas, text, Offset(x + 3, 6), labelStyle, maxWidth: 64);
        lastLabelRight = x + 3 + (text.length * 7.2);
      }
    }

    switch (zoomLevel) {
      case TimelineZoomLevel.decades:
        final yearStep = (endDate.year - startDate.year) > 25 ? 5 : 2;
        final firstYear = ((startDate.year / yearStep).floor()) * yearStep;
        for (var y = firstYear; y <= endDate.year + yearStep; y += yearStep) {
          if (y < 1 || y > 9999) continue;
          maybeDrawTick(logicalDateToDayIndex(LogicalDate(y, 1, 1)), '$y');
        }
      case TimelineZoomLevel.years:
        for (var y = startDate.year; y <= endDate.year; y++) {
          if (y < 1 || y > 9999) continue;
          maybeDrawTick(logicalDateToDayIndex(LogicalDate(y, 1, 1)), '$y');
          maybeDrawTick(
            logicalDateToDayIndex(LogicalDate(y, 7, 1)),
            'Jul $y',
          );
        }
      case TimelineZoomLevel.months:
        var year = startDate.year;
        var month = startDate.month;
        while (year < endDate.year || (year == endDate.year && month <= endDate.month)) {
          maybeDrawTick(
            logicalDateToDayIndex(LogicalDate(year, month, 1)),
            '${_axisMonthShort[month - 1]} ${year % 100}',
          );
          month += 1;
          if (month > 12) {
            month = 1;
            year += 1;
          }
        }
      case TimelineZoomLevel.weeks:
        final dayStep = (endDay - startDay) > 20 ? 3 : 1;
        for (var d = startDay.floor(); d <= endDay.ceil(); d += dayStep) {
          final date = dayIndexToLogicalDate(d);
          maybeDrawTick(d, '${_axisMonthShort[date.month - 1]} ${date.day}');
        }
    }
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset offset,
    TextStyle style, {
    double maxWidth = 100,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(minWidth: 0, maxWidth: maxWidth);
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant LifeTimelinePainter oldDelegate) {
    return oldDelegate.dataset != dataset ||
        oldDelegate.tokens != tokens ||
        oldDelegate.viewportListenable != viewportListenable;
  }
}
