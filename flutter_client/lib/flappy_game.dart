import 'dart:math';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/material.dart';

class FlappyGame extends FlameGame with TapDetector {
  double birdY = 300;
  double velocity = 0;

  final double gravity = 900;
  final double jumpForce = -300;

  //pipe
  double pipeX = 400;
  double pipeGap = 180;
  double pipeHeight = 200;

  int score = 0;
  bool gameover = false;

  @override
  void update(double dt) {
    super.update(dt);
    if (gameover) return;

    //bird physics
    velocity += gravity * dt;
    birdY += velocity * dt;

    //pipe movement
    pipeX -= 200 * dt;
    if (pipeX < -80) {
      pipeX = size.x;
      pipeHeight = Random().nextDouble() * 300 + 50;
      score++;
    }

    //collision detection
    if (birdY < 0 || birdY > size.y - 40) {
      gameover = true;
    }

    if (pipeX < 80 && pipeX + 80 > 80) {
      if (birdY < pipeHeight || birdY + 40 > pipeHeight + pipeGap) {
        gameover = true;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // =============================
    // BACKGROUND (TEMBOK DOJO)
    // =============================

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()..color = Colors.grey.shade900,
    );

    final brickPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..strokeWidth = 2;

    for (double y = 0; y < size.y; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.x, y), brickPaint);
    }

    for (double x = 0; x < size.x; x += 60) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.y), brickPaint);
    }

    // =============================
    // NINJA (PLAYER)
    // =============================

    // badan
    canvas.drawRect(
      Rect.fromLTWH(50, birdY + 15, 25, 25),
      Paint()..color = Colors.black,
    );

    // kepala
    canvas.drawCircle(
      Offset(62, birdY + 10),
      10,
      Paint()..color = Colors.black,
    );

    // ikat kepala merah
    canvas.drawRect(
      Rect.fromLTWH(52, birdY + 5, 20, 4),
      Paint()..color = Colors.red,
    );

    // mata ninja
    canvas.drawRect(
      Rect.fromLTWH(57, birdY + 8, 10, 3),
      Paint()..color = Colors.white,
    );

    // pedang kecil di punggung
    canvas.drawLine(
      Offset(50, birdY + 20),
      Offset(40, birdY + 5),
      Paint()
        ..color = Colors.grey.shade400
        ..strokeWidth = 4,
    );

    // =============================
    // PIPE (PEDANG BESAR ⚔️)
    // =============================

    final bladePaint = Paint()..color = Colors.grey.shade300;
    final handlePaint = Paint()..color = Colors.brown;

    // pedang atas (blade)
    canvas.drawRect(
      Rect.fromLTWH(pipeX + 30, 0, 20, pipeHeight),
      bladePaint,
    );

    // gagang atas
    canvas.drawRect(
      Rect.fromLTWH(pipeX + 25, pipeHeight - 20, 30, 20),
      handlePaint,
    );

    // pedang bawah (blade)
    canvas.drawRect(
      Rect.fromLTWH(pipeX + 30, pipeHeight + pipeGap, 20, size.y),
      bladePaint,
    );

    // gagang bawah
    canvas.drawRect(
      Rect.fromLTWH(pipeX + 25, pipeHeight + pipeGap, 30, 20),
      handlePaint,
    );

    // =============================
    // SCORE
    // =============================

    drawText(canvas, 'Score: $score', 10, 10);

    if (gameover) {
      drawText(canvas, 'NINJA TERKENA PEDANG!', size.x / 2 - 200, size.y / 2);
      drawText(canvas, 'Tap untuk latihan lagi 🥷', size.x / 2 - 180,
          size.y / 2 + 50);
    }
  }

  @override
  void onTapDown(TapDownInfo info) {
    super.onTapDown(info);
    if (gameover) {
      resetGame();
    } else {
      velocity = jumpForce;
    }
  }

  void resetGame() {
    gameover = false;
    birdY = 300;
    velocity = 0;
    pipeX = 400;
    pipeHeight = 200;
    score = 0;
  }

  void drawText(Canvas canvas, String text, double x, double y) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.white,
          fontSize: 40,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(x, y));
  }
}
