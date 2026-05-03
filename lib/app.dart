import 'package:bf_theme/bf_theme.dart';
import 'package:flutter/material.dart';
import 'package:website_advent_flutter/screens/check.dart';
import 'package:website_advent_flutter/screens/gallery.dart';
import 'package:website_advent_flutter/screens/home.dart';
import 'package:website_advent_flutter/screens/waitlist.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      routes: {
        '/home': (context) => const Home(),
        '/image': (context) => Gallery(
              assetsNumber: ModalRoute.of(context)!.settings.arguments != null
                  ? ModalRoute.of(context)!.settings.arguments as int
                  : 0,
            ),
        '/check': (context) => const Check(),
        '/waitlist': (context) => const Waitlist(),
      },
      theme: BFTheme.createDarkTheme().copyWith(canvasColor: Colors.yellow),
      initialRoute: '/check',
      debugShowCheckedModeBanner: false,
    );
  }
}
