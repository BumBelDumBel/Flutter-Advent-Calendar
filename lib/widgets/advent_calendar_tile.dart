import 'package:bf_theme/bf_theme.dart';
import 'package:flutter/material.dart';
import 'package:website_advent_flutter/dater.dart';

const animationDuration = Duration(milliseconds: 180);

const List<Color> colors = [
  Color(0xFFFF35BF),
  Color(0xFFEE2323),
  Color(0xFFFF6E13),
  Color(0xFFF3F327),
  Color(0xFFA4FF37),
  Color(0xFF46FAAA),
  Color(0xFF26B5FF),
  Color(0xFF3B30FF),
  Color(0xFF8D31FF),
];

const List<Color> darkColors = [
  Color(0xFF690C4B),
  Color(0xFF7C1313),
  Color(0xFF672D0E),
  Color(0xFF646410),
  Color(0xFF406713),
  Color(0xFF105D3B),
  Color(0xFF0D5277),
  Color(0xFF110B86),
  Color(0xFF390D70),
];

class AdventCalendarTile extends StatefulWidget {
  const AdventCalendarTile({super.key, required this.day, required this.maxWidth}) : colorIndex = day % colors.length;

  final int day;
  final int colorIndex;
  final double maxWidth;

  @override
  State<AdventCalendarTile> createState() => _AdventCalendarTileState();
}

class _AdventCalendarTileState extends State<AdventCalendarTile> with TickerProviderStateMixin {
  bool isHovered = false;

  late AnimationController _controller;
  late Animation<Offset> _animation;

  String getDayText() {
    return '${widget.day <= 31 ? widget.day : widget.day % 31}';
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: animationDuration,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final offset = widget.maxWidth / 240;
    final pad = EdgeInsets.all(widget.maxWidth / 300);

    // Define the animation for the translation
    _animation = Tween<Offset>(
      begin: const Offset(0, 0), // Start
      end: Offset(offset, offset), // Ending position (100 pixels to the right)
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    return GestureDetector(
      onTap: () {
        if (Dater.isOpenable(widget.day)) {
          Navigator.of(context).pushNamed('/image', arguments: widget.day);
        }
      },
      child: MouseRegion(
        onEnter: (_) => setState(() {
          Tween(begin: 0, end: 10).animate(_controller);
          if (Dater.isOpenable(widget.day)) {
            _controller.forward();
            isHovered = true;
          }
        }),
        onExit: (_) => setState(() {
          _controller.animateBack(0);
          isHovered = false;
        }),
        cursor: Dater.isOpenable(widget.day) ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
        child: AnimatedScale(
          scale: isHovered ? 1.05 : 1,
          duration: animationDuration,
          curve: Curves.easeOut,
          child: AnimatedContainer(
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: isHovered
                  ? colors[widget.colorIndex]
                  : Dater.isToday(widget.day)
                      ? Color.lerp(BFColors.widgetBackground, colors[widget.colorIndex], 0.2)
                      : BFColors.widgetBackground,
              borderRadius: BorderRadius.circular(widget.maxWidth / 70),
              boxShadow: [
                if (Dater.isToday(widget.day))
                  BoxShadow(
                    color: colors[widget.colorIndex].withOpacity(0.5),
                    spreadRadius: -widget.maxWidth / 640,
                    blurRadius: widget.maxWidth / 80,
                  ),
                if (isHovered)
                  BoxShadow(
                    color: colors[widget.colorIndex].withOpacity(0.8),
                    spreadRadius: 2,
                    blurRadius: widget.maxWidth / 70,
                  ),
              ],
            ),
            duration: animationDuration,
            child: Dater.isOpenable(widget.day)
                ? Stack(
                    children: [
                      Positioned.fill(
                        child: Padding(
                          padding: pad,
                          child: AnimatedBuilder(
                            animation: _controller,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: _animation.value,
                                child: child,
                              );
                            },
                            child: FittedBox(
                              child: Center(
                                child: Text(
                                  getDayText(),
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Padding(
                          padding: pad,
                          child: FittedBox(
                            child: Center(
                              child: Text(
                                getDayText(),
                                style: TextStyle(
                                  color: darkColors[widget.colorIndex],
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Padding(
                          padding: pad,
                          child: AnimatedBuilder(
                            animation: _controller,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: _animation.value.scale(-1, -1),
                                child: child,
                              );
                            },
                            child: FittedBox(
                              child: Center(
                                child: Text(
                                  getDayText(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Padding(
                    padding: pad,
                    child: FittedBox(
                      child: Center(
                        child: Text(
                          getDayText(),
                          style: const TextStyle(
                            color: Color(0xFF323232),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
