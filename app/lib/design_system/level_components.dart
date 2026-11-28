// REDESIGN_V1_1 components: par hero, stat strip, week chart, source row, activity row and
// profile header. Tokens come from LevelColors / LevelNumerics only.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/format.dart';

import '../l10n/gen/app_localizations.dart';
import 'level_theme.dart';
import 'tokens.g.dart';
import 'widgets.dart';

/// Splits a localized string around its number so the number and the unit are two spans (§2):
/// `LvValue(text: '30 dk', number: '30', style: numerics.row)` → **30** dk.
class LvValue extends StatelessWidget {
  const LvValue({
    required this.text,
    required this.number,
    required this.style,
    this.unitStyle,
    this.textAlign,
    super.key,
  });
  final String text, number;
  final TextStyle style;
  final TextStyle? unitStyle;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final unit = unitStyle ?? LevelNumerics.of(context).unit;
    final i = text.indexOf(number);
    final before = i > 0 ? text.substring(0, i).trimRight() : '';
    final after = i >= 0 ? text.substring(i + number.length).trimLeft() : '';
    final spans = i < 0
        ? [TextSpan(text: text, style: style)]
        : [
            if (before.isNotEmpty) TextSpan(text: '$before ', style: unit),
            TextSpan(text: number, style: style),
            if (after.isNotEmpty) TextSpan(text: ' $after', style: unit),
          ];
    return Text.rich(TextSpan(children: spans), textAlign: textAlign);
  }
}

/// The label part of a localized "{name} {grams} g" string, e.g. "Protein" from macroProtein.
String templateLabel(String Function(String) template) {
  const probe = '\u0001';
  final parts = template(probe).split(probe).map((p) => p.trim()).toList();
  return parts.reduce((a, b) => a.length >= b.length ? a : b);
}

/// The unit part of a localized "{name} {grams} g" string ("g").
String templateUnit(String Function(String) template) {
  const probe = '\u0001';
  final parts = template(probe).split(probe).map((p) => p.trim()).toList();
  return parts.reduce((a, b) => a.length < b.length ? a : b);
}

/// 40 × 40 leading tile on `surfaceSunken`, radius 6, 22 px icon (v1.2 §4).
class LvIconTile extends StatelessWidget {
  const LvIconTile({
    required this.icon,
    this.color,
    this.size = LevelPistSize.activityIcon,
    super.key,
  });
  final LvIconData icon;
  final Color? color;

  /// Activity rows use 26; settings rows use 24 (Pist §4.2).
  final double size;
  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    // D-075 Pist: rows carry a bare monoline icon, never a grey rounded square.
    return ExcludeSemantics(
      child: SizedBox(
        width: 32,
        height: 32,
        child: LvIcon(icon, size: size, color: color ?? c.inkPrimary),
      ),
    );
  }
}

/// 44 × 44 icon button; the tooltip is its accessible label.
class LvIconButton extends StatelessWidget {
  const LvIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.iconSize = 24,
    super.key,
  });
  final LvIconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;
  final double iconSize;
  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: iconSize * iconScale(context),
      constraints: BoxConstraints.tightFor(
        width: 44 * iconScale(context),
        height: 44 * iconScale(context),
      ),
      padding: EdgeInsets.zero,
      color: color ?? LevelColors.of(context).inkPrimary,
      style: IconButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LevelRadius.md),
        ),
      ),
      icon: LvIcon(icon),
    );
  }
}

