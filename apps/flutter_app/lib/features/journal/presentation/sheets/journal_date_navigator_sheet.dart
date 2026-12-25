import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../app/widgets/paper_card.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../../core/time/logical_date.dart';
import '../../../atlas/application/atlas_providers.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../application/journal_providers.dart';
import '../../domain/journal_date_formatter.dart';
import '../../domain/journal_mention_parser.dart';

/// Warm-paper birth-to-future Date Navigator modal sheet with quick jumps,
/// interactive month grid showing journal/log density dots, Life Chapters, and
/// recent written pages.
class JournalDateNavigatorSheet extends ConsumerStatefulWidget {
  const JournalDateNavigatorSheet({
    super.key,
    required this.initialDate,
  });

  final LogicalDate initialDate;

  static Future<LogicalDate?> show(
    BuildContext context, {
    required LogicalDate initialDate,
  }) {
    return showModalBottomSheet<LogicalDate>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => JournalDateNavigatorSheet(
        initialDate: initialDate,
      ),
    );
  }

  @override
  ConsumerState<JournalDateNavigatorSheet> createState() =>
      _JournalDateNavigatorSheetState();
}

class _JournalDateNavigatorSheetState
    extends ConsumerState<JournalDateNavigatorSheet> {
  late int _displayYear;
  late int _displayMonth;

  @override
  void initState() {
    super.initState();
    _displayYear = widget.initialDate.year;
    _displayMonth = widget.initialDate.month;
  }

  void _shiftMonths(int delta) {
    final shifted = LogicalDate(_displayYear, _displayMonth, 1).addMonths(delta);
    setState(() {
      _displayYear = shifted.year;
      _displayMonth = shifted.month;
    });
  }

  Future<void> _pickAnyDate(LogicalDate today) async {
    final pickedIso = await pickAtlasLogicalDate(
      context,
      initialIsoDate: widget.initialDate.toIsoString(),
      today: today,
    );
    if (pickedIso == null || !mounted) {
      return;
    }
    final parsed = LogicalDate.tryParse(pickedIso);
    if (parsed != null) {
      Navigator.of(context).pop(parsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final today = LogicalDate.today(
      rolloverHour: ref.watch(dayRolloverHourProvider),
      clock: ref.watch(atlasClockProvider),
    );
    final birthDateRaw = ref.watch(profileBirthdateProvider);
    final birthDate =
        birthDateRaw == null ? null : LogicalDate.tryParse(birthDateRaw);
    final eras = ref.watch(atlasErasStreamProvider).value ?? const <AtlasEra>[];
    final recentDays =
        (ref.watch(recentJournalDaysStreamProvider).value ?? const <JournalDay>[])
            .take(5)
            .toList(growable: false);
    final mentionCtx = ref.watch(journalMentionContextProvider);

    final ym = (year: _displayYear, month: _displayMonth);
    final journalDates =
        (ref.watch(journalMonthJournalDatesStreamProvider(ym)).value ??
                const <String>[])
            .toSet();
    final logDates =
        (ref.watch(journalMonthLogDatesStreamProvider(ym)).value ??
                const <String>[])
            .toSet();

    return FractionallySizedBox(
      heightFactor: 0.85,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.spaceLg,
          tokens.spaceMd,
          tokens.spaceLg,
          tokens.spaceLg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AtlasSheetHandle(),
            SizedBox(height: tokens.spaceLg),
            Row(
              children: [
                Expanded(
                  child: Text('Jump to Date', style: tokens.sectionTitle),
                ),
                OutlinedButton.icon(
                  onPressed: () => unawaited(_pickAnyDate(today)),
                  icon: const Icon(Icons.calendar_month_outlined, size: 16),
                  label: const Text('Pick Date'),
                ),
              ],
            ),
            SizedBox(height: tokens.spaceMd),
            Expanded(
              child: ListView(
                children: [
                  Wrap(
                    spacing: tokens.spaceSm,
                    runSpacing: tokens.spaceXs,
                    children: [
                      ActionChip(
                        label: const Text('Today'),
                        onPressed: () => Navigator.of(context).pop(today),
                      ),
                      ActionChip(
                        label: const Text('Yesterday'),
                        onPressed: () =>
                            Navigator.of(context).pop(today.addDays(-1)),
                      ),
                      ActionChip(
                        label: const Text('Tomorrow'),
                        onPressed: () =>
                            Navigator.of(context).pop(today.addDays(1)),
                      ),
                      if (birthDate != null)
                        ActionChip(
                          label: Text('Birth (${birthDate.toIsoString()})'),
                          onPressed: () => Navigator.of(context).pop(birthDate),
                        ),
                      ActionChip(
                        label: const Text('1y Ago'),
                        onPressed: () =>
                            Navigator.of(context).pop(today.addYears(-1)),
                      ),
                    ],
                  ),
                  SizedBox(height: tokens.spaceLg),
                  _buildCalendarCard(
                    tokens: tokens,
                    today: today,
                    journalDates: journalDates,
                    logDates: logDates,
                  ),
                  if (eras.isNotEmpty) ...[
                    SizedBox(height: tokens.spaceLg),
                    Text('Life Chapters', style: tokens.label),
                    SizedBox(height: tokens.spaceSm),
                    Wrap(
                      spacing: tokens.spaceSm,
                      runSpacing: tokens.spaceXs,
                      children: [
                        for (final era in eras)
                          ActionChip(
                            label: Text('${era.title} (${era.startDate.substring(0, 4)})'),
                            onPressed: () {
                              final parsed = LogicalDate.tryParse(era.startDate);
                              if (parsed != null) {
                                Navigator.of(context).pop(parsed);
                              }
                            },
                          ),
                      ],
                    ),
                  ],
                  if (recentDays.isNotEmpty) ...[
                    SizedBox(height: tokens.spaceLg),
                    Text('Recent Journal Pages', style: tokens.label),
                    SizedBox(height: tokens.spaceSm),
                    for (var i = 0; i < recentDays.length; i++) ...[
                      PaperCard(
                        subtle: true,
                        padding: EdgeInsets.all(tokens.spaceMd),
                        onTap: () {
                          final parsed =
                              LogicalDate.tryParse(recentDays[i].logicalDate);
                          if (parsed != null) {
                            Navigator.of(context).pop(parsed);
                          }
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  recentDays[i].logicalDate,
                                  style: tokens.mono,
                                ),
                                if (recentDays[i].isPrivate) ...[
                                  SizedBox(width: tokens.spaceXs),
                                  Icon(
                                    Icons.lock_outline,
                                    size: 14,
                                    color: tokens.inkMuted,
                                  ),
                                ],
                                const Spacer(),
                                Text(
                                  '${recentDays[i].wordCount}w',
                                  style: tokens.caption,
                                ),
                              ],
                            ),
                            SizedBox(height: tokens.spaceXs),
                            Text(
                              recentDays[i].encryptedPayload != null
                                  ? 'Encrypted private entry'
                                  : JournalMentionParser.toPlainDisplayText(
                                      recentDays[i].bodyMd,
                                      goalTitlesById: mentionCtx.goalTitlesById,
                                      milestoneTitlesById:
                                          mentionCtx.milestoneTitlesById,
                                    ).replaceAll(RegExp(r'\s+'), ' ').trim(),
                              style: tokens.bodySecondary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      if (i != recentDays.length - 1)
                        SizedBox(height: tokens.spaceSm),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarCard({
    required LifeOsTokens tokens,
    required LogicalDate today,
    required Set<String> journalDates,
    required Set<String> logDates,
  }) {
    final daysInMonth = LogicalDate.daysIn(_displayYear, _displayMonth);
    final leadingEmpty = LogicalDate(_displayYear, _displayMonth, 1).weekday - 1;
    final totalCells = ((leadingEmpty + daysInMonth + 6) ~/ 7) * 7;

    return PaperCard(
      subtle: true,
      padding: EdgeInsets.all(tokens.spaceMd),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Previous year',
                visualDensity: VisualDensity.compact,
                onPressed: _displayYear > 1900 ? () => _shiftMonths(-12) : null,
                icon: Icon(Icons.keyboard_double_arrow_left,
                    color: tokens.inkSecondary),
              ),
              IconButton(
                tooltip: 'Previous month',
                visualDensity: VisualDensity.compact,
                onPressed: () => _shiftMonths(-1),
                icon: Icon(Icons.chevron_left, color: tokens.inkSecondary),
              ),
              Expanded(
                child: Text(
                  JournalDateFormatter.formatMonthYear(
                    _displayYear,
                    _displayMonth,
                  ),
                  style: tokens.cardTitle,
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                tooltip: 'Next month',
                visualDensity: VisualDensity.compact,
                onPressed: () => _shiftMonths(1),
                icon: Icon(Icons.chevron_right, color: tokens.inkSecondary),
              ),
              IconButton(
                tooltip: 'Next year',
                visualDensity: VisualDensity.compact,
                onPressed: _displayYear < 2120 ? () => _shiftMonths(12) : null,
                icon: Icon(Icons.keyboard_double_arrow_right,
                    color: tokens.inkSecondary),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceSm),
          Row(
            children: [
              for (final initial in JournalDateFormatter.weekdayInitials)
                Expanded(
                  child: Text(
                    initial,
                    textAlign: TextAlign.center,
                    style: tokens.caption,
                  ),
                ),
            ],
          ),
          SizedBox(height: tokens.spaceXs),
          for (var row = 0; row < totalCells ~/ 7; row++)
            Padding(
              padding: EdgeInsets.symmetric(vertical: tokens.spaceXs / 2),
              child: Row(
                children: [
                  for (var col = 0; col < 7; col++)
                    Expanded(
                      child: _buildDayCell(
                        tokens: tokens,
                        index: row * 7 + col,
                        leadingEmpty: leadingEmpty,
                        daysInMonth: daysInMonth,
                        today: today,
                        journalDates: journalDates,
                        logDates: logDates,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDayCell({
    required LifeOsTokens tokens,
    required int index,
    required int leadingEmpty,
    required int daysInMonth,
    required LogicalDate today,
    required Set<String> journalDates,
    required Set<String> logDates,
  }) {
    final dayNum = index - leadingEmpty + 1;
    if (dayNum < 1 || dayNum > daysInMonth) {
      return const SizedBox(height: 36);
    }
    final cellDate = LogicalDate(_displayYear, _displayMonth, dayNum);
    final iso = cellDate.toIsoString();
    final isSelected = cellDate == widget.initialDate;
    final isToday = cellDate == today;
    final hasJournal = journalDates.contains(iso);
    final hasLog = logDates.contains(iso);

    return InkWell(
      onTap: () => Navigator.of(context).pop(cellDate),
      borderRadius: BorderRadius.circular(tokens.radiusSm),
      child: Container(
        height: 36,
        decoration: BoxDecoration(
          color: isSelected ? tokens.accentSoft : null,
          borderRadius: BorderRadius.circular(tokens.radiusSm),
          border: isSelected
              ? Border.all(color: tokens.accent, width: tokens.borderWidth)
              : (isToday
                  ? Border.all(
                      color: tokens.inkSecondary,
                      width: tokens.borderWidth,
                    )
                  : null),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$dayNum',
              style: tokens.caption.copyWith(
                color: isSelected ? tokens.accent : tokens.inkPrimary,
                fontWeight: (isSelected || isToday)
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
            SizedBox(height: tokens.spaceXs / 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (hasJournal)
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: tokens.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                if (hasJournal && hasLog) SizedBox(width: tokens.spaceXs / 2),
                if (hasLog)
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: tokens.inkMuted,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
