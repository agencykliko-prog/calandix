import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Intensité d'une célébration.
enum Burst {
  /// Gerbe plus franche, toujours depuis le doigt : une réservation, un
  /// contrat signé.
  cheer,

  /// Deux canons à confettis depuis le bas de l'écran : un paiement, un
  /// événement créé, une formule activée.
  party,
}

@immutable
class CelebrationShot {
  const CelebrationShot(this.burst, this.id);
  final Burst burst;
  final int id;
}

class CelebrationNotifier extends Notifier<CelebrationShot?> {
  int _n = 0;

  @override
  CelebrationShot? build() => null;

  /// Lance des confettis. Sans [CelebrationHost] à l'écran (tests), rien
  /// ne s'affiche et rien ne casse.
  void fire(Burst burst) => state = CelebrationShot(burst, ++_n);
}

final celebrationProvider =
    NotifierProvider<CelebrationNotifier, CelebrationShot?>(
      CelebrationNotifier.new,
    );

/// Couleurs du logo, plus le vert lagon et un rose poudré.
const _palette = [
  Color(0xFFE5A219),
  Color(0xFFE6484E),
  Color(0xFF6245EA),
  Color(0xFF3CCFA3),
  Color(0xFFFF8FC8),
];

enum _Shape { ribbon, dot, star }

class _Particle {
  _Particle({
    required this.pos,
    required this.vel,
    required this.color,
    required this.shape,
    required this.size,
    required this.spin,
    required this.life,
    required this.phase,
  });

  Offset pos;
  Offset vel;
  final Color color;
  final _Shape shape;
  final double size;
  final double spin;
  final double life;
  final double phase;
  double angle = 0;
  double age = 0;
}

class _Volley {
  _Volley(this.particles, this.gravity, this.drag);
  final List<_Particle> particles;
  final double gravity;
  final double drag;
  bool get done => particles.every((p) => p.age >= p.life);
}

/// Pose les confettis au-dessus de toute l'app. Retient l'endroit du
/// dernier toucher pour que la gerbe parte du doigt.
class CelebrationHost extends ConsumerStatefulWidget {
  const CelebrationHost({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<CelebrationHost> createState() => _CelebrationHostState();
}

class _CelebrationHostState extends ConsumerState<CelebrationHost>
    with SingleTickerProviderStateMixin {
  final _rnd = math.Random();
  final _volleys = <_Volley>[];
  final _repaint = ValueNotifier<int>(0);
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  Offset? _tap;

  @override
  void dispose() {
    _ticker.dispose();
    _repaint.dispose();
    super.dispose();
  }

  void _tick(Duration elapsed) {
    // Le temps réel fait vieillir les confettis ; la physique avance par
    // petits pas pour rester stable même si des images sautent.
    var remaining = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    var steps = 0;
    while (remaining > 0) {
      final dt = steps < 60 ? math.min(remaining, 1 / 60) : remaining;
      remaining -= dt;
      steps++;
      _step(dt, physics: steps <= 60);
    }
    _volleys.removeWhere((v) => v.done);
    _repaint.value++;
    if (_volleys.isEmpty) {
      _ticker.stop();
      _last = Duration.zero;
    }
  }

  void _step(double dt, {required bool physics}) {
    for (final v in _volleys) {
      final damp = math.exp(-v.drag * dt);
      for (final p in v.particles) {
        if (p.age >= p.life) continue;
        p.age += dt;
        if (!physics) continue;
        p.vel = Offset(p.vel.dx * damp, p.vel.dy * damp + v.gravity * dt);
        // Léger flottement latéral : les rubans « planent » en retombant.
        final sway = math.sin(p.age * 9 + p.phase) * 40 * dt;
        p.pos += p.vel * dt + Offset(sway, 0);
        p.angle += p.spin * dt;
      }
    }
  }

  _Particle _particle(Offset from, double angle, double speed, double life) {
    final shape = _Shape.values[_rnd.nextInt(_Shape.values.length)];
    return _Particle(
      pos: from,
      vel: Offset(math.cos(angle), math.sin(angle)) * speed,
      color: _palette[_rnd.nextInt(_palette.length)],
      shape: shape,
      size: shape == _Shape.ribbon
          ? 7 + _rnd.nextDouble() * 5
          : 4 + _rnd.nextDouble() * 4,
      spin: (_rnd.nextDouble() * 2 - 1) * 14,
      life: life * (0.8 + _rnd.nextDouble() * 0.4),
      phase: _rnd.nextDouble() * math.pi * 2,
    );
  }

  double _spread(double center, double half) =>
      center + (_rnd.nextDouble() * 2 - 1) * half;

  void _launch(Burst burst) {
    if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
    final size = MediaQuery.sizeOf(context);
    final from = _tap ?? Offset(size.width / 2, size.height * 0.6);
    const up = -math.pi / 2;
    final particles = <_Particle>[];
    switch (burst) {
      case Burst.cheer:
        for (var i = 0; i < 42; i++) {
          particles.add(
            _particle(
              from,
              _spread(up, 1.3),
              380 + _rnd.nextDouble() * 420,
              1.3,
            ),
          );
        }
        _volleys.add(_Volley(particles, 1000, 1.9));
      case Burst.party:
        final h = size.height;
        final reach = math.sqrt(h) * 46;
        for (var i = 0; i < 70; i++) {
          particles
            ..add(
              _particle(
                Offset(-10, h + 10),
                _spread(-math.pi / 3, 0.32),
                reach * (0.75 + _rnd.nextDouble() * 0.5),
                2.2,
              ),
            )
            ..add(
              _particle(
                Offset(size.width + 10, h + 10),
                _spread(-2 * math.pi / 3, 0.32),
                reach * (0.75 + _rnd.nextDouble() * 0.5),
                2.2,
              ),
            );
        }
        _volleys.add(_Volley(particles, 1150, 1.5));
    }
    if (!_ticker.isActive) _ticker.start();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(celebrationProvider, (_, shot) {
      if (shot != null) _launch(shot.burst);
    });
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) => _tap = e.position,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _ConfettiPainter(_volleys, _repaint)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.volleys, Listenable repaint) : super(repaint: repaint);
  final List<_Volley> volleys;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final v in volleys) {
      for (final p in v.particles) {
        if (p.age >= p.life) continue;
        // Plein éclat, puis fondu sur le dernier tiers de vie.
        final t = p.age / p.life;
        final alpha = t < 0.65 ? 1.0 : (1 - (t - 0.65) / 0.35);
        paint.color = p.color.withValues(alpha: alpha.clamp(0.0, 1.0));
        canvas
          ..save()
          ..translate(p.pos.dx, p.pos.dy)
          ..rotate(p.angle);
        switch (p.shape) {
          case _Shape.ribbon:
            // Le ruban tourne sur lui-même : sa hauteur apparente oscille.
            final flip = math.cos(p.age * 12 + p.phase).abs() * 0.8 + 0.2;
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(
                  center: Offset.zero,
                  width: p.size,
                  height: p.size * 0.45 * flip,
                ),
                const Radius.circular(1.5),
              ),
              paint,
            );
          case _Shape.dot:
            canvas.drawCircle(Offset.zero, p.size / 2, paint);
          case _Shape.star:
            final r = p.size * 0.75;
            final path = Path()
              ..moveTo(0, -r)
              ..quadraticBezierTo(0, 0, r, 0)
              ..quadraticBezierTo(0, 0, 0, r)
              ..quadraticBezierTo(0, 0, -r, 0)
              ..quadraticBezierTo(0, 0, 0, -r)
              ..close();
            canvas.drawPath(path, paint);
        }
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => false;
}
