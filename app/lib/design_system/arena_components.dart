// Arena and Crews components (Brand ARENA_CREWS_V1_2 §1). Amber marks par only; volt marks only
// you and actions; KIT colours appear only on crests; the Crew Goal meter is ink (shared goal).
import 'package:flutter/material.dart';

import '../core/format.dart';
import '../l10n/gen/app_localizations.dart';
import 'icons.dart';
import 'level_theme.dart';
import 'tokens.g.dart';

/// A stable KIT colour for a Crew, from its id (only on crests).
Color crewKit(LevelColors c, String crewId) =>
    c.crew[crewId.codeUnits.fold<int>(0, (a, b) => a + b) % c.crew.length];

String initialsOf(String? name) {
  final parts = (name ?? '').trim().split(RegExp(r'\s+'));
  return parts
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0])
      .join()
      .toUpperCase();
}

/// Pist §4.4 crest (Brand ruling): an ink initial on surfaceSunken, radius 3, a 1 px laneLine border; the
/// KIT colour (D-036) appears only as a 3 px start-side edge bar (mirrored in RTL). The KIT palette excludes
/// volt and amber, so the bar never reads as "you" or par. Sizes: 32 in lists, 40 on challenge headers,
/// 56 on crew home. Decorative: the crew name beside it carries the label.
class LvCrewCrest extends StatelessWidget {
  const LvCrewCrest({
    required this.crewId,
    required this.name,
    this.size = 32,
    super.key,
  });
  final String crewId, name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final p = LevelPistColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.surfaceSunken,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: p.laneLine),
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: 3,
              child: ColoredBox(color: crewKit(c, crewId)),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 3),
                child: Text(
                  initialsOf(name),
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  // Big Shoulders 800 (bundled; 600 would be synthesised) at 0.45× the crest.
                  style: pistStyle(LevelTypePist.position, color: c.inkPrimary)
                      .copyWith(
                        fontSize: size * 0.45,
                        fontWeight: FontWeight.w800,
                        fontVariations: const [FontVariation('wght', 800)],
                        height: 1,
                        letterSpacing: 0,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pist §4.4 runner dot: a 24 pt circle with initials. Others are runnerOther; you are runnerYou (volt in
/// dark; ink with volt initials in light, where volt is only text on ink). Decorative: the name carries it.
class LvAvatar extends StatelessWidget {
  const LvAvatar({
    required this.name,
    this.me = false,
    this.size = 24,
    super.key,
  });
  final String? name;
  final bool me;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = LevelPistColors.of(context);
    final ini = initialsOf(name);
    final fg = me ? p.onRunnerYou : p.onRunnerOther;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: me ? p.runnerYou : p.runnerOther,
        ),
        child: ini.isEmpty
            ? LvIcon(LvIcons.person, size: size * 0.6, color: fg)
            : Text(
                ini,
                maxLines: 1,
                textScaler: TextScaler.noScaling,
                style: pistStyle(LevelTypePist.position, color: fg).copyWith(
                  fontSize: size * 0.45,
                  fontWeight: FontWeight.w800,
                  fontVariations: const [FontVariation('wght', 800)],
                  height: 1,
                  letterSpacing: 0,
                ),
              ),
      ),
    );
  }
}

