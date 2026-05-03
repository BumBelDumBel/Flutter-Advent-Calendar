import 'dart:html' as html;

import 'package:flutter/material.dart';

import '../dater.dart';

bool done = false;

class Waitlist extends StatelessWidget {
  const Waitlist({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Dater.isReady()) {
      Future.microtask(() => context.mounted
          ? Navigator.of(context).popAndPushNamed('/check')
          : null);
      return Container(color: Colors.black);
    }

    final diff = Dater.getWaitHours();

    final stream = Stream.periodic(const Duration(milliseconds: 100),
        (t) => diff - Duration(seconds: t ~/ 10));

    return Scaffold(
      body: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'You are too early',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 32),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.purple.shade800,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: StreamBuilder<Object>(
                        stream: stream,
                        builder: (context, snapshot) {
                          Duration duration = diff;
                          if (snapshot.hasData) {
                            duration = snapshot.data! as Duration;
                            if (duration.inSeconds < 1) {
                              Future.delayed(const Duration(milliseconds: 1600),
                                  () => html.window.location.reload());
                              done = true;
                            }
                          }

                          return Text(
                            done
                                ? '00:00:00'
                                : duration.inDays > 0
                                    ? '${duration.inDays} Days'
                                    : '${(duration.inHours % 24).toString().padLeft(2, '0')}:${(duration.inMinutes % 60).toString().padLeft(2, '0')}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}',
                            style: const TextStyle(
                                fontSize: 32, fontWeight: FontWeight.w600),
                          );
                        }),
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'It is not December 1st yet. Please be patient.',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
