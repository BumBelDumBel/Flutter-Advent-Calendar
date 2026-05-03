import 'package:flutter/material.dart';

import 'package:bf_theme/bf_theme.dart';

class GenericBar extends StatefulWidget implements PreferredSizeWidget {
  const GenericBar(
      {super.key,
      required this.colors,
      required this.speed,
      required this.text,
      required this.flicker});

  final List<Color> colors;
  final int speed;
  final String text;
  final bool flicker;

  @override
  State<GenericBar> createState() => _GenericBarState();

  @override
  Size get preferredSize => AppBar().preferredSize;
}

class _GenericBarState extends State<GenericBar> with TickerProviderStateMixin {
  late final AnimationController animationController;
  late final Animation<double> animation;

  @override
  void initState() {
    animationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 6));
    animation = Tween<double>(begin: 0, end: 1).animate(animationController);
    animationController.repeat();
    super.initState();
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppBar().preferredSize.height,
      decoration: const BoxDecoration(
        color: BFColors.widgetBackground,
        boxShadow: [
          BoxShadow(color: Colors.black, blurRadius: 16),
          BoxShadow(color: Colors.black, blurRadius: 48),
        ],
      ),
      child: Stack(
        children: [
          AnimatedBuilder(
            builder: (_, __) => SlantedSquaresWidget(
              speed: widget.speed,
              colors: widget.colors,
              value: animation.value,
            ),
            animation: animation,
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 32),
              child: AnimatedBuilder(
                  animation: animation,
                  builder: (context, __) {
                    return Text(
                      animation.value <= 0.5
                          ? MediaQuery.of(context).size.width <= 650
                              ? 'BUMBEL\'s CALENDAR'
                              : 'BUMBELDUMBEL\'s ADVENT CALENDAR'
                          : widget.text,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 32,
                        color: widget.flicker
                            ? (animation.value * 40) % 2 <= 1
                                ? Colors.white
                                : Colors.grey.shade200
                            : Colors.white,
                        fontWeight: FontWeight.w900,
                        shadows: const [
                          Shadow(
                            color: Colors.black,
                            offset: Offset(3, 3),
                            blurRadius: 0,
                          ),
                          Shadow(
                            color: Colors.black,
                            offset: Offset(0, 3),
                            blurRadius: 0,
                          ),
                          Shadow(
                            color: Colors.black,
                            blurRadius: 16,
                          ),
                          Shadow(
                            color: Colors.black,
                            blurRadius: 24,
                          ),
                        ],
                      ),
                    );
                  }),
            ),
          ),
        ],
      ),
    );
  }
}

class SlantedSquaresWidget extends StatelessWidget {
  final double value;
  final List<Color> colors;
  final int speed;

  const SlantedSquaresWidget(
      {super.key, required this.value, required this.colors, this.speed = 1});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter:
          SlantedSquaresPainter(value: (value * speed) % 1, colors: colors),
      size: const Size(double.infinity, double.infinity),
    );
  }
}

class SlantedSquaresPainter extends CustomPainter {
  const SlantedSquaresPainter({required this.colors, this.value = 0});

  final double value;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    double x = size.height;
    int squares = (size.width / size.height).ceil() + colors.length;

    Path p = Path()
      ..addPolygon([
        const Offset(0, 0),
        Offset(0, x),
        Offset(size.width, x),
        Offset(size.width, 0)
      ], true);
    canvas.clipPath(p);
    canvas.translate(-x * value * colors.length, 0);
    canvas.skew(0.5, 0);
    for (int i = -1; i < squares; i++) {
      final paint = Paint()..color = colors[i % colors.length];
      canvas.drawRect(
        Rect.fromLTRB(i * x, 0, x * (i + 1) + 1, x),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(SlantedSquaresPainter oldDelegate) {
    return oldDelegate.value != value;
  }

  @override
  bool shouldRebuildSemantics(SlantedSquaresPainter oldDelegate) => false;
}
