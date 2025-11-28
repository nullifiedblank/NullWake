import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:null_wake/src/models/alarm_model.dart';
import 'package:null_wake/src/services/alarm_service.dart';
import 'package:null_wake/src/widgets/interval_selector.dart';
import 'package:null_wake/src/widgets/alarm_list.dart';
import 'package:null_wake/src/widgets/time_picker_card.dart';
import 'package:null_wake/src/screens/alarm_fired_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  const TimePickerCard(),
                  const SizedBox(height: 20),
                  IntervalSelector(tabController: _tabController),
                  const SizedBox(height: 20),
                  Consumer<AlarmService>(
                    builder: (context, alarmService, child) {
                      return ElevatedButton(
                        onPressed: () {
                          alarmService.generateAlarms();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Generate Alarms'),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  const AlarmList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'NullWake',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Settings
            },
          ),
          // Debug button to test alarm firing UI
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AlarmFiredScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