/// Par bar (DD-029): the fill never passes the par line, which sits at the end and glows on dark.
/// `onHero` uses the hero roles (v1.2 §2).
class LvParBar extends StatelessWidget {
  const LvParBar({required this.fraction, this.onHero = false, super.key});
  final double fraction;
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final track = onHero ? c.heroTrack : c.lineDefault;
    final fill = onHero ? c.heroFill : c.brandPrimary;
    final line = onHero ? c.heroPar : c.par;
    // The light hero is an ink block, so the amber line glows there too (§1).
    final glow = (c.isDark || onHero) && !MediaQuery.highContrastOf(context)
        ? const [BoxShadow(color: Color(0x8CFFC233), blurRadius: 10)]
        : const <BoxShadow>[];
    final f = fraction.clamp(0.0, 1.0);
    final reduce = MediaQuery.of(context).disableAnimations;
    return ExcludeSemantics(
      child: SizedBox(
        height: 24,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth - 3;
            return Stack(
              clipBehavior: Clip.none,
              alignment: AlignmentDirectional.centerStart,
              children: [
                SizedBox(width: box.maxWidth, height: 24),
                Container(
                  height: 12,
                  width: w,
                  decoration: BoxDecoration(
                    color: track,
                    borderRadius: BorderRadius.circular(LevelRadius.sm),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduce ? f : 0, end: f),
                  duration: reduce ? Duration.zero : LevelMotion.fill,
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => Container(
                    height: 12,
                    width: w * v,
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius: BorderRadius.circular(LevelRadius.sm),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: w,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 3,
                    decoration: BoxDecoration(
                      color: line,
                      borderRadius: BorderRadius.circular(1.5),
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

enum LvParHeroState { par, onPar, calibrating, notConnected }

/// Home hero (v1.1 §4.1 layout, v1.2 look). Dark: no block. Light: full-bleed ink block.
/// Place it outside the screen gutter; it pads itself by the gutter. Personal par only (D-035, D-062).
class LvParHero extends StatelessWidget {
  const LvParHero({
    required this.state,
    this.percentText,
    this.fraction = 0,
    this.progressText,
    this.daysLeft = 0,
    this.activeDays = 0,
    this.calibrationDone = 0,
    this.calibrationNeeded = 4,
    this.calibrationDaysLeft,
    this.onInfo,
    this.onConnect,
    super.key,
  });
  final LvParHeroState state;
  final String? percentText, progressText;
  final double fraction;
  final int daysLeft, activeDays, calibrationDone, calibrationNeeded;
  final int? calibrationDaysLeft;
  final VoidCallback? onInfo, onConnect;

  @override
  Widget build(BuildContext context) {
    final c = pistHeroColors(context);
    final n = LevelNumerics.of(context);
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final muted = t.bodySmall!.copyWith(
      color: c.heroInkMuted,
      fontWeight: FontWeight.w500,
    );
    final hasPar = state == LvParHeroState.par || state == LvParHeroState.onPar;

    final Widget body;
    final String semantics;
    if (hasPar) {
      final progress = state == LvParHeroState.onPar
          ? l.homeHeroOnPar
          : progressText!;
      semantics = [
        l.homeHeroTitle,
        percentText!,
        progress,
        l.homeHeroDaysLeft(daysLeft),
      ].join(', ');
      // The % sign is smaller and tinted, placed where the locale puts it (TR "%64", EN "64%").
      final mega = n.mega.copyWith(color: c.heroInk);
      // D-075: the sign is half the numeral (as in the Pist board); a fixed 40 px read too small next to the
      // stadium-paint lap number.
      final sign = mega.copyWith(
        fontSize: mega.fontSize! * 0.5,
        // Pist review R1 P2-1: the sign is ink.secondary in both themes (never volt).
        color: c.heroInkMuted,
      );
      final parts = RegExp(r'[\d.,\s ]+|[^\d.,\s ]+')
          .allMatches(percentText!)
          .map((m) => m.group(0)!)
          .toList();
      // D-075 Pist: the weekly par is one lap. The volt runner sits at the progress point and the single
      // amber finish line marks par. The number sits inside the lap.
      final number = MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text.rich(
            TextSpan(
              children: [
                for (final p in parts)
                  TextSpan(
                    text: p,
                    style: RegExp(r'\d').hasMatch(p) ? mega : sign,
                  ),
              ],
            ),
          ),
        ),
      );
      // Pist §4 AX5: at the largest sizes the numeral cannot fit inside the lap, so the lap becomes a ring
      // above it. The ring has no text inside, so it carries no grain (P-6).
      final ringMode = MediaQuery.textScalerOf(context).scale(10) > 20;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ringMode) ...[
            LvLapRing(
              fraction: fraction,
              track: c.heroTrack,
              fill: c.heroFill,
              par: c.heroPar,
            ),
            const SizedBox(height: LevelSpace.s12),
            number,
          ] else
            // Pist grain sits behind the lap only (large numeral; no small text), dark only.
            LvGrain(
              shape: const StadiumBorder(),
              child: LvLapTrack(
                fraction: fraction,
                track: c.heroTrack,
                fill: c.heroFill,
                par: c.heroPar,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 36,
                  ),
                  child: number,
                ),
              ),
            ),
          const SizedBox(height: LevelSpace.s16),
          Text(progress, style: muted.copyWith(fontSize: 15)),
          const SizedBox(height: LevelSpace.s12),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: LevelSpace
                  .s12, // AX5: the two facts touched ("1 gün kaldı5 aktif gün")
              runSpacing: LevelSpace.s4,
              children: [
                Text(l.homeHeroDaysLeft(daysLeft), style: muted),
                Text(l.weekActiveDays(activeDays), style: muted),
              ],
            ),
          ),
        ],
      );
    } else {
      // R5-2: no step source → say how to start; connected but calibrating → the time-based copy.
      final bodyText = state == LvParHeroState.notConnected
          ? l.homeHeroNotConnectedBody(healthPlatformName(l))
          : calibrationDaysLeft == null
          ? l.homeHeroCalibratingBodyGeneric
          : l.homeHeroCalibratingBody(calibrationDaysLeft!);
      semantics = '${l.homeHeroCalibratingTitle}, $bodyText';
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AX5: never split "hazırlanıyor" mid-word (Brand A11Y sweep).
          LvFitTitle(
            l.homeHeroCalibratingTitle,
            style: t.titleLarge!.copyWith(color: c.heroInk, fontSize: 24),
          ),
          const SizedBox(height: LevelSpace.s8),
          Text(bodyText, style: muted.copyWith(fontSize: 15)),
          const SizedBox(height: LevelSpace.s16),
          // Neutral segments: no amber, because there is no par yet.
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < calibrationNeeded; i++) ...[
                  if (i > 0) const SizedBox(width: LevelSpace.s4),
                  Expanded(
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: i < calibrationDone ? c.heroFill : c.heroTrack,
                        borderRadius: BorderRadius.circular(LevelRadius.sm),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (state == LvParHeroState.notConnected) ...[
            const SizedBox(height: LevelSpace.s16),
            TextButton(
              key: const Key('heroConnect'),
              onPressed: onConnect,
              style: TextButton.styleFrom(
                backgroundColor: c.heroFill,
                foregroundColor: c.isDark ? c.onBrandPrimary : c.heroSurface,
                minimumSize: const Size(88, 44),
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
                shape: const StadiumBorder(),
                textStyle: t.labelLarge,
              ),
              child: Text(l.sourceConnect),
            ),
          ],
        ],
      );
    }

    return Container(
      color: c.heroSurface,
      padding: EdgeInsetsDirectional.fromSTEB(
        LevelSpace.gutter,
        c.isDark ? 0 : 12,
        LevelSpace.gutter - 12,
        c.isDark ? 0 : 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    l.homeHeroTitle,
                    style: n.label.copyWith(color: c.heroInkMuted),
                  ),
                ),
              ),
              if (onInfo != null)
                LvIconButton(
                  key: const Key('heroInfo'),
                  icon: LvIcons.info,
                  iconSize: 20,
                  tooltip: l.homeHeroTitle,
                  color: c.heroInkMuted,
                  onPressed: onInfo,
                )
              else
                const SizedBox(height: 44),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Semantics(
              container: true,
              label: semantics,
              child: ExcludeSemantics(child: body),
            ),
          ),
        ],
      ),
    );
  }
}

