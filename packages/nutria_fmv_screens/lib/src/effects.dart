// The moving effects of answer screens: a vignette's beat, a glitch, and
// answers that breathe or wiggle. Each runs on its own clock, and only while
// shown (the designer's still stage draws them at rest).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';

/// Builds [builder] every frame with the seconds since it appeared.
class EffectClock extends StatefulWidget {
  const EffectClock({super.key, required this.builder, this.child});

  final Widget Function(BuildContext context, double seconds, Widget? child)
  builder;
  final Widget? child;

  @override
  State<EffectClock> createState() => _EffectClockState();
}

class _EffectClockState extends State<EffectClock>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  double _seconds = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(
      (elapsed) => setState(
        () =>
            _seconds = elapsed.inMicroseconds / Duration.microsecondsPerSecond,
      ),
    )..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _seconds, widget.child);
}

/// Where in its beat [effect] is at [seconds]: 0 to 1.
double _phase(FmvEffect effect, double seconds) =>
    (seconds * effect.beatsPerMinute / 60) % 1;

/// The vignette: dark edges, [visibility] of its full strength. With a
/// throb (and [animate]), they beat like a heart: a quick swell, a slow
/// ebb.
class VignetteEffect extends StatelessWidget {
  const VignetteEffect({
    super.key,
    required this.effect,
    required this.visibility,
    required this.animate,
  });

  final FmvEffect effect;
  final double visibility;
  final bool animate;

  Widget _draw(double beat) {
    // beat: 0 at rest, 1 at the top of a beat.
    final swell = effect.throb * (beat - 0.5);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          radius: 0.9 - 0.2 * effect.throb * beat,
          colors: [
            const Color(0x00000000),
            Color.fromRGBO(
              0,
              0,
              0,
              (1.5 * effect.amount * visibility * (1 + swell)).clamp(0.0, 1.0),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!animate || effect.throb <= 0) return _draw(0.5);
    return EffectClock(
      builder: (context, seconds, _) =>
          _draw(math.exp(-6 * _phase(effect, seconds))),
    );
  }
}

/// Makes [child] breathe: a slow growing and shrinking, one breath a beat.
class BreatheEffect extends StatelessWidget {
  const BreatheEffect({super.key, required this.effect, required this.child});

  final FmvEffect effect;
  final Widget child;

  @override
  Widget build(BuildContext context) => EffectClock(
    child: child,
    builder: (context, seconds, child) => Transform.scale(
      scale:
          1 +
          0.03 *
              effect.amount *
              (0.5 - 0.5 * math.cos(2 * math.pi * _phase(effect, seconds))),
      child: child,
    ),
  );
}

/// Makes [child] (answer [seed]) drift around its place on a path of its
/// own: two slow waves on each axis, a few percent of the screen's height
/// [screenHeight] at most.
class WiggleEffect extends StatelessWidget {
  const WiggleEffect({
    super.key,
    required this.effect,
    required this.seed,
    required this.screenHeight,
    required this.child,
  });

  final FmvEffect effect;
  final int seed;
  final double screenHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final random = math.Random(seed * 7919 + 17);
    // Each wave a little faster or slower than the beat, out of step.
    final waves = [
      for (var i = 0; i < 4; i++)
        (
          speed: 0.6 + random.nextDouble() * 0.8,
          phase: random.nextDouble() * 2 * math.pi,
        ),
    ];
    final reach = 0.02 * screenHeight * effect.amount;
    final hz = effect.beatsPerMinute / 60;
    double wave(int i, double t) =>
        math.sin(2 * math.pi * hz * waves[i].speed * t + waves[i].phase);
    return EffectClock(
      child: child,
      builder: (context, t, child) => Transform.translate(
        offset: Offset(
          reach * (0.65 * wave(0, t) + 0.35 * wave(1, t)),
          reach * (0.65 * wave(2, t) + 0.35 * wave(3, t)),
        ),
        child: child,
      ),
    );
  }
}

/// Now and then, a short burst of bands of what's behind shifted sideways,
/// with a faint color fringe. Nothing is drawn between bursts; the more
/// [amount], the more often, the longer and the further.
class GlitchEffect extends StatefulWidget {
  const GlitchEffect({super.key, required this.amount});

  final double amount;

  @override
  State<GlitchEffect> createState() => _GlitchEffectState();
}

typedef _Band = ({double top, double height, double shift, bool cyan});

class _GlitchEffectState extends State<GlitchEffect>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _random = math.Random();
  double _nextBurst = 0.6;
  double _burstEnd = 0;
  double _nextShuffle = 0;
  List<_Band> _bands = const [];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _tick(Duration elapsed) {
    final t = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    final a = widget.amount.clamp(0.05, 1.0);
    if (_bands.isNotEmpty && t >= _burstEnd) {
      setState(() => _bands = const []);
      // Every few seconds: up to 4 at low amounts, about 1 at full.
      _nextBurst = t + (4.5 - 3.5 * a) * (0.5 + _random.nextDouble());
      return;
    }
    if (_bands.isEmpty && t >= _nextBurst) {
      _burstEnd = t + 0.08 + 0.2 * a * _random.nextDouble();
      _nextShuffle = t;
    }
    if (t < _burstEnd && t >= _nextShuffle) {
      _nextShuffle = t + 0.04;
      setState(
        () => _bands = [
          for (var i = 0; i < 2 + _random.nextInt(4); i++)
            (
              top: _random.nextDouble(),
              height: 0.015 + 0.07 * _random.nextDouble(),
              shift:
                  (_random.nextBool() ? 1 : -1) *
                  (0.005 + 0.05 * a * _random.nextDouble()),
              cyan: _random.nextBool(),
            ),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_bands.isEmpty) return const SizedBox.expand();
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return Stack(
          children: [
            for (final band in _bands)
              Positioned(
                left: 0,
                right: 0,
                top: band.top * size.height,
                height: band.height * size.height,
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.matrix(
                      Matrix4.translationValues(
                        band.shift * size.width,
                        0,
                        0,
                      ).storage,
                    ),
                    child: ColoredBox(
                      color: band.cyan
                          ? const Color(0x1A00FFFF)
                          : const Color(0x1AFF00FF),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
