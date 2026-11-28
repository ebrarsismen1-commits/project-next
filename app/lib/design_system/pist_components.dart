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
    // AX5: like the v1.2 chart, week text caps at 1.5× (each day keeps its full VoiceOver label).
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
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
                constraints: const BoxConstraints(minHeight: 28),
                child: Row(
                  children: [
                    SizedBox(
                      width: 52,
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
                      width: 72,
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
                      Text(
                        _day(context, days[i]),
                        maxLines: 1,
                        style: pistStyle(
                          LevelTypePist.label,
                          color: days[i].isToday
                              ? c.inkPrimary
                              : c.inkSecondary,
                        ).copyWith(letterSpacing: 0.5),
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