class LvStat {
  const LvStat({required this.value, required this.label, this.unit});
  final String value, label;
  final String? unit;
}

/// Three columns, hairline separators, a hairline above and below; no card. Stacks above 1.35× text.
class LvStatStrip extends StatelessWidget {
  const LvStatStrip({required this.stats, super.key});
  final List<LvStat> stats;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final n = LevelNumerics.of(context);
    final stack = MediaQuery.textScalerOf(context).scale(10) > 13.5;
    Widget tile(LvStat s, {required bool first}) => Semantics(
      container: true,
      label: '${s.label}, ${s.value}${s.unit == null ? '' : ' ${s.unit}'}',
      child: ExcludeSemantics(
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            first || stack ? 0 : LevelSpace.s16,
            LevelSpace.s16,
            LevelSpace.s8,
            LevelSpace.s16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: s.value, style: n.score),
                      if (s.unit != null)
                        TextSpan(text: ' ${s.unit}', style: n.unit),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: LevelSpace.s4),
              Text(
                s.label,
                style: n.label.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: c.lineDefault)),
      ),
      child: stack
          ? LvListGroup(
              indent: 0,
              children: [
                for (var i = 0; i < stats.length; i++)
                  tile(stats[i], first: i == 0),
              ],
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < stats.length; i++) ...[
                    if (i > 0)
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        indent: 16,
                        endIndent: 16,
                        color: c.lineDefault,
                      ),
                    Expanded(child: tile(stats[i], first: i == 0)),
                  ],
                ],
              ),
            ),
    );
  }
}

