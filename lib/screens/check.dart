import 'package:flutter/material.dart';

import '../dater.dart';

class Check extends StatelessWidget {
  const Check({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder(
        future: Dater.getFuture(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Date Check',
                          style: TextStyle(
                              fontSize: 32, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 32),
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 32),
                        Text(
                          'We are currently checking which day it is.',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          if (snapshot.hasData && !(snapshot.data as bool) ||
              snapshot.hasError) {
            return ErrorWidget('Something went wrong fetching the date. :(');
          }

          if (snapshot.hasData && (snapshot.data as bool)) {
            Future.microtask(() => context.mounted
                ? Navigator.of(context)
                    .popAndPushNamed(Dater.today() > 0 ? '/home' : '/waitlist')
                : null);
            return Container(color: Colors.black);
          }

          return ErrorWidget('If you see this: what the fuck went wrong :(');
        },
      ),
    );
  }
}
