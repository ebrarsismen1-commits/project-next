import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/format.dart';
import '../l10n/gen/app_localizations.dart';
import 'level_components.dart'
    show WeekDayValue, WeekReference, WeekReferenceKind;
import 'level_theme.dart';
import 'tokens.g.dart';

/// D-075 Pist board (S-221): a lane per person and **one** amber finish line across all lanes (the par).
/// Nobody passes it: each runner stops at the line at 100 %. In RTL the lanes run right to left, so the line
/// sits on the left (directional layout mirrors it).
class LvLaneBoard extends StatelessWidget {
  const LvLaneBoard({required this.lanes, this.finishLabel, super.key});
  final List<Widget> lanes;

  /// Small label at the top of the finish line ("PAR"), uppercased for the locale.
  final String? finishLabel;

  @override
  Widget build(BuildContext context) {
    final p = LevelPistColors.of(context);
    final side = BorderSide(color: p.laneSeparator);
    final locale = Localizations.localeOf(context);
    // Above the stack threshold the rows stack and text runs under the line, so each lane draws its own
    // finish tick at the same inset instead (still one line, broken only where text sits).
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) > LvLaneRow.stackAt;
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (finishLabel != null)
              SizedBox(
                height: 18,
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: SizedBox(
                    width: LvLaneRow.finishInset,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 4),
                      child: Text(
                        upperFor(locale, finishLabel!),
                        maxLines: 1,
                        style: pistStyle(
                          LevelTypePist.laneNumber,
                          color: p.finishLine,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            for (var i = 0; i < lanes.length; i++)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: side,
                    bottom: i == lanes.length - 1 ? side : BorderSide.none,
                  ),
                ),
                child: lanes[i],
              ),
          ],
        ),
        if (!stacked)
          PositionedDirectional(
            top: 0,
            bottom: 0,
            end: LvLaneRow.finishInset - LevelPistSize.finishLine / 2,
            width: LevelPistSize.finishLine,
            child: ExcludeSemantics(child: ColoredBox(color: p.finishLine)),
          ),
      ],
    );
  }
}

/// One lane: position · name + markers · unit line · lane track with the runner · %.
/// Above 1.35× text the row stacks (name and markers, then a full-width lane) and the position moves inline.
/// A minor's lane passes no [unitLine] (D-069: % and position only).
class LvLaneRow extends StatelessWidget {
  const LvLaneRow({
    required this.position,
    required this.name,
    required this.initials,
    required this.fraction,
    required this.pctText,
    this.me = false,
    this.sharedLabel,
    this.unitLine,
    this.chips = const [],
    this.footer = const [],
    this.onTap,
    this.onLongPress,
    super.key,
  });

  /// Distance from the row's end edge to the finish line: the % column plus a gap.
  static const finishInset = LevelPistSize.pctColumn + LevelSpace.s8;

  /// Text scale above which the row stacks (Brand AX5).
  static const stackAt = 1.35;

  final String position, name, initials, pctText;
  final double fraction;
  final bool me;

  /// "Ortak" under the position when the rank is shared.
  final String? sharedLabel;
  final String? unitLine;
  final List<Widget> chips, footer;
  final VoidCallback? onTap, onLongPress;

