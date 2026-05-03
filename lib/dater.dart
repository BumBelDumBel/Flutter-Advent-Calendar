import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class Dater {
  static bool _requestFinished = false;
  static late DateTime _today;

  static late Future<bool> _call;

  static bool isReady() {
    return _requestFinished;
  }

  static bool canIGoHere() {
    return _requestFinished &&
        _today.isAfter(DateTime(2024, 11, 30, 23, 59, 55));
  }

  static Future<bool> getFuture() {
    return _call;
  }

  static void call() {
    _call = http
        .get(Uri.parse(
            'https://www.timeapi.io/api/time/current/zone?timeZone=Europe%2FBerlin'))
        .then<bool>((value) async {
      final data = jsonDecode(value.body);
      try {
        _today = DateTime.tryParse(data['dateTime'])!;
        _requestFinished = true;

        if (kDebugMode) {
          _today = DateTime(2025, 1, 1);
        }
      } catch (ex) {
        return false;
      }
      return true;
    });
  }

  static int today() {
    if (_today.year == 2024 && _today.month == 12) {
      return _today.day;
    } else if (_today.year == 2025 && _today.month == 1) {
      return _today.day + 31;
    } else if (_today.year > 2024) {
      return 99;
    }
    return -1;
  }

  static bool isToday(int day) {
    if (_requestFinished) {
      if (_today.year == 2024 && _today.month == 12 && _today.day == day) {
        return true;
      } else if (_today.year == 2025 && _today.day == day - 31) {
        return true;
      }
    }
    return false;
  }

  static bool isOpenable(int day) {
    if (_today.year > 2024) {
      if (_today.month > 1) {
        return true;
      } else if (_today.day >= day - 31) {
        return true;
      }
    }
    if (_today.year == 2024 && _today.month == 12 && _today.day >= day) {
      return true;
    }
    return false;
  }

  static Duration getWaitHours() {
    return DateTime(2024, 12, 1, 0, 0, 0).difference(_today);
  }
}
