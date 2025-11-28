import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void mockFlutterLocalNotificationsPlugin() {
  const MethodChannel channel = MethodChannel('dexterous.com/flutter/local_notifications');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
    if (methodCall.method == 'initialize') {
      return true;
    }
    if (methodCall.method == 'cancelAll') {
      return null;
    }
    if (methodCall.method == 'zonedSchedule') {
      return null;
    }
    if (methodCall.method == 'cancel') {
      return null;
    }
    return null;
  });
}