  @override
  Widget build(BuildContext context) {
    final p = LevelPistColors.of(context);
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context);
    final stacked = MediaQuery.textScalerOf(context).scale(1) > stackAt;
    final posStyle = pistStyle(
      LevelTypePist.position,
      color: me ? p.positionYou : p.position,
    );
    // Big Shoulders numerals follow Dynamic Type up to 2×, so a lane never turns into a poster at AX5.
    final pct = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2,
      child: Text(
        pctText,
        maxLines: 1,
        textAlign: TextAlign.end,
        style: pistStyle(LevelTypePist.pct, color: c.inkPrimary),
      ),
    );
    final nameLine = Wrap(
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (stacked)
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 2,
            child: Text(
              position,
              style: posStyle.copyWith(fontSize: LevelTypePist.pct.size),
            ),
          ),
        Text(name, style: t.rowName),
        ...chips,
      ],
    );
    final track = _LaneTrack(
      fraction: fraction,
      me: me,
      initials: initials,
      finishTick: stacked,
    );
    final body = stacked
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: nameLine),
                  const SizedBox(width: LevelSpace.s8),
                  pct,
                ],
              ),
              if (unitLine != null) Text(unitLine!, style: t.bodySmall),
              const SizedBox(height: LevelSpace.s8),
              Row(
                children: [
                  Expanded(child: track),
                  const SizedBox(width: finishInset),
                ],
              ),
              if (footer.isNotEmpty)
                Wrap(spacing: 6, runSpacing: 4, children: footer),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: LevelPistSize.positionColumn,
                child: Column(
                  children: [
                    Text(position, maxLines: 1, style: posStyle),
                    if (sharedLabel != null)
                      Text(
                        upperFor(locale, sharedLabel!),
                        maxLines: 1,
                        style: pistStyle(
                          LevelTypePist.laneNumber,
                          color: c.inkTertiary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    nameLine,
                    if (unitLine != null)
                      Text(
                        unitLine!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall,
                      ),
                    const SizedBox(height: LevelSpace.s4),
                    track,
                    if (footer.isNotEmpty)
                      Wrap(spacing: 6, runSpacing: 4, children: footer),
                  ],
                ),
              ),
              const SizedBox(width: LevelSpace.s8),
              SizedBox(
                width: LevelPistSize.pctColumn,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: 5),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: pct,
                  ),
                ),
              ),
            ],
          );
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: LevelPistSize.laneRow),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(top: 9, bottom: 8),
          child: MergeSemantics(child: body),
        ),
      ),
    );
  }
}

/// The lane: a thin track, the fill up to the runner, and the runner dot with initials. The fill and the
/// runner stop at the finish line (fraction is capped at 1).
class _LaneTrack extends StatelessWidget {
  const _LaneTrack({
    required this.fraction,
    required this.me,
    required this.initials,
    this.finishTick = false,
  });
  final double fraction;
  final bool me;
  final String initials;

  /// Draw this lane's piece of the finish line at the track end (stacked rows; see [LvLaneBoard]).
  final bool finishTick;

