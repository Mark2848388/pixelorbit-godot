import 'dart:math' as math;
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

void main() => runApp(const PixelOrbitApp());

class PixelOrbitApp extends StatelessWidget {
  const PixelOrbitApp({super.key});

  @override
  Widget build(BuildContext context) {
    final game = OrbitGame();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: Scaffold(
        body: Stack(
          children: [
            GameWidget(game: game),
            Positioned(
              left: 18,
              bottom: 22,
              child: _Joystick(onMove: (v) => game.moveInput = v),
            ),
            Positioned(
              right: 24,
              bottom: 35,
              child: Column(
                children: [
                  _ActionButton(
                    label: 'AUTO',
                    onTap: () => game.autoFire = !game.autoFire,
                  ),
                  const SizedBox(height: 12),
                  _ActionButton(
                    label: 'FIRE',
                    onTap: () => game.manualFire = true,
                    onRelease: () => game.manualFire = false,
                  ),
                ],
              ),
            ),
            Positioned(
              top: 24,
              left: 20,
              child: ValueListenableBuilder<int>(
                valueListenable: game.credits,
                builder: (_, value, __) => _Hud(credits: value),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud({required this.credits});
  final int credits;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0xCC08111F),
      border: Border.all(color: const Color(0xFF31506C)),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text('PIXEL ORBIT  •  $credits CR', style: const TextStyle(
      color: Color(0xFFB9E8FF), fontWeight: FontWeight.w700, letterSpacing: 1.1)),
  );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.onTap, this.onRelease});
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onRelease;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onRelease == null ? onTap : null,
    onTapDown: onRelease == null ? null : (_) => onTap(),
    onTapUp: onRelease == null ? null : (_) => onRelease!(),
    onTapCancel: onRelease,
    child: Container(
      width: 70, height: 54, alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xDD10243A),
        border: Border.all(color: const Color(0xFF54C8F5), width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label, style: const TextStyle(
        color: Color(0xFFE0F8FF), fontWeight: FontWeight.bold, letterSpacing: 1)),
    ),
  );
}

class _Joystick extends StatefulWidget {
  const _Joystick({required this.onMove});
  final ValueChanged<Offset> onMove;

  @override
  State<_Joystick> createState() => _JoystickState();
}

class _JoystickState extends State<_Joystick> {
  Offset knob = Offset.zero;
  void update(Offset local) {
    final delta = local - const Offset(62, 62);
    final limited = delta.distance > 38 ? delta / delta.distance * 38 : delta;
    setState(() => knob = limited);
    widget.onMove(Offset(limited.dx / 38, limited.dy / 38));
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onPanDown: (d) => update(d.localPosition),
    onPanUpdate: (d) => update(d.localPosition),
    onPanEnd: (_) { setState(() => knob = Offset.zero); widget.onMove(Offset.zero); },
    child: SizedBox(
      width: 124, height: 124,
      child: CustomPaint(painter: _JoystickPainter(knob)),
    ),
  );
}

class _JoystickPainter extends CustomPainter {
  _JoystickPainter(this.knob);
  final Offset knob;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    canvas.drawCircle(center, 58, Paint()..color = const Color(0x88314D68));
    canvas.drawCircle(center, 58, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0xFF5C9DBD));
    canvas.drawCircle(center + knob, 20, Paint()..color = const Color(0xFF9ADCF4));
    canvas.drawCircle(center + knob, 20, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = Colors.white);
  }
  @override
  bool shouldRepaint(covariant _JoystickPainter oldDelegate) => oldDelegate.knob != knob;
}

class OrbitGame extends FlameGame {
  Offset moveInput = Offset.zero;
  bool autoFire = true;
  bool manualFire = false;
  final ValueNotifier<int> credits = ValueNotifier<int>(0);
  final List<Offset> enemies = [];
  final List<_Shot> shots = [];
  Offset player = Offset.zero;
  double fireClock = 0;
  double spawnClock = 0;
  double elapsed = 0;
  final math.Random random = math.Random(19);

