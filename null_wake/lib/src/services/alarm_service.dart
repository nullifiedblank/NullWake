import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:null_wake/src/backend/notifications/notification_service.dart';

enum AlarmMode { fixed, curve, custom }

class Alarm {
  final String id;
  final DateTime time;
  bool isEnabled;

  Alarm({
    required this.id,
    required this.time,
    this.isEnabled = true,
  });
}

class AlarmService extends ChangeNotifier {
  AlarmMode _mode = AlarmMode.fixed;
  final List<Alarm> _alarms = [];
  int _fixedIntervalMinutes = 30;

  // Basic Time Range (defaults)
  TimeOfDay _startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);

  // Curve values (0-1)
  List<double> _curveValues = [0.8, 0.6, 0.4, 0.2];

  NotificationService _notificationService = NotificationService();

  @visibleForTesting
  set notificationService(NotificationService service) {
    _notificationService = service;
  }

  AlarmMode get mode => _mode;
  List<Alarm> get alarms => List.unmodifiable(_alarms);
  int get fixedIntervalMinutes => _fixedIntervalMinutes;
  TimeOfDay get startTime => _startTime;
  TimeOfDay get endTime => _endTime;
  List<double> get curveValues => _curveValues;

  void setCurveValues(List<double> values) {
      _curveValues = values;
      notifyListeners();
  }

  void setMode(AlarmMode mode) {
    _mode = mode;
    notifyListeners();
  }

  void setFixedInterval(int minutes) {
    _fixedIntervalMinutes = minutes;
    notifyListeners();
  }

  void setStartTime(TimeOfDay time) {
    _startTime = time;
    notifyListeners();
  }

  void setEndTime(TimeOfDay time) {
    _endTime = time;
    notifyListeners();
  }

  Future<void> generateAlarms() async {
    // Clear existing notifications
    await _notificationService.cancelAll();
    _alarms.clear();

    DateTime now = DateTime.now();
    DateTime start = DateTime(now.year, now.month, now.day, _startTime.hour, _startTime.minute);

    // If start time is in the past, assume it's tomorrow? Or keep it today if user intends to set alarm for later today?
    // The requirement says "generate alarms based on starting time, ending time".
    // Usually alarms are for the immediate future.
    if (start.isBefore(now)) {
       // If start is before now, should we push to tomorrow?
       // Let's assume start time defines the 'cycle'.
       // If start is 8:00 AM and it is 9:00 AM, maybe they mean tomorrow.
       // For now, let's just use the logic as is, but handle day rollover for end time.
       if (start.isBefore(now.subtract(const Duration(minutes: 5)))) {
           start = start.add(const Duration(days: 1));
       }
    }

    // Ensure start is in the future for scheduling
    if (start.isBefore(now)) {
       start = start.add(const Duration(days: 1));
    }

    DateTime end = DateTime(start.year, start.month, start.day, _endTime.hour, _endTime.minute);

    if (end.isBefore(start) || end.isAtSameMomentAs(start)) {
      end = end.add(const Duration(days: 1));
    }

    if (_mode == AlarmMode.fixed) {
      _generateFixedAlarms(start, end);
    } else if (_mode == AlarmMode.curve) {
      _generateCurveAlarms(start, end);
    } else {
      // Custom mode, do nothing or keep existing
    }

    await _scheduleAlarms();
    notifyListeners();
  }

  void _generateFixedAlarms(DateTime start, DateTime end) {
    DateTime current = start;
    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      _alarms.add(Alarm(id: const Uuid().v4(), time: current));
      current = current.add(Duration(minutes: _fixedIntervalMinutes));
    }
  }

  void _generateCurveAlarms(DateTime start, DateTime end) {
      int totalMinutes = end.difference(start).inMinutes;
      if (totalMinutes <= 0) return;

      // Curve Logic
      // weights = curve_values
      // normalized_weights = weights / sum(weights)
      // intervals = normalized_weights * total_minutes
      // generate alarms by cumulative sum of intervals

      double sumWeights = _curveValues.fold(0, (p, c) => p + c);
      if (sumWeights == 0) return;

      List<double> normalizedWeights = _curveValues.map((w) => w / sumWeights).toList();

      DateTime current = start;
      _alarms.add(Alarm(id: const Uuid().v4(), time: current));

      for (double weight in normalizedWeights) {
          int intervalMinutes = (weight * totalMinutes).round();
          if (intervalMinutes < 1) intervalMinutes = 1; // Minimum 1 minute

          current = current.add(Duration(minutes: intervalMinutes));
          if (current.isAfter(end)) {
             // If we overshoot, maybe just clamp to end?
             // Or stop.
             // If it's the last one, it should ideally match end time exactly if possible.
          }
          if (current.isBefore(end) || current.isAtSameMomentAs(end)) {
               _alarms.add(Alarm(id: const Uuid().v4(), time: current));
          }
      }

      // Ensure the last alarm is exactly at end time if we want that?
      // Requirement: "Tight at start -> fast small intervals at beginning. Looser later -> larger gaps later"
      // It says "Generate alarms from start -> end".
  }

  void removeAlarm(String id) {
    final alarm = _alarms.firstWhere((a) => a.id == id);
    _notificationService.cancel(alarm.hashCode);
    _alarms.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  void toggleAlarm(String id, bool value) {
    final index = _alarms.indexWhere((a) => a.id == id);
    if (index != -1) {
      _alarms[index].isEnabled = value;
      if (value) {
         _scheduleSingleAlarm(_alarms[index]);
      } else {
         _notificationService.cancel(_alarms[index].hashCode); // Use hashCode as ID for now
      }
      notifyListeners();
    }
  }

  Future<void> _scheduleAlarms() async {
      for (var alarm in _alarms) {
          if (alarm.isEnabled) {
              await _scheduleSingleAlarm(alarm);
          }
      }
  }

  Future<void> _scheduleSingleAlarm(Alarm alarm) async {
       if (alarm.time.isBefore(DateTime.now())) {
         return; // Don't schedule past alarms
       }
       await _notificationService.scheduleAlarm(
           alarm.hashCode, // Simple ID generation
           'NullWake Alarm',
           'It is time to wake up!',
           alarm.time
       );
  }
}