  @override
  Widget build(BuildContext context) {
    final p = LevelPistColors.of(context);
    final c = LevelColors.of(context);
    const dot = LevelPistSize.runnerDot;
    final h = me ? LevelPistSize.laneTrackYou : LevelPistSize.laneTrack;
    return ExcludeSemantics(
      child: SizedBox(
        height: dot,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final x = fraction.clamp(0.0, 1.0) * w;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  top: (dot - LevelPistSize.laneTrack) / 2,
                  height: LevelPistSize.laneTrack,
                  child: ColoredBox(color: p.laneTrack),
                ),
                PositionedDirectional(
                  start: 0,
                  width: x,
                  top: (dot - h) / 2,
                  height: h,
                  child: ColoredBox(
                    color: me ? p.laneFillYou : p.laneFillOther,
                  ),
                ),
                if (finishTick)
                  PositionedDirectional(
                    end: -LevelPistSize.finishLine / 2,
                    top: 0,
                    bottom: 0,
                    width: LevelPistSize.finishLine,
                    child: ColoredBox(color: p.finishLine),
                  ),
                PositionedDirectional(
                  start: (x - dot / 2).clamp(-dot / 2, w - dot / 2),
                  top: 0,
                  width: dot,
                  height: dot,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: me ? p.runnerYou : p.runnerOther,
                      border: Border.all(color: c.bg, width: 2),
                    ),
                    child: Text(
                      initials,
                      maxLines: 1,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontFamily: 'IBMPlexSans',
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: me ? p.onRunnerYou : p.onRunnerOther,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// D-075 Pist week (replaces the v1.2 bar chart behind [LvWeekChart]).
/// - rows (Home): one lane per day with an 8 px bar, the amber par tick, and the value at the end;
/// - cells (Track): the week as seven lane cells (day, value, a small bar with the par tick), today outlined.
/// Above 1.35× text the cells become rows. Amber appears only for a par reference; days are never coloured
/// by success or failure, and there are no streaks.
class LvLaneWeek extends StatelessWidget {
  const LvLaneWeek({
    required this.days,
    required this.semanticFor,
    required this.scale,
    this.reference,
    this.rows = false,
    this.showRest = true,
    super.key,
  });
  final List<WeekDayValue> days;
  final String Function(WeekDayValue d) semanticFor;
  final WeekReference? reference;

  /// Value at the end of a lane (a "nice" maximum above the week and the reference).
  final double scale;
  final bool rows, showRest;

  @override
  Widget build(BuildContext context) {
    final big = MediaQuery.textScalerOf(context).scale(1) > LvLaneRow.stackAt;
    return rows || big ? _rows(context) : _cells(context);
  }

  bool get _hasRef => reference != null && reference!.value > 0;
  bool get _isPar => reference?.kind == WeekReferenceKind.par;

  Color _tickColor(BuildContext context) => _isPar
      ? LevelPistColors.of(context).finishLine
      : LevelColors.of(context).inkTertiary;

  String _day(BuildContext context, WeekDayValue d) {
    final locale = Localizations.localeOf(context);
    return upperFor(
      locale,
      appDigits(DateFormat.E(locale.toLanguageTag())).format(d.date),
    );
  }

  /// "–" for a future or unknown day, "Rest" for a past zero day, else the value.
  String _value(BuildContext context, WeekDayValue d, NumberFormat fmt) {
    final l = AppLocalizations.of(context);
    if (d.isFuture) return '–';
    if (d.value <= 0) return showRest && !d.isToday ? l.chartRest : '–';
    return bidi(context, fmt.format(d.value.round()));
  }

  Widget _lane(
    BuildContext context,
    WeekDayValue d,
    double barH,
    double tickH,
  ) {
    final c = LevelColors.of(context);
    final p = LevelPistColors.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final fill = d.isFuture ? 0.0 : (d.value / scale).clamp(0.0, 1.0) * w;
        final tickX = _hasRef
            ? (reference!.value / scale).clamp(0.0, 1.0) * w
            : null;
        return SizedBox(
          height: tickH,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              PositionedDirectional(
                start: 0,
                end: 0,
                top: (tickH - barH) / 2,
                height: barH,
                child: ColoredBox(color: p.laneTrack),
              ),
              if (fill > 0)
                PositionedDirectional(
                  start: 0,
                  width: fill,
                  top: (tickH - barH) / 2,
                  height: barH,
                  child: ColoredBox(
                    color: d.isToday ? c.chartBarToday : p.laneFillOther,
                  ),
                ),
              if (tickX != null)
                PositionedDirectional(
                  start: tickX - LevelPistSize.weekParTick / 2,
                  top: 0,
                  bottom: 0,
                  width: LevelPistSize.weekParTick,
                  child: ColoredBox(color: _tickColor(context)),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _rows(BuildContext context) {
    final c = LevelColors.of(context);
    final l = AppLocalizations.of(context);
    final loc = Localizations.localeOf(context);
    final full = appDecimal(loc.toLanguageTag());
    final label = pistStyle(LevelTypePist.label, color: c.inkSecondary);
    // Pist review R1 P1-2: week rows follow Dynamic Type up to 2.0× (was a 1.5× cap); the day and value
    // columns widen with the text so nothing shrinks back to ~12 pt.
    final s = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 2.0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_hasRef)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                upperFor(
                  loc,
                  (_isPar ? l.chartParPerDay : l.chartAvgPerDay)(
                    bidi(
                      context,
                      full.format((reference!.value / 10).round() * 10),
                    ),
                  ),
                ),
                style: label.copyWith(color: _tickColor(context)),
              ),
            ),
          for (final d in days)
            Semantics(
              label: semanticFor(d),
              excludeSemantics: true,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: 28 * s),
                child: Row(
                  children: [
                    SizedBox(
                      width: 52 * s,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          _day(context, d),
                          maxLines: 1,
                          style: label.copyWith(
                            color: d.isToday ? c.inkPrimary : c.inkSecondary,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: _lane(context, d, LevelPistSize.weekBar, 18),
                    ),
                    SizedBox(
                      width: 72 * s,
                      child: Text(
                        _value(context, d, full),
                        maxLines: 1,
                        textAlign: TextAlign.end,
                        style: pistStyle(
                          LevelTypePist.dayValue,
                          color: d.value > 0 && !d.isFuture
                              ? c.inkPrimary
                              : c.inkTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _cells(BuildContext context) {
    final c = LevelColors.of(context);
    final p = LevelPistColors.of(context);
    final loc = Localizations.localeOf(context).toLanguageTag();
    final compact = appCompact(loc);
    // Cells only render up to the stack threshold, so a definite height (scaled with text) keeps them equal.
    final h =
        LevelPistSize.dayCell *
        MediaQuery.textScalerOf(context).scale(1).clamp(1.0, LvLaneRow.stackAt);
    return SizedBox(
      height: h,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < days.length; i++)
            Expanded(
              child: Semantics(
                label: semanticFor(days[i]),
                excludeSemantics: true,
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: LevelPistSize.dayCell,
                  ),
                  padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 8),
                  decoration: BoxDecoration(
                    border: days[i].isToday
                        ? Border.all(color: p.todayOutline, width: 1.5)
                        : BorderDirectional(
                            start: i == 0
                                ? BorderSide.none
                                : BorderSide(color: p.laneSeparator),
                          ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // ar day names (الخميس) are wider than a seventh of the row: shrink, never clip.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _day(context, days[i]),
                          maxLines: 1,
                          style: pistStyle(
                            LevelTypePist.label,
                            color: days[i].isToday
                                ? c.inkPrimary
                                : c.inkSecondary,
                          ).copyWith(letterSpacing: 0.5),
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _value(context, days[i], compact),
                          maxLines: 1,
                          style: pistStyle(
                            LevelTypePist.dayCell,
                            color: days[i].value > 0 && !days[i].isFuture
                                ? c.inkPrimary
                                : c.inkTertiary,
                          ),
                        ),
                      ),
                      _lane(context, days[i], 3, 10),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// D-075 Pist grain (tokens v2.0 pist.grain): the baked 140 px tile (tool/gen_grain.py) at 3.5 % alpha.
/// Dark only, never animated, and only behind large display figures: never behind text under 17 px, never in
/// Fuel (Brand). Today it sits behind the Home lap.
class LvGrain extends StatelessWidget {
  const LvGrain({
    required this.child,
    this.shape = const RoundedRectangleBorder(),
    super.key,
  });
  final Widget child;

  /// The grain's outline; the lap uses a stadium so the texture never shows as a box.
  final ShapeBorder shape;

  static const _asset = 'assets/textures/pist_grain@3x.png';
  static const opacityDark = 0.035;

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).brightness != Brightness.dark) return child;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        image: const DecorationImage(
          image: AssetImage(_asset),
          repeat: ImageRepeat.repeat,
          scale: 3,
          opacity: opacityDark,
          alignment: Alignment.topLeft,
        ),
      ),
      child: child,
    );
  }
}

/// Pist P-3 kicker: a painted label (uppercase, locale-aware, +0.14em, ink.tertiary) followed by a dashed day
/// rule (border.dashed 6/4). Used for meal groups (Fuel) and activity day groups (Track).
class LvKicker extends StatelessWidget {
  const LvKicker(
    this.label, {
    this.trailing,
    this.asTyped = const [],
    super.key,
  });
  final String label;
  final Widget? trailing;

  /// Parts of [label] the user typed: shown as typed, never uppercased.
  final List<String> asTyped;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final p = LevelPistColors.of(context);
    return Semantics(
      header: true,
      label: label,
      child: Row(
        children: [
          ExcludeSemantics(
            child: Text(
              upperExcept(Localizations.localeOf(context), label, asTyped),
              style: pistStyle(LevelTypePist.label, color: c.inkTertiary),
            ),
          ),
          const SizedBox(width: LevelSpace.s8),
          Expanded(
            child: SizedBox(
              height: 1,
              child: CustomPaint(painter: _DashedRule(p.dashed)),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: LevelSpace.s8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class _DashedRule extends CustomPainter {
  _DashedRule(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 10) {
      canvas.drawLine(
        Offset(x, 0.5),
        Offset((x + 6).clamp(0, size.width), 0.5),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedRule old) => old.color != color;
}

/// Pist §4.1 date strip: seven day cells in the Track cell grammar. Today gets a 1.5 px outline in the theme's
/// primary (ink inside FuelScope, so Fuel stays volt-free); the selected day gets a 3 px base bar. Future days
/// are disabled. Each cell is a "button, selected" with its full date as the label.
class LvDayStrip extends StatelessWidget {
  const LvDayStrip({
    required this.days,
    required this.selected,
    required this.today,
    required this.onSelect,
    super.key,
  });
  final List<DateTime> days;
  final DateTime selected, today;
  final ValueChanged<DateTime> onSelect;

  /// AX3 and above (text ≥ 2×): a single day header replaces the seven cells.
  static const axHeaderAt = 2.0;

  static bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final p = LevelPistColors.of(context);
    final mark = Theme.of(context).colorScheme.primary;
    final locale = Localizations.localeOf(context);
    final tag = locale.toLanguageTag();
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final big = scale > LvLaneRow.stackAt;
    // Pist review R1 P1-2: at AX3+ seven cells can't hold scaled text, so the strip becomes one day header
    // (Plex 600, following Dynamic Type) between the caller's back/forward buttons.
    if (scale >= axHeaderAt) {
      return Semantics(
        header: true,
        liveRegion: true,
        child: Text(
          appDigits(DateFormat.MMMMEEEEd(tag)).format(selected),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium!
              .copyWith(fontWeight: FontWeight.w600, color: c.inkPrimary),
        ),
      );
    }
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: Row(
        children: [
          for (var i = 0; i < days.length; i++)
            Expanded(
              child: Builder(
                builder: (context) {
                  final d = days[i];
                  final isToday = _same(d, today);
                  final isSel = _same(d, selected);
                  final future = d.isAfter(today) && !isToday;
                  return Semantics(
                    button: true,
                    selected: isSel,
                    enabled: !future,
                    label: DateFormat.MMMMEEEEd(tag).format(d),
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: future ? null : () => onSelect(d),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 52),
                        padding: const EdgeInsetsDirectional.symmetric(
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          border: isToday
                              ? Border.all(color: mark, width: 1.5)
                              : BorderDirectional(
                                  start: i == 0
                                      ? BorderSide.none
                                      : BorderSide(color: p.laneSeparator),
                                ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              upperFor(
                                locale,
                                appDigits(DateFormat.E(tag)).format(d),
                              ),
                              maxLines: 1,
                              style: pistStyle(
                                LevelTypePist.label,
                                color: future ? c.inkTertiary : c.inkSecondary,
                              ).copyWith(letterSpacing: big ? 0 : 0.5),
                            ),
                            Text(
                              appDigits(DateFormat.d(tag)).format(d),
                              style: pistStyle(
                                LevelTypePist.dayValue,
                                color: future ? c.inkTertiary : c.inkPrimary,
                              ),
                            ),
                            SizedBox(
                              height: LevelPistSize.tabEdge,
                              width: double.infinity,
                              child: isSel
                                  ? ColoredBox(color: c.inkPrimary)
                                  : null,
                            ),
                          ],
                        ),
                      ),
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

/// Pist §3.6 trailing row value: the figure in pist.rowValue (Big Shoulders) with its unit underneath in
/// Plex. Numbers are isolated for RTL by the caller (bidi).
class LvRowValue extends StatelessWidget {
  const LvRowValue({required this.number, this.unit, super.key});
  final String number;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          number,
          maxLines: 1,
          style: pistStyle(LevelTypePist.rowValue, color: c.inkPrimary),
        ),
        if (unit != null && unit!.isNotEmpty)
          Text(
            unit!,
            maxLines: 1,
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }
}

/// Pist §4 loading: skeleton lanes. Rows of 2 px `skeleton` lines in the shape of list rows (a title line
/// and a shorter meta line). A slow shimmer to skeletonHighlight; static under Reduce Motion. One live
/// "loading" label for screen readers; the lines themselves are decorative.
class LvSkeleton extends StatefulWidget {
  const LvSkeleton({this.rows = 6, this.padding, super.key});
  final int rows;
  final EdgeInsetsGeometry? padding;

  @override
  State<LvSkeleton> createState() => _LvSkeletonState();
}

class _LvSkeletonState extends State<LvSkeleton>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _c.stop();
      _c.value = 0;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    return Semantics(
      label: AppLocalizations.of(context).loading,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Padding(
          padding:
              widget.padding ??
              const EdgeInsetsDirectional.symmetric(
                horizontal: LevelSpace.gutter,
                vertical: LevelSpace.s24,
              ),
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final line = Color.lerp(
                c.skeleton,
                c.skeletonHighlight,
                _c.value,
              )!;
              Widget bar(double f) => FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: f,
                child: SizedBox(height: 2, child: ColoredBox(color: line)),
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < widget.rows; i++)
                    SizedBox(
                      height: 64,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          bar(i.isEven ? 0.62 : 0.48),
                          const SizedBox(height: LevelSpace.s12),
                          bar(i.isEven ? 0.34 : 0.4),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Pist §4.1 (R2-P1-1): a day total at data size, never a hero. pist.label kicker (the day, uppercased per
/// locale), then the figure in pist.stat (34) with its unit in Plex. No amber, no volt (Fuel).
class LvDayTotal extends StatelessWidget {
  const LvDayTotal({
    required this.label,
    required this.number,
    required this.unit,
    super.key,
  });
  final String label, number, unit;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final loc = Localizations.localeOf(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            upperFor(loc, label),
            semanticsLabel: label,
            style: pistStyle(LevelTypePist.label, color: c.inkSecondary),
          ),
          const SizedBox(height: LevelSpace.s4),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: LevelSpace.s8,
            children: [
              Text(
                number,
                style: pistStyle(LevelTypePist.stat, color: c.inkPrimary),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 4),
                child: Text(
                  unit,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pist §4.2 "your par" block: the one painted numeral on Profile. A 2×14 amber finish-line glyph before a
/// pist.label kicker, then the weekly par in pist.stat with its unit in Plex. No lap (Home owns the lap).
class LvParBlock extends StatelessWidget {
  const LvParBlock({
    required this.label,
    required this.number,
    required this.unit,
    super.key,
  });
  final String label, number, unit;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final p = LevelPistColors.of(context);
    final loc = Localizations.localeOf(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Pist review R1 P2-4: the glyph grows with the label (2×14 at 1×).
              ExcludeSemantics(
                child: SizedBox(
                  width: 2 * MediaQuery.textScalerOf(context).scale(1),
                  height: MediaQuery.textScalerOf(context).scale(14),
                  child: ColoredBox(color: p.finishLine),
                ),
              ),
              const SizedBox(width: LevelSpace.s8),
              Flexible(
                child: Text(
                  upperFor(loc, label),
                  semanticsLabel: label,
                  style: pistStyle(LevelTypePist.label, color: c.inkSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: LevelSpace.s8),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: LevelSpace.s8,
            children: [
              Text(
                number,
                style: pistStyle(LevelTypePist.stat, color: c.inkPrimary),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 4),
                child: Text(
                  unit,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pist P-3 screen title: pageTitle (Big Shoulders), uppercased for the locale (tr: i→İ). Screen readers get
/// the original casing. Sheets, onboarding questions and calm flows (deletion, consent) don't use it.
class LvPageTitle extends StatelessWidget {
  const LvPageTitle(this.text, {this.asTyped = const [], super.key});
  final String text;

  /// Parts of [text] the user typed (challenge, crew, person names): shown as typed, never uppercased.
  final List<String> asTyped;

  @override
  Widget build(BuildContext context) => Text(
    upperExcept(Localizations.localeOf(context), text, asTyped),
    semanticsLabel: text,
    style: Theme.of(context).textTheme.headlineMedium,
  );
}

/// Pist §4.5 Arena list trailing: the % in pist.pct over a 60×2 mini lane with a finish tick. A par challenge
/// shows your fill (volt) stopping at the amber tick; a Crew Goal shows an ink fill with an ink.secondary
/// mark, never amber (DD-039). The fill never passes the tick.
class LvLaneSummary extends StatelessWidget {
  const LvLaneSummary({
    required this.pctText,
    required this.fraction,
    this.crewGoal = false,
    super.key,
  });
  final String pctText;
  final double fraction;
  final bool crewGoal;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final p = LevelPistColors.of(context);
    const w = 60.0;
    final f = fraction.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 2,
          child: Text(
            pctText,
            maxLines: 1,
            style: pistStyle(LevelTypePist.pct, color: c.inkPrimary),
          ),
        ),
        const SizedBox(height: 4),
        ExcludeSemantics(
          child: SizedBox(
            width: w,
            height: 10,
            child: Stack(
              children: [
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  top: 4,
                  height: LevelPistSize.laneTrack,
                  child: ColoredBox(color: p.laneTrack),
                ),
                PositionedDirectional(
                  start: 0,
                  width: (w - LevelPistSize.finishLine) * f,
                  top: 4,
                  height: LevelPistSize.laneTrack,
                  child: ColoredBox(
                    color: crewGoal ? c.inkPrimary : p.laneFillYou,
                  ),
                ),
                PositionedDirectional(
                  end: 0,
                  top: 0,
                  bottom: 0,
                  width: LevelPistSize.finishLine,
                  child: ColoredBox(
                    color: crewGoal ? c.inkSecondary : p.finishLine,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Pist §4.3 step indicator (moved from onboarding.dart): a lane strip under a painted "ADIM 2/7" kicker.
class LvStepHeader extends StatelessWidget {
  const LvStepHeader({required this.step, required this.total, super.key});
  final int step, total;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final p = LevelPistColors.of(context);
    final l = AppLocalizations.of(context);
    final label = l.stepOf(step, total);
    // Pist §4.3: the step indicator is a lane strip — done cells filled ink.secondary, the current one with a
    // volt top edge — under a painted kicker ("ADIM 2/7").
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          upperFor(Localizations.localeOf(context), label),
          semanticsLabel: label,
          style: pistStyle(LevelTypePist.label, color: c.inkTertiary),
        ),
        const SizedBox(height: LevelSpace.s8),
        ExcludeSemantics(
          child: SizedBox(
            height: 10,
            child: Row(
              children: [
                for (var i = 1; i <= total; i++) ...[
                  if (i > 1) const SizedBox(width: 2),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: i < step ? c.inkSecondary : Colors.transparent,
                        border: Border(
                          top: i == step
                              ? BorderSide(
                                  color: c.brandPrimary,
                                  width: LevelPistSize.tabEdge,
                                )
                              : BorderSide(color: p.laneLine),
                          bottom: BorderSide(color: p.laneLine),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
