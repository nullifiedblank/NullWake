import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:null_wake/src/services/alarm_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:null_wake/src/backend/notifications/notification_service.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class MockNotificationService extends Mock implements NotificationService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AlarmService Tests', () {
    late AlarmService alarmService;
    late MockNotificationService mockNotificationService;

    setUp(() async {
      // Initialize timezone data
      tz.initializeTimeZones();

      mockNotificationService = MockNotificationService();

      // Stub methods
      when(() => mockNotificationService.cancelAll()).thenAnswer((_) async {});
      when(() => mockNotificationService.cancel(any())).thenAnswer((_) async {});
      when(() => mockNotificationService.scheduleAlarm(any(), any(), any(), any()))
          .thenAnswer((_) async {});

      alarmService = AlarmService();
      alarmService.notificationService = mockNotificationService;
    });

    test('Initial values are correct', () {
      expect(alarmService.mode, AlarmMode.fixed);
      expect(alarmService.fixedIntervalMinutes, 30);
      expect(alarmService.startTime, const TimeOfDay(hour: 8, minute: 0));
      expect(alarmService.endTime, const TimeOfDay(hour: 10, minute: 0));
    });

    test('Fixed Interval Alarm Generation', () async {
      alarmService.setStartTime(const TimeOfDay(hour: 8, minute: 0));
      alarmService.setEndTime(const TimeOfDay(hour: 9, minute: 0));
      alarmService.setFixedInterval(30);

      await alarmService.generateAlarms();

      // 8:00, 8:30, 9:00
      expect(alarmService.alarms.length, 3);
      expect(alarmService.alarms[0].time.hour, 8);
      expect(alarmService.alarms[0].time.minute, 0);
      expect(alarmService.alarms[1].time.minute, 30);
      expect(alarmService.alarms[2].time.hour, 9);
      expect(alarmService.alarms[2].time.minute, 0);

      verify(() => mockNotificationService.cancelAll()).called(1);
      verify(() => mockNotificationService.scheduleAlarm(any(), any(), any(), any())).called(3);
    });

    test('Curve Calculation Logic', () async {
       alarmService.setMode(AlarmMode.curve);
       alarmService.setCurveValues([1.0, 1.0]); // Equal weights -> equal intervals

       alarmService.setStartTime(const TimeOfDay(hour: 8, minute: 0));
       alarmService.setEndTime(const TimeOfDay(hour: 10, minute: 0)); // 120 minutes

       await alarmService.generateAlarms();

       // Logic:
       // weights = [1, 1], sum = 2
       // normalized = [0.5, 0.5]
       // totalMinutes = 120
       // intervals = [60, 60]
       // Start: 8:00
       // +60 -> 9:00
       // +60 -> 10:00

       // Alarms: 8:00, 9:00, 10:00

       expect(alarmService.alarms.length, 3);
       expect(alarmService.alarms[0].time.hour, 8);
       expect(alarmService.alarms[1].time.hour, 9);
       expect(alarmService.alarms[2].time.hour, 10);

       verify(() => mockNotificationService.scheduleAlarm(any(), any(), any(), any())).called(3);
    });
  });
}
