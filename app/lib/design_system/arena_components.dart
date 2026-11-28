// Arena and Crews components (Brand ARENA_CREWS_V1_2 §1). Amber marks par only; volt marks only
// you and actions; KIT colours appear only on crests; the Crew Goal meter is ink (shared goal).
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../core/format.dart';
import '../l10n/gen/app_localizations.dart';
import 'icons.dart';
import 'level_theme.dart';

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

/// Square crest, radius 6, KIT colour + initials in `onCrew` (≥ 7.3:1 dark, ≥ 4.88:1 light).
class LvCrewCrest extends StatelessWidget {
  const LvCrewCrest({
    required this.crewId,
    required this.name,
    this.size = 40,
    super.key,
  });
  final String crewId, name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: crewKit(c, crewId),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          initialsOf(name),
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            color: c.onCrew,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.36,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}

/// 32 px initials avatar; "you" gets a 2 px volt ring.
class LvAvatar extends StatelessWidget {
  const LvAvatar({
    required this.name,
    this.me = false,
    this.size = 32,
    super.key,
  });
  final String? name;
  final bool me;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final ini = initialsOf(name);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.surfaceSunken,
          border: me ? Border.all(color: c.brandPrimary, width: 2) : null,
        ),
        child: ini.isEmpty
            ? Icon(
                Icons.person_rounded,
                size: size * 0.55,
                color: c.inkSecondary,
              )
            : Text(
                ini,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  color: c.inkPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: size * 0.36,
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
    final f = fraction.clamp(0.0, 1.0);
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            Container(
              height: 12,
              width: box.maxWidth,
              decoration: BoxDecoration(
                color: c.lineDefault,
                borderRadius: BorderRadius.circular(LevelRadius.sm),
              ),
            ),
            Container(
              height: 12,
              width: box.maxWidth * f,
              decoration: BoxDecoration(
                color: c.inkPrimary,
                borderRadius: BorderRadius.circular(LevelRadius.sm),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum MarkerTone { par, neutral, you }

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
    final (bg, fg) = switch (tone) {
      MarkerTone.par => (c.parContainer, c.onParContainer),
      MarkerTone.you => (c.primaryContainer, c.onPrimaryContainer),
      MarkerTone.neutral => (c.surfaceSunken, c.inkSecondary),
    };
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(LevelRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            LvIcon(icon!, size: 13 * iconScale(context), color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall!
                  .copyWith(color: fg, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two-option segmented control (neutral selection, never volt).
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
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surfaceSunken,
        borderRadius: BorderRadius.circular(LevelRadius.pill),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                child: InkWell(
                  borderRadius: BorderRadius.circular(LevelRadius.pill),
                  onTap: () => onChanged(i),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 40),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == index ? c.surfaceRaised : null,
                      borderRadius: BorderRadius.circular(LevelRadius.pill),
                    ),
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.3,
                      child: Text(
                        labels[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelLarge!.copyWith(
                          color: i == index ? c.inkPrimary : c.inkSecondary,
                          fontWeight: i == index
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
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

/// % with the sign smaller (40 px) and volt in dark, placed where the locale puts it (TR "%64", EN "64%").
class LvMegaPercent extends StatelessWidget {
  const LvMegaPercent({required this.text, this.size = 72, super.key});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final mega = LevelNumerics.of(context).mega
        .copyWith(fontSize: size, color: c.inkPrimary);
    final sign = mega.copyWith(
      fontSize: 40,
      color: c.isDark ? c.brandPrimary : c.inkSecondary,
    );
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
      final s = NumberFormat.decimalPatternDigits(
        locale: loc,
        decimalDigits: 1,
      ).format(km);
      return unitsImperial ? l.unitMi(s) : l.unitKm(s);
    case 'days':
      return l.createPledgeDays(value.round());
    default:
      return nf.format(value);
  }
}

String pct(String? loc, num fraction) =>
    appPercent(loc).format(fraction.clamp(0, 1));
