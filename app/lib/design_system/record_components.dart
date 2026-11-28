// D-076 / Brand GPS_RECORDING.md (DD-041): Pist components for live recording. No map tiles: the route is
// a lane drawn from the points with a local projection, north-up, never mirrored.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'level_theme.dart';

/// Numbers that change every second without jitter (Brand §2.1): Big Shoulders has no tabular figures, so
/// every digit sits in a box as wide as the widest digit. Other characters keep their own width.
class LvFixedDigits extends StatelessWidget {
  const LvFixedDigits(
    this.text, {
    required this.style,
    this.semanticsLabel,
    super.key,
  });
  final String text;
  final TextStyle style;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    double width(String s) => (TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout()).width;
    final digit = [for (var d = 0; d <= 9; d++) width('$d')].reduce(math.max);
    final isDigit = RegExp(r'\d');
    return Semantics(
      label: semanticsLabel ?? text,
      excludeSemantics: true,
      // Numbers are an LTR run in every locale (DD-032).
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            for (final ch in text.split(''))
              isDigit.hasMatch(ch)
                  ? SizedBox(
                      width: digit,
                      child: Text(
                        ch,
                        style: style,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : Text(ch, style: style),
          ],
        ),
      ),
    );
  }
}

/// A point of the drawn route (degrees).
typedef LatLon = ({double lat, double lon});

/// Brand §2.2: the route as a lane. 7 pt volt stroke between two 1 pt lane lines; pauses and GPS gaps are 1 pt
/// dashed connectors; start = 10 pt ink dot; you = 14 pt volt runner dot with a 3 pt bg ring (live only).
/// Equirectangular projection fitted with 16 pt padding, north-up, never mirrored. Decorative for screen
/// readers.
class LvRouteLane extends StatelessWidget {
  const LvRouteLane({
    required this.segments,
    this.runner = true,
    this.height = 180,
    super.key,
  });
  final List<List<LatLon>> segments;
  final bool runner;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final p = LevelPistColors.of(context);
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        // Geography is not text: the drawing never mirrors in RTL.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: CustomPaint(
            painter: _RoutePainter(
              segments: segments,
              runner: runner,
              lane: p.laneLine,
              fill: p.laneFillYou,
              dashed: p.dashed,
              bg: c.bg,
              start: c.inkPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({
    required this.segments,
    required this.runner,
    required this.lane,
    required this.fill,
    required this.dashed,
    required this.bg,
    required this.start,
  });
  final List<List<LatLon>> segments;
  final bool runner;
  final Color lane, fill, dashed, bg, start;

  @override
  void paint(Canvas canvas, Size size) {
    final all = [for (final s in segments) ...s];
    if (all.isEmpty) return;
    var minLat = all.first.lat, maxLat = minLat;
    var minLon = all.first.lon, maxLon = minLon;
    for (final q in all) {
      minLat = math.min(minLat, q.lat);
      maxLat = math.max(maxLat, q.lat);
      minLon = math.min(minLon, q.lon);
      maxLon = math.max(maxLon, q.lon);
    }
    final k = math.cos((minLat + maxLat) / 2 * math.pi / 180);
    final w = math.max((maxLon - minLon) * k, 1e-6);
    final h = math.max(maxLat - minLat, 1e-6);
    const pad = 16.0;
    final scale = math.min(
      (size.width - 2 * pad) / w,
      (size.height - 2 * pad) / h,
    );
    final ox = (size.width - w * scale) / 2, oy = (size.height - h * scale) / 2;
    Offset at(LatLon q) => Offset(
      ox + (q.lon - minLon) * k * scale,
      oy + (maxLat - q.lat) * scale,
    );

    Paint stroke(Color col, double width) => Paint()
      ..color = col
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Dashed connectors between segments (pauses, GPS gaps).
    for (var i = 1; i < segments.length; i++) {
      if (segments[i - 1].isEmpty || segments[i].isEmpty) continue;
      final a = at(segments[i - 1].last), b = at(segments[i].first);
      final len = (b - a).distance;
      final dir = len == 0 ? Offset.zero : (b - a) / len;
      for (var t = 0.0; t < len; t += 6) {
        canvas.drawLine(
          a + dir * t,
          a + dir * math.min(t + 3, len),
          stroke(dashed, 1),
        );
      }
    }
    for (final s in segments) {
      if (s.isEmpty) continue;
      final path = Path()..moveTo(at(s.first).dx, at(s.first).dy);
      for (final q in s.skip(1)) {
        path.lineTo(at(q).dx, at(q).dy);
      }
      // The lane: edge lines at ±7 pt (a wide line under a slightly narrower bg line), then the volt fill.
      canvas.drawPath(path, stroke(lane, 16));
      canvas.drawPath(path, stroke(bg, 14));
      canvas.drawPath(path, stroke(fill, 7));
    }
    canvas.drawCircle(at(all.first), 5, Paint()..color = start);
    if (runner) {
      canvas.drawCircle(at(all.last), 10, Paint()..color = bg);
      canvas.drawCircle(at(all.last), 7, Paint()..color = fill);
    } else {
      canvas.drawCircle(at(all.last), 5, Paint()..color = start);
    }
  }

  @override
  bool shouldRepaint(_RoutePainter old) => true;
}

/// Brand §2.4 Finish: a 64 pt circle; hold 1.2 s while an ink ring fills (never volt), one medium haptic on
/// completion, releasing early cancels. With VoiceOver, Switch Control or Full Keyboard Access (accessible
/// navigation) a single activation calls [onAssistiveActivate] (a confirm dialog) instead: holds are not
/// accessible gestures.
class LvHoldButton extends StatefulWidget {
  const LvHoldButton({
    required this.label,
    required this.hint,
    required this.onComplete,
    required this.onAssistiveActivate,
    super.key,
  });
  final String label, hint;
  final VoidCallback onComplete, onAssistiveActivate;

