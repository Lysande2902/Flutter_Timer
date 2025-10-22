import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_timer/timer/bloc/timer_bloc.dart';

class Background extends StatefulWidget {
  const Background({Key? key}) : super(key: key);

  @override
  _BackgroundState createState() => _BackgroundState();
}

class _BackgroundState extends State<Background>
    with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF172A4D);
    return BlocBuilder<TimerBloc, TimerState>(
      buildWhen: (prev, state) => prev.runtimeType != state.runtimeType,
      builder: (context, state) {
        if (state is TimerRunInProgress) {
          _controller.duration = const Duration(seconds: 2);
          if (!_controller.isAnimating) _controller.repeat();
        } else {
          _controller.duration = const Duration(seconds: 4);
        }
        return AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.5],
              colors: [color.withOpacity(0.5), color],
            ),
          ),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: WavePainter(
                    animationValue: _controller.value, color: color),
              );
            },
          ),
        );
      },
    );
  }
}

class WavePainter extends CustomPainter {
  WavePainter({required this.animationValue, required this.color});
  final Color color;
  final double animationValue;

  @override
  void paint(Canvas canvas, Size size) {
    // Dibuja la primera ola (la más lejana y lenta)
    _drawWave(
      canvas: canvas,
      size: size,
      paint: Paint()..color = color.withOpacity(0.2),
      animationValue: animationValue,
      offset: 0,
      waveHeightMultiplier: 1.0,
    );

    // Dibuja la segunda ola (intermedia)
    _drawWave(
      canvas: canvas,
      size: size,
      paint: Paint()..color = color.withOpacity(0.35),
      animationValue: animationValue,
      offset: pi, // Desfase para que no se superponga exactamente
      waveHeightMultiplier: 1.2, // Un poco más alta
    );

    // Dibuja la tercera ola (la más cercana y rápida)
    _drawWave(
      canvas: canvas,
      size: size,
      paint: Paint()..color = color.withOpacity(0.5),
      animationValue: animationValue * 1.2, // Se mueve un 20% más rápido
      offset: pi / 2,
      waveHeightMultiplier: 1.4, // La más alta
    );
  }

  void _drawWave({
    required Canvas canvas,
    required Size size,
    required Paint paint,
    required double animationValue,
    double offset = 0,
    double waveHeightMultiplier = 1.0,
  }) {
    final waveHeight = size.height * 0.05 * waveHeightMultiplier;
    final waveWidth = size.width;
    final waveLength = waveWidth / 1.5;

    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.25); // Sube las olas
    for (var i = 0.0; i < waveWidth; i++) {
      path.lineTo(i,
          size.height * 0.25 + sin((i / waveLength) + (animationValue * 2 * pi) + offset) * waveHeight); // Sube las olas
    }
    path.lineTo(waveWidth, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant WavePainter oldDelegate) {
    return animationValue != oldDelegate.animationValue;
  }
}