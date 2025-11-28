import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:null_wake/src/services/alarm_service.dart';
import 'package:intl/intl.dart';

class AlarmList extends StatelessWidget {
  const AlarmList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AlarmService>(
      builder: (context, service, child) {
        if (service.alarms.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Text('No alarms generated yet'),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'Generated Alarms (${service.alarms.length})',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ...service.alarms.map((alarm) => _buildAlarmItem(context, service, alarm)),
          ],
        );
      },
    );
  }

  Widget _buildAlarmItem(BuildContext context, AlarmService service, Alarm alarm) {
    return Dismissible(
      key: Key(alarm.id),
      background: Container(color: Colors.red),
      onDismissed: (direction) {
        service.removeAlarm(alarm.id);
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
        color: Colors.white,
        child: ListTile(
          title: Text(
            DateFormat('h:mm a').format(alarm.time),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          trailing: Switch(
            value: alarm.isEnabled,
            onChanged: (value) {
              service.toggleAlarm(alarm.id, value);
            },
          ),
        ),
      ),
    );
  }
}