  @override
  Color backgroundColor() => const Color(0xFF050B16);

  @override
  Future<void> onLoad() async {
    player = Offset(size.x / 2, size.y / 2);
    for (var i = 0; i < 7; i++) {
      enemies.add(Offset(random.nextDouble() * size.x, random.nextDouble() * size.y));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    elapsed += dt;
    player += moveInput * (190 * dt);
    player = Offset(player.dx.clamp(20.0, size.x - 20.0).toDouble(), player.dy.clamp(20.0, size.y - 20.0).toDouble());
    spawnClock += dt;
    if (spawnClock > 2.8 && enemies.length < 14) {
      spawnClock = 0;
      final a = random.nextDouble() * math.pi * 2;
      enemies.add(player + Offset(math.cos(a), math.sin(a)) * 330);
    }
    fireClock += dt;
    if ((autoFire || manualFire) && fireClock > 0.24 && enemies.isNotEmpty) {
      fireClock = 0;
      var target = enemies.first;
      for (final e in enemies) {
        if ((e - player).distance < (target - player).distance) target = e;
      }
      final d = target - player;
      final distance = math.max(d.distance, 0.001).toDouble();
      shots.add(_Shot(player, d / distance * 440));
    }
    // Move enemies first, then resolve projectiles by index. This avoids
    // modifying the shots list while it is being iterated.
    for (var i = 0; i < enemies.length; i++) {
      final d = player - enemies[i];
      if (d.distance > 1) {
        enemies[i] += d / d.distance * 35 * dt;
      }
    }

    for (var shotIndex = shots.length - 1; shotIndex >= 0; shotIndex--) {
      final shot = shots[shotIndex];
      shot.position += shot.velocity * dt;
      var hit = false;

      for (var enemyIndex = enemies.length - 1; enemyIndex >= 0; enemyIndex--) {
        if ((enemies[enemyIndex] - shot.position).distance < 17) {
          enemies.removeAt(enemyIndex);
          credits.value += 5;
          hit = true;
          break;
        }
      }

      if (hit || (shot.position - player).distance > 900) {
        shots.removeAt(shotIndex);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final grid = Paint()..color = const Color(0xFF10243A)..strokeWidth = 1;
    for (double x = 0; x < size.x; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.y), grid);
    }
    for (double y = 0; y < size.y; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.x, y), grid);
    }
    for (var i = 0; i < 90; i++) {
      final x = (i * 97.0 + 31) % size.x;
      final y = (i * 53.0 + 17) % size.y;
      canvas.drawRect(Rect.fromLTWH(x, y, 2, 2), Paint()..color = const Color(0xFF7898B8).withOpacity(0.55));
    }
    for (final enemy in enemies) {
      final p = Paint()..color = const Color(0xFFFF657A);
      canvas.drawRect(Rect.fromCenter(center: enemy, width: 19, height: 19), p);
      canvas.drawRect(Rect.fromCenter(center: enemy, width: 7, height: 7), Paint()..color = const Color(0xFFFFD1D8));
    }
    for (final shot in shots) {
      canvas.drawRect(Rect.fromCenter(center: shot.position, width: 5, height: 11),
        Paint()..color = const Color(0xFF75E8FF));
    }
    final ship = Path()
      ..moveTo(player.dx, player.dy - 17)
      ..lineTo(player.dx + 12, player.dy + 12)
      ..lineTo(player.dx, player.dy + 7)
      ..lineTo(player.dx - 12, player.dy + 12)
      ..close();
    canvas.drawPath(ship, Paint()..color = const Color(0xFF9CEBFF));
    canvas.drawPath(ship, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = Colors.white);
  }
}

class _Shot {
  _Shot(this.position, this.velocity);
  Offset position;
  final Offset velocity;
}