/// Board bar: 8 px, radius 4. Fill ink.secondary for others, volt for you only; amber par tick at
/// the end of every bar; the fill never passes the tick (DD-029). Ranks are never colour-coded.
class LvBoardBar extends StatelessWidget {
  const LvBoardBar({
    required this.fraction,
    this.me = false,
    this.height = 8,
    super.key,
  });
  final double fraction;
  final bool me;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final glow = c.isDark && !MediaQuery.highContrastOf(context)
        ? const [BoxShadow(color: Color(0x8CFFC233), blurRadius: 8)]
        : const <BoxShadow>[];
    final f = fraction.clamp(0.0, 1.0);
    return ExcludeSemantics(
      child: SizedBox(
        height: height + 8,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth - 2;
            return Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                SizedBox(width: box.maxWidth, height: height + 8),
                Container(
                  height: height,
                  width: w,
                  decoration: BoxDecoration(
                    color: c.lineDefault,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Container(
                  height: height,
                  width: w * f,
                  decoration: BoxDecoration(
                    color: me ? c.brandPrimary : c.inkSecondary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                PositionedDirectional(
                  start: w,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 2,
                    decoration: BoxDecoration(
                      color: c.par,
                      borderRadius: BorderRadius.circular(1),
                      boxShadow: glow,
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

/// Crew Goal meter: 12 px, ink fill (shared goal: no volt, no amber).
class LvCrewGoalMeter extends StatelessWidget {
  const LvCrewGoalMeter({required this.fraction, super.key});
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final p = LevelPistColors.of(context);
    final f = fraction.clamp(0.0, 1.0);
    // Pist §4.4 / DD-039: a single lane in ink (a shared result, not "you"), the end mark in ink.secondary —
    // never amber, because a Crew Goal is not a par. The fill never passes the end mark.
    return ExcludeSemantics(
      child: SizedBox(
        height: 16,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth - LevelPistSize.finishLine;
            return Stack(
              children: [
                PositionedDirectional(
                  start: 0,
                  end: LevelPistSize.finishLine,
                  top: 6,
                  height: 4,
                  child: ColoredBox(color: p.laneTrack),
                ),
                PositionedDirectional(
                  start: 0,
                  width: w * f,
                  top: 6,
                  height: 4,
                  child: ColoredBox(color: c.inkPrimary),
                ),
                PositionedDirectional(
                  end: 0,
                  top: 0,
                  bottom: 0,
                  width: LevelPistSize.finishLine,
                  child: ColoredBox(color: c.inkSecondary),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Pist §3.4 chip kinds. par is the only amber chip; status ("Par hedefinde") is an outline and never volt;
/// you is the one volt-tinted chip ("Sen").
enum MarkerTone { par, neutral, you, status }

/// Marker chip: STARTER/COMEBACK use the par container; others neutral; "you"/"on par" brand container.
class LvMarkerChip extends StatelessWidget {
  const LvMarkerChip({
    required this.label,
    this.tone = MarkerTone.neutral,
    this.icon,
    super.key,
  });
  final String label;
  final MarkerTone tone;
  final LvIconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final (Color bg, Color fg, Color? border) = switch (tone) {
      MarkerTone.par => (c.parContainer, c.onParContainer, null),
      MarkerTone.you => (c.primaryContainer, c.onPrimaryContainer, null),
      MarkerTone.neutral => (c.actionTonal, c.inkSecondary, null),
      MarkerTone.status => (Colors.transparent, c.inkPrimary, c.inkSecondary),
    };
    // Radius 3, 6 pt side padding, min 16 high; never truncated (the row grows instead).
    return Container(
      constraints: const BoxConstraints(minHeight: 16),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 6,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(3),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            LvIcon(icon!, size: 12 * iconScale(context), color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall!.copyWith(
                color: fg,
                fontSize: LevelTypePist.chip.size,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pist §3.3 segmented control: a strip of lane cells like the tab bar. The active cell gets a 3 px top edge
/// (volt; ink in Fuel through FuelScope's primary) that slides between cells. Above 1.35× text it becomes a
/// vertical list with a leading check. Each option is a "button, selected" with a 44 hit area.
class LvSegmented extends StatelessWidget {
  const LvSegmented({
    required this.labels,
    required this.index,
    required this.onChanged,
    super.key,
  });
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final p = LevelPistColors.of(context);
    final edge = Theme.of(context).colorScheme.primary;
    final locale = Localizations.localeOf(context);
    final reduce = MediaQuery.of(context).disableAnimations;
    if (MediaQuery.textScalerOf(context).scale(1) > 1.35) {
      return DecoratedBox(
        decoration: BoxDecoration(border: Border.all(color: p.laneLine)),
        child: Column(
          children: [
            for (var i = 0; i < labels.length; i++)
              Semantics(
                button: true,
                selected: i == index,
                child: InkWell(
                  onTap: () => onChanged(i),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      border: i == 0
                          ? null
                          : Border(top: BorderSide(color: p.laneLine)),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 28,
                          child: i == index
                              ? LvIcon(
                                  LvIcons.check,
                                  size: 20,
                                  color: c.inkPrimary,
                                )
                              : null,
                        ),
                        Expanded(
                          child: Text(
                            labels[i],
                            style: Theme.of(context).textTheme.bodyLarge!
                                .copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: i == index
                                      ? c.inkPrimary
                                      : c.inkTertiary,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(border: Border.all(color: p.laneLine)),
      child: SizedBox(
        height: 40,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth / labels.length;
            return Stack(
              children: [
                Row(
                  children: [
                    for (var i = 0; i < labels.length; i++)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: i == index,
                          label: labels[i],
                          child: InkWell(
                            onTap: () => onChanged(i),
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                border: i == 0
                                    ? null
                                    : BorderDirectional(
                                        start: BorderSide(color: p.laneLine),
                                      ),
                              ),
                              child: ExcludeSemantics(
                                child: MediaQuery.withClampedTextScaling(
                                  maxScaleFactor: 1.3,
                                  child: Text(
                                    upperFor(locale, labels[i]),
                                    maxLines: 1,
                                    overflow: TextOverflow.fade,
                                    softWrap: false,
                                    style: pistStyle(
                                      LevelTypePist.tab,
                                      color: i == index
                                          ? c.inkPrimary
                                          : c.inkTertiary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                AnimatedPositionedDirectional(
                  duration: reduce ? Duration.zero : LevelMotion.base,
                  curve: Curves.easeOut,
                  top: 0,
                  start: w * index,
                  width: w,
                  height: LevelPistSize.tabEdge,
                  child: IgnorePointer(child: ColoredBox(color: edge)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

const reactionGlyphs = {
  'CHEER': '🙌',
  'FIRE': '🔥',
  'CLAP': '👏',
  'STRONG': '💪',
};

/// Reaction pill: glyph + count on surfaceSunken (32 high, 44 hit). Fixed set; no free text.
class LvReactionPill extends StatelessWidget {
  const LvReactionPill({
    required this.kind,
    required this.count,
    required this.mine,
    this.onTap,
    super.key,
  });
  final String kind;
  final int count;
  final bool mine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    return Semantics(
      button: true,
      selected: mine,
      label: '$kind $count',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LevelRadius.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Container(
            height: 32,
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: c.surfaceSunken,
              borderRadius: BorderRadius.circular(LevelRadius.pill),
              border: mine ? Border.all(color: c.lineStrong) : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Text(
                    reactionGlyphs[kind] ?? '',
                    textScaler: TextScaler.noScaling,
                  ),
                ),
                if (count > 0) ...[
                  const SizedBox(width: 4),
                  Text(
                    '$count',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Locked option for 16–17 (Brand P1): lock icon + title + "Hesabında kullanılamıyor". Not interactive and
/// announced as unavailable — never a disabled switch, which reads as "off by choice".
class LvLockedRow extends StatelessWidget {
  const LvLockedRow({required this.title, super.key});
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '$title, ${l.lockedNotAvailable}',
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: LevelSpace.s12,
        ),
        child: Row(
          children: [
            LvIcon(
              LvIcons.private,
              size: 20 * iconScale(context),
              color: c.inkTertiary,
            ),
            const SizedBox(width: LevelSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: t.bodyLarge!.copyWith(color: c.inkSecondary),
                  ),
                  Text(l.lockedNotAvailable, style: t.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The unit word for a metric ("Dakika", "Adım", "Km"), for board secondary lines and unit chips.
String unitWord(AppLocalizations l, String? metric) => switch (metric) {
  'STEPS' => l.healthPrimerReadSteps,
  'SESSIONS' => l.logSessions,
  'DISTANCE_WALK_RUN' || 'DISTANCE_CYCLE' || 'DISTANCE_SWIM' => l.logDistance,
  'QUALIFYING_DAYS' => l.tplActiveDays,
  _ => l.todayActiveMinutes,
};

/// % with the sign smaller (40 px) in ink.secondary (Pist review R1 P2-1: never volt), placed where the locale puts it (TR "%64", EN "64%").
class LvMegaPercent extends StatelessWidget {
  const LvMegaPercent({required this.text, this.size = 72, super.key});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final mega = LevelNumerics.of(context).mega
        .copyWith(fontSize: size, color: c.inkPrimary);
    final sign = mega.copyWith(fontSize: 40, color: c.inkSecondary);
    final parts = RegExp(
      r'[\d.,\s\u00a0\u066b\u066c\u0660-\u0669]+|[^\d.,\s\u00a0\u066b\u066c\u0660-\u0669]+',
    ).allMatches(text).map((m) => m.group(0)!).toList();
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Text.rich(
        TextSpan(
          children: [
            for (final p in parts)
              TextSpan(
                text: p,
                style: RegExp(r'\d|[\u0660-\u0669]').hasMatch(p) ? mega : sign,
              ),
          ],
        ),
        semanticsLabel: text,
      ),
    );
  }
}

/// A metric value with its unit, formatted for the locale ("120 dk", "39.300 adım", "4,2 km").
String metricValue(AppLocalizations l, String? loc, String? unit, num? v) {
  final value = v ?? 0;
  final nf = appDecimal(loc);
  String swap(String s, int n) => s.replaceFirst('$n', nf.format(n));
  switch (unit) {
    case 'steps':
      return swap(l.unitSteps(value.round()), value.round());
    case 'min':
      return swap(l.unitMinutes(value.round()), value.round());
    case 'sessions':
      return swap(l.unitSessions(value.round()), value.round());
    case 'km':
      final km = unitsImperial ? value * 1000 / metresPerMile : value;
      final s = appDecimal1(loc).format(km);
      return unitsImperial ? l.unitMi(s) : l.unitKm(s);
    case 'days':
      return l.createPledgeDays(value.round());
    default:
      return nf.format(value);
  }
}

String pct(String? loc, num fraction) =>
    appPercent(loc).format(fraction.clamp(0, 1));

/// D-030 tie display: board percents, one per row. Rows whose different engine values round to the same whole %
/// get one decimal (two if still equal), so the order stays truthful. Equal values keep the plain % and the shared
/// rank shows the tie.
List<String> boardPercents(String? loc, List<num> fractions) {
  final f = [for (final x in fractions) x.clamp(0, 1).toDouble()];
  String fmt(double v, int digits) =>
      (appPercent(loc)
            ..minimumFractionDigits = digits
            ..maximumFractionDigits = digits)
          .format(v);
  return [
    for (var i = 0; i < f.length; i++)
      () {
        var digits = 0;
        bool clash(int d) => [
          for (var j = 0; j < f.length; j++)
            if (f[j] != f[i] && fmt(f[j], d) == fmt(f[i], d)) j,
        ].isNotEmpty;
        while (digits < 2 && clash(digits)) {
          digits++;
        }
        return fmt(f[i], digits);
      }(),
  ];
}