class WeekDayValue {
  const WeekDayValue({
    required this.date,
    required this.value,
    required this.isToday,
    required this.isFuture,
  });
  final DateTime date;
  final double value;
  final bool isToday, isFuture;
}

enum WeekReferenceKind { par, average }

class WeekReference {
  const WeekReference(this.kind, this.value);
  final WeekReferenceKind kind;
  final double value;
}

/// The current calendar week (§5). Never colours days by success or failure; no streaks.
class LvWeekChart extends StatelessWidget {
  const LvWeekChart({
    required this.days,
    required this.semanticFor,
    this.reference,
    this.compact = false,
    this.showRest = true,
    super.key,
  });
  final List<WeekDayValue> days;
  final WeekReference? reference;
  final bool compact;

  /// False when steps can't be read (consent off): an unknown day is not a rest day.
  final bool showRest;

  /// Full value for a day, e.g. "Salı · 8.900 adım"; used for the tooltip and screen readers.
  final String Function(WeekDayValue d) semanticFor;

  static double niceMax(double v) {
    if (v <= 0) return 1;
    final p = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
    for (final m in const [1.0, 1.2, 1.5, 2.0, 2.5, 3.0, 4.0, 5.0, 6.0, 8.0]) {
      if (m * p >= v) return m * p;
    }
    return 10 * p;
  }

  @override
  Widget build(BuildContext context) {
    final weekMax = days.fold<double>(0, (m, d) => math.max(m, d.value));
    // D-075 Pist: lanes, not bars. Home (compact) shows a lane per day; Track shows seven lane cells.
    return LvLaneWeek(
      days: days,
      semanticFor: semanticFor,
      reference: reference,
      scale: niceMax(math.max(weekMax, (reference?.value ?? 0) * 1.25)),
      rows: compact,
      showRest: showRest,
    );
  }
}

/// One source row inside a card (§4.2 item 3). Never red for "not connected".
class LvSourceRow extends StatelessWidget {
  const LvSourceRow({
    required this.title,
    required this.status,
    required this.connected,
    required this.syncing,
    required this.onConnect,
    required this.onSync,
    super.key,
  });
  final String title, status;
  final bool connected, syncing;
  final VoidCallback onConnect, onSync;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final Widget trailing;
    if (syncing) {
      trailing = Semantics(
        label: l.loading,
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: c.brandPrimary,
              ),
            ),
          ),
        ),
      );
    } else if (connected) {
      trailing = LvButton.text(
        key: const Key('syncHealth'),
        label: l.sourceSyncNow,
        onPressed: onSync,
      );
    } else {
      trailing = LvButton.primary(
        key: const Key('readHealth'),
        compact: true,
        label: l.sourceConnect,
        onPressed: onConnect,
      );
    }
    final head = Row(
      crossAxisAlignment: leadAlign(context),
      children: [
        LvIconTile(icon: LvIcons.health, color: c.inkPrimary),
        const SizedBox(width: LevelSpace.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: t.bodyLarge!.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(status, style: t.bodySmall),
            ],
          ),
        ),
      ],
    );
    // AX5 (Brand A11Y sweep): beside the button the title had one letter per line. Above 1.35× the
    // button moves under the text.
    if (MediaQuery.textScalerOf(context).scale(1) > 1.35) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          head,
          const SizedBox(height: LevelSpace.s8),
          trailing,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: head),
        const SizedBox(width: LevelSpace.s8),
        trailing,
      ],
    );
  }
}