  @override
  State<LvHoldButton> createState() => _LvHoldButtonState();
}

class _LvHoldButtonState extends State<LvHoldButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..addStatusListener(_done);
  bool _hinted = false;

  void _done(AnimationStatus s) {
    if (s == AnimationStatus.completed) {
      HapticFeedback.mediumImpact();
      widget.onComplete();
      _c.reset();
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
    final assistive = MediaQuery.of(context).accessibleNavigation;
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: widget.label,
      onTap: widget.onAssistiveActivate,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: assistive
            ? widget.onAssistiveActivate
            : () => setState(() => _hinted = true),
        onLongPressStart: assistive ? null : (_) => _c.forward(from: 0),
        onLongPressEnd: assistive
            ? null
            : (_) {
                if (_c.status != AnimationStatus.completed) _c.reset();
              },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 64,
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => CustomPaint(
                  painter: _RingPainter(_c.value, c.inkPrimary, c.lineStrong),
                  child: Center(
                    child: Text(
                      widget.label,
                      textScaler: TextScaler.noScaling,
                      style: t.labelLarge!.copyWith(color: c.inkPrimary),
                    ),
                  ),
                ),
              ),
            ),
            if (_hinted && !assistive)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(widget.hint, style: t.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.ink, this.track);
  final double v;
  final Color ink, track;
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    canvas.drawOval(
      r,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    if (v > 0) {
      canvas.drawArc(
        r,
        -math.pi / 2,
        2 * math.pi * v,
        false,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.v != v;
}

/// Brand §1 GPS status: 3 bars in ink (never volt). [bars] 0–3; animates while [searching] unless Reduce
/// Motion.
class LvSignalBars extends StatefulWidget {
  const LvSignalBars({required this.bars, this.searching = false, super.key});
  final int bars;
  final bool searching;
  @override
  State<LvSignalBars> createState() => _LvSignalBarsState();
}

class _LvSignalBarsState extends State<LvSignalBars> {
  Timer? _t;
  int _phase = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restart();
  }

  @override
  void didUpdateWidget(LvSignalBars old) {
    super.didUpdateWidget(old);
    if (old.searching != widget.searching) _restart();
  }

  void _restart() {
    _t?.cancel();
    _t = null;
    if (widget.searching && !MediaQuery.of(context).disableAnimations) {
      _t = Timer.periodic(
        const Duration(milliseconds: 400),
        (_) => setState(() => _phase = (_phase + 1) % 4),
      );
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = LevelColors.of(context);
    final lit = widget.searching ? _phase : widget.bars;
    return ExcludeSemantics(
      child: SizedBox(
        width: 18,
        height: 14,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < 3; i++)
              SizedBox(
                width: 4,
                height: 5.0 + i * 4.5,
                child: ColoredBox(color: i < lit ? c.inkPrimary : c.lineStrong),
              ),
          ],
        ),
      ),
    );
  }
}
