# Flutter Web Advent Calendar

A simple advent calendar for revealing groups of images over time. This one was specifically programmed for 2025.

Last day contains a youtube video embed.

Change the following date in the [dater file](lib/dater.dart) to simulate different days for the calendar.

```dart
if (kDebugMode) {
    _today = DateTime(2024, 12, 7);
}
```

Day 1, 6, 7, 20, 24, 25, 26, 31 of December 24 and the 1st of January 2025 contain special animations.