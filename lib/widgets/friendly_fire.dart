import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:website_advent_flutter/dater.dart';

class FriendlyFire extends StatelessWidget {
  const FriendlyFire({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!Dater.isToday(7)) {
      return child;
    }

    return Stack(
      children: [
        child,
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => launchUrl(Uri.parse('https://www.twitch.tv/pietsmiet')),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.deepOrange,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black,
                        blurRadius: 32,
                      )
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'WATCH NOW',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 32,
                        ),
                      ),
                      SizedBox(
                        width: 12,
                      ),
                      Icon(
                        Icons.call_made,
                        size: 40,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