/// Activity row (§4.2 item 4): sport tile, sport title, source · time, value + unit.
class LvActivityRow extends StatelessWidget {
  const LvActivityRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.valueText,
    required this.valueNumber,
    this.merged = false,
    this.notSynced = false,
    this.tooOld = false,
    this.onTap,
    super.key,
  });
  final LvIconData icon;
  final String title, subtitle, valueText, valueNumber;
  final bool merged;

  /// D-073: a manual log kept on the phone after the server's daily limit (LvNotSyncedBadge under the subtitle).
  final bool notSynced;

  /// With [notSynced]: the entry is past the backdate window ("Couldn't add").
  final bool tooOld;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    final row = MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: LevelSpace.s12,
          ),
          child: Row(
            crossAxisAlignment: leadAlign(context),
            children: [
              LvIconTile(icon: icon),
              const SizedBox(width: LevelSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: t.bodyLarge!.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      children: [
                        Flexible(child: Text(subtitle, style: t.bodySmall)),
                        if (merged) ...[
                          const SizedBox(width: 4),
                          LvIcon(LvIcons.link, size: 14, color: c.inkSecondary),
                        ],
                      ],
                    ),
                    if (notSynced) LvNotSyncedBadge(tooOld: tooOld),
                  ],
                ),
              ),
              const SizedBox(width: LevelSpace.s8),
              // Pist: the split as a stadium-paint numeral with its unit underneath.
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    bidi(context, valueNumber),
                    maxLines: 1,
                    style: pistStyle(
                      LevelTypePist.rowValue,
                      color: c.inkPrimary,
                    ),
                  ),
                  if (valueText.replaceFirst(valueNumber, '').trim().isNotEmpty)
                    Text(
                      valueText.replaceFirst(valueNumber, '').trim(),
                      maxLines: 1,
                      style: t.bodySmall,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}

/// Profile identity header (§4.4 item 1). The avatar is not a crew colour.
class LvProfileHeader extends StatelessWidget {
  const LvProfileHeader({
    required this.initials,
    required this.name,
    required this.memberSince,
    this.onEdit,
    super.key,
  });
  final String name;
  final String? initials, memberSince;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final t = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: leadAlign(context),
      children: [
        ExcludeSemantics(
          child: Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            // Pist §4.2: a runner-dot avatar (runnerOther) with Big Shoulders 28 initials.
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: LevelPistColors.of(context).runnerOther,
            ),
            child: initials == null
                ? LvIcon(
                    LvIcons.person,
                    size: 34,
                    color: LevelPistColors.of(context).onRunnerOther,
                  )
                : Text(
                    initials!,
                    textScaler: TextScaler.noScaling,
                    style: pistStyle(
                      LevelTypePist.position,
                      color: LevelPistColors.of(context).onRunnerOther,
                    ).copyWith(fontSize: 28),
                  ),
          ),
        ),
        const SizedBox(width: LevelSpace.s16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: LvPageTitle(
                  name,
                  asTyped: [name],
                ), // a person's name: as typed
              ),
              if (memberSince != null)
                Text(
                  memberSince!,
                  style: t.bodyMedium!.copyWith(
                    fontSize: 15,
                    color: c.inkSecondary,
                  ),
                ),
            ],
          ),
        ),
        if (onEdit != null)
          LvIconButton(
            icon: LvIcons.edit,
            tooltip: l.profileEdit,
            onPressed: onEdit,
          ),
      ],
    );
  }
}

