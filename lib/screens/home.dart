import 'package:flutter/material.dart';
import 'package:website_advent_flutter/dater.dart';
import 'package:website_advent_flutter/widgets/advent_calendar_tile.dart';
import 'package:website_advent_flutter/widgets/friendly_fire.dart';
import 'package:website_advent_flutter/widgets/generic_bar.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  PreferredSizeWidget _getTopBar() {
    switch (Dater.today()) {
      case 1:
        return const GenericBar(
          speed: 4,
          flicker: true,
          colors: [
            Colors.black,
            Colors.blue,
            Colors.black,
            Colors.deepOrange,
            Colors.black,
            Colors.deepPurple,
            Colors.black,
            Colors.yellow,
            Colors.black,
            Colors.red,
            Colors.black,
            Colors.green,
          ],
          text: '! ! ! LET\'S GO ! ! !',
        );
      case 6:
        return GenericBar(
          speed: 5,
          flicker: false,
          colors: [
            Colors.black,
            Colors.blue.shade900,
            Colors.black,
            Colors.red.shade900
          ],
          text: 'NIKOLAUS',
        );
      case 7:
        return const GenericBar(
          speed: -4,
          flicker: true,
          colors: [
            Color(0xFFFF5B14),
            Color(0xFFFF8824),
            Color(0xFFB60F00),
            Color(0xFFCB6B00),
            Color(0xFFFFD400),
            Color(0xFFFFE81C),
            Color(0xFFFF7016),
            Color(0xFFEF3410),
            Color(0xFFFF5710),
            Color(0xFFFFEB14),
            Color(0xFFEC3800),
          ],
          text: 'Friendly Fire 10',
        );
      case 20:
        return GenericBar(
          speed: -5,
          flicker: false,
          colors: [
            Colors.black,
            Colors.pinkAccent.shade700,
            Colors.black,
            Colors.greenAccent.shade700
          ],
          text: 'ok™',
        );
      case 24:
        return GenericBar(
          speed: 3,
          flicker: false,
          colors: [Colors.greenAccent.shade700, Colors.redAccent.shade700],
          text: 'MERRY CHRISTMAS !!!',
        );
      case 25:
        return GenericBar(
          speed: -2,
          flicker: false,
          colors: [Colors.greenAccent.shade700, Colors.yellowAccent.shade700],
          text: 'MERRY CHRISTMAS (day 2) !!!',
        );
      case 26:
        return GenericBar(
          speed: 2,
          flicker: false,
          colors: [
            Colors.lightGreenAccent.shade700,
            Colors.lightBlueAccent.shade700
          ],
          text: 'MERRY CHRISTMAS (day 3) !!!',
        );
      case 31:
        return const GenericBar(
          speed: -2,
          flicker: false,
          colors: [
            Color(0x99111125),
            Color(0x99141867),
            Color(0xFF9A8821),
            Color(0x990B0A46),
            Color(0x99231B6C),
            Color(0x99160F56),
            Color(0x991E0D67),
            Color(0xFF80711A),
            Color(0x9918133F),
            Color(0x9908083D),
            Color(0x99160F56),
            Color(0x99110E25),
          ],
          text: 'Guten Rutsch!',
        );
      case 32:
        return const GenericBar(
          speed: -3,
          flicker: true,
          colors: [
            Colors.lightBlueAccent,
            Colors.redAccent,
            Colors.orangeAccent,
            Colors.blueAccent,
            Colors.lightGreenAccent,
            Colors.purpleAccent,
            Colors.yellowAccent,
            Colors.greenAccent,
            Colors.deepOrangeAccent,
            Colors.cyanAccent,
            Colors.indigoAccent,
            Colors.deepPurpleAccent,
            Colors.limeAccent,
            Colors.pinkAccent,
          ],
          text: 'HAPPY NEW YEAR !!!',
        );
      default:
        return AppBar(title: const Text('BumBelDumBel\'s Advent Calendar'));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!Dater.canIGoHere()) {
      Future.microtask(() => context.mounted
          ? Navigator.of(context).popAndPushNamed('/check')
          : null);
      return Container(color: Colors.black);
    }

    return Scaffold(
      appBar: _getTopBar(),
      body: FriendlyFire(
        child: LayoutBuilder(builder: (context, constraints) {
          double spacing = constraints.maxWidth / 70;

          if (constraints.maxWidth < 700) {
            return ListView.separated(
              padding: EdgeInsets.all(spacing * 8),
              separatorBuilder: (context, i) => SizedBox(height: spacing * 4),
              itemCount: 32,
              itemBuilder: (BuildContext context, int index) => SizedBox(
                width: constraints.maxWidth,
                height: constraints.maxWidth - spacing * 16,
                child: AdventCalendarTile(
                    day: index + 1, maxWidth: constraints.maxWidth * 4),
              ),
            );
          }
          return GridView.count(
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            padding: EdgeInsets.all(spacing),
            crossAxisCount: 7,
            children: [
              const SizedBox(),
              const SizedBox(),
              const SizedBox(),
              const SizedBox(),
              const SizedBox(),
              const SizedBox(),
              for (int i = 1; i < 33; i++)
                AdventCalendarTile(day: i, maxWidth: constraints.maxWidth),
            ],
          );
        }),
      ),
    );
  }
}
