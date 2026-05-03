import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class HappyNewYear extends StatefulWidget {
  const HappyNewYear({super.key});

  @override
  State<HappyNewYear> createState() => _HappyNewYearState();
}

class _HappyNewYearState extends State<HappyNewYear>
    with TickerProviderStateMixin {
  late final Animation<double> _animation;
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    double blurRadius = size.shortestSide / 90;

    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: .4,
              child: CustomPaint(
                painter: HappyNewYearPainter(animation: _animation),
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter:
                  ui.ImageFilter.blur(sigmaX: blurRadius, sigmaY: blurRadius),
              child: CustomPaint(
                painter: HappyNewYearPainter(animation: _animation),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HappyNewYearPainter extends CustomPainter {
  HappyNewYearPainter({required this.animation}) : super(repaint: animation);

  Animation<double> animation;

  late Shader shader;
  late Rect allRect;
  late Rect allSquare;
  late Rect textRect;

  late Rect textSquare;

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _createGradient(size);

    _drawText(canvas, size);
    _drawBox(canvas, size);
  }

  void _createGradient(Size size) {
    allRect = Rect.fromLTRB(0, 0, size.width, size.height);
    double side = min(size.width, size.height);
    allSquare =
        Rect.fromCenter(center: allRect.center, width: side, height: side);

    const gradient = LinearGradient(
      colors: [
        Colors.pinkAccent,
        Colors.red,
        Colors.orangeAccent,
        Colors.yellowAccent,
        Colors.greenAccent,
        Colors.cyanAccent
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomLeft,
      tileMode: ui.TileMode.mirror,
    );
    shader = gradient.createShader(allSquare);
  }

  void _drawText(Canvas canvas, Size size) {
    final paragraphBuilder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
          fontSize: allSquare.width / 5, fontWeight: FontWeight.w700),
    )..addText('Happy\nNew\nYear');
    final paragraph = paragraphBuilder.build()
      ..layout(const ui.ParagraphConstraints(width: 9000));

    final offset = Offset(size.width / 2 - paragraph.maxIntrinsicWidth / 2,
        size.height / 2 - paragraph.height / 2 - 5);

    canvas.saveLayer(allSquare, Paint());

    canvas.skew((1 - animation.value) / 3, 0);
    canvas.translate(allRect.width * (1 - animation.value) / 2,
        allRect.height * (1 - animation.value) / 2);
    canvas.scale(animation.value);

    canvas.drawParagraph(paragraph, offset);

    canvas.drawRect(
        allSquare,
        ui.Paint()
          ..shader = shader
          ..blendMode = ui.BlendMode.srcATop);

    canvas.restore();

    textRect = Rect.fromLTWH(
        offset.dx, offset.dy, paragraph.maxIntrinsicWidth, paragraph.height);
    double side = max(paragraph.maxIntrinsicWidth, paragraph.height);
    textSquare =
        Rect.fromCenter(center: textRect.center, width: side, height: side);
  }

  double lerp(double a, double b) {
    return a * (1 - animation.value) + b * (animation.value);
  }

  void _drawBox(ui.Canvas canvas, ui.Size size) {
    canvas.saveLayer(allRect, Paint());

    double rectWidth = animation.value * allSquare.height / 40;

    Rect leftLerp = Rect.fromLTRB(
      lerp(allSquare.left, textSquare.left),
      lerp(allSquare.top, textSquare.top),
      lerp(allSquare.left, textSquare.left) + rectWidth,
      lerp(allSquare.bottom, textSquare.bottom),
    );

    Rect rightLerp = Rect.fromLTRB(
      lerp(allSquare.right, textSquare.right) - rectWidth,
      lerp(allSquare.top, textSquare.top),
      lerp(allSquare.right, textSquare.right),
      lerp(allSquare.bottom, textSquare.bottom),
    );

    Rect bottomLerp = Rect.fromLTRB(
      lerp(allSquare.left, textSquare.left),
      lerp(allSquare.bottom, textSquare.bottom) - rectWidth,
      lerp(allSquare.right, textSquare.right),
      lerp(allSquare.bottom, textSquare.bottom),
    );

    Rect topLerp = Rect.fromLTRB(
      lerp(allSquare.left, textSquare.left),
      lerp(allSquare.top, textSquare.top),
      lerp(allSquare.right, textSquare.right),
      lerp(allSquare.top, textSquare.top) + rectWidth,
    );

    canvas.drawRect(leftLerp,
        Paint()..color = Colors.white.withOpacity(animation.value.clamp(0, 1)));
    canvas.drawRect(rightLerp,
        Paint()..color = Colors.white.withOpacity(animation.value.clamp(0, 1)));
    canvas.drawRect(bottomLerp,
        Paint()..color = Colors.white.withOpacity(animation.value.clamp(0, 1)));
    canvas.drawRect(topLerp,
        Paint()..color = Colors.white.withOpacity(animation.value.clamp(0, 1)));

    canvas.drawRect(
        allRect,
        Paint()
          ..shader = shader
          ..blendMode = ui.BlendMode.srcATop);

    canvas.restore();
  }

  void _showDebugRects(Canvas canvas) {
    canvas.drawRect(
        textRect,
        ui.Paint()
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 8
          ..color = Colors.blue);

    canvas.drawRect(
        textSquare,
        ui.Paint()
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 8
          ..color = Colors.orangeAccent);

    canvas.drawRect(
        allRect,
        ui.Paint()
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 8
          ..color = Colors.pink);

    canvas.drawRect(
        allSquare,
        ui.Paint()
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 8
          ..color = Colors.greenAccent);
  }
}