/// "Not synced" (D-073, Brand): neutral text.secondary with a small sync-off icon. Never error red, never
/// amber (amber is par-only).
class LvNotSyncedBadge extends StatelessWidget {
  const LvNotSyncedBadge({this.tooOld = false, super.key});

  /// "Couldn't add" (logTooOldBadge, error_outline) for an entry past the backdate window; same neutral style.
  final bool tooOld;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          LvIcon(
            tooOld ? LvIcons.errorOutline : LvIcons.syncOff,
            size: 14,
            color: c.inkSecondary,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              tooOld
                  ? AppLocalizations.of(context).logTooOldBadge
                  : AppLocalizations.of(context).logNotSyncedBadge,
              style: Theme.of(context).textTheme.bodySmall!
                  .copyWith(color: c.inkSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pist light mode is mono (§4 table): no ink block, lanes in ink at 12 %, "you" (the fill) in ink and the
/// finish line in #A87400. Dark keeps the hero tokens. Used by the Home lap and the par-step lap.
LevelColors pistHeroColors(BuildContext context) {
  final c = LevelColors.of(context);
  if (c.isDark) return c;
  final p = LevelPistColors.of(context);
  return c.copyWith(
    heroSurface: c.bg,
    heroInk: c.inkPrimary,
    heroInkMuted: c.inkSecondary,
    heroTrack: p.laneLine,
    heroFill: p.runnerYou,
    heroPar: p.finishLine,
  );
}

/// D-075 Pist: a top-down running lap (stadium shape). The lap starts and ends at the amber finish line
/// (par). The volt arc and runner show this week's progress. Animates on first build unless the user asked
/// for reduced motion.
class LvLapTrack extends StatelessWidget {
  const LvLapTrack({
    required this.fraction,
    required this.track,
    required this.fill,
    required this.par,
    required this.child,
    this.reveal = false,
    super.key,
  });
  final double fraction;
  final Color track, fill, par;
  final Widget child;

  /// Pist §4.3 lapTrace: the lane itself draws once from the finish line (used on the par step).
  final bool reveal;

  @override
  Widget build(BuildContext context) {
    final target = reveal ? 1.0 : fraction.clamp(0.0, 1.0);
    final still = MediaQuery.of(context).disableAnimations;
    return AspectRatio(
      aspectRatio: 1.75,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? target : 0, end: target),
        duration: still
            ? Duration.zero
            : Duration(milliseconds: reveal ? 1200 : 900),
        curve: Curves.easeOutCubic,
        builder: (context, v, inner) => CustomPaint(
          painter: _LapPainter(
            reveal ? 0 : v,
            track,
            fill,
            par,
            rtl: Directionality.of(context) == TextDirection.rtl,
            trackLength: reveal ? v : 1,
          ),
          child: inner,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _LapPainter extends CustomPainter {
  _LapPainter(
    this.f,
    this.track,
    this.fill,
    this.par, {
    this.rtl = false,
    this.trackLength = 1,
  });

  /// How much of the lane is drawn (1 = whole lap); below 1 only during the par-step reveal.
  final double trackLength;
  final double f;
  final Color track, fill, par;

  /// Pist RTL: laps mirror, so the runner heads the other way round.
  final bool rtl;

  static const _w = 14.0;

  Path _lap(Size s) {
    // Starts at the bottom centre and runs clockwise on screen (towards the left first, like a
    // counter-clockwise athletics lap seen from above is mirrored for reading direction).
    final r = (s.height - _w) / 2;
    final top = _w / 2, bottom = s.height - _w / 2;
    final left = _w / 2 + r, right = s.width - _w / 2 - r;
    final cx = s.width / 2;
    return Path()
      ..moveTo(cx, bottom)
      ..lineTo(right, bottom)
      ..arcToPoint(
        Offset(right, top),
        radius: Radius.circular(r),
        clockwise: false,
      )
      ..lineTo(left, top)
      ..arcToPoint(
        Offset(left, bottom),
        radius: Radius.circular(r),
        clockwise: false,
      )
      ..lineTo(cx, bottom);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final lap = _lap(size);
    final metric = lap.computeMetrics().first;
    final drawn = trackLength >= 1
        ? lap
        : metric.extractPath(0, metric.length * trackLength);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _w
      ..color = track;
    canvas.drawPath(drawn, base);
    // Inner lane line.
    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = track.withValues(alpha: track.a * 0.9);
    canvas.save();
    canvas.translate(_w * 1.6, _w * 1.6);
    canvas.scale(
      (size.width - _w * 3.2) / size.width,
      (size.height - _w * 3.2) / size.height,
    );
    canvas.drawPath(drawn, inner);
    canvas.restore();

    final len = metric.length * f;
    if (len > 0) {
      final arc = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _w
        ..strokeCap = StrokeCap.round
        ..color = fill;
      canvas.drawPath(metric.extractPath(0, len), arc);
      final pos = metric.getTangentForOffset(len)!.position;
      canvas.drawCircle(pos, _w * 0.75, Paint()..color = fill);
      canvas.drawCircle(
        pos,
        _w * 0.3,
        Paint()..color = const Color(0xFF0B0D0C),
      );
    }
    // The finish line (par): one amber tick across the track at the start/finish point.
    final start = metric.getTangentForOffset(0)!.position;
    final finish = Paint()
      ..color = par
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.square;
    canvas.drawLine(
      Offset(start.dx, start.dy - _w * 1.1),
      Offset(start.dx, start.dy + _w * 0.6),
      finish,
    );
  }

  @override
  bool shouldRepaint(_LapPainter old) =>
      old.f != f ||
      old.track != track ||
      old.fill != fill ||
      old.par != par ||
      old.rtl != rtl ||
      old.trackLength != trackLength;
}

/// Pist §4 AX5: the lap as a ring, shown above the numeral when text is too large to sit inside the lap.
/// Same rules as the lap: one amber finish line (par) at the start, a fill arc and the runner dot.
class LvLapRing extends StatelessWidget {
  const LvLapRing({
    required this.fraction,
    required this.track,
    required this.fill,
    required this.par,
    this.size = 120,
    super.key,
  });
  final double fraction, size;
  final Color track, fill, par;

  @override
  Widget build(BuildContext context) {
    final target = fraction.clamp(0.0, 1.0);
    final still = MediaQuery.of(context).disableAnimations;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: still ? target : 0, end: target),
          duration: still ? Duration.zero : const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) =>
              CustomPaint(painter: _RingPainter(v, track, fill, par, rtl)),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.f, this.track, this.fill, this.par, this.rtl);
  final double f;
  final Color track, fill, par;
  final bool rtl;

  static const _w = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final r = size.shortestSide / 2 - _w;
    final rect = Rect.fromCircle(center: centre, radius: r);
    canvas.drawCircle(
      centre,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _w
        ..color = track,
    );
    // Starts at the bottom like the lap and runs the same way round (mirrored in RTL).
    const start = math.pi / 2;
    final sweep = (rtl ? 1 : -1) * 2 * math.pi * f;
    if (f > 0) {
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _w
          ..strokeCap = StrokeCap.round
          ..color = fill,
      );
      final a = start + sweep;
      final pos = centre + Offset(math.cos(a), math.sin(a)) * r;
      canvas.drawCircle(pos, _w * 0.75, Paint()..color = fill);
      canvas.drawCircle(
        pos,
        _w * 0.3,
        Paint()..color = const Color(0xFF0B0D0C),
      );
    }
    final bottom = centre + Offset(0, r);
    canvas.drawLine(
      Offset(bottom.dx, bottom.dy - _w * 1.1),
      Offset(bottom.dx, bottom.dy + _w * 0.6),
      Paint()
        ..color = par
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.square,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.f != f ||
      old.track != track ||
      old.fill != fill ||
      old.par != par ||
      old.rtl != rtl;
}
