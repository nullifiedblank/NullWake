import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:null_wake/src/services/alarm_service.dart';

class IntervalSelector extends StatelessWidget {
  final TabController tabController;

  const IntervalSelector({super.key, required this.tabController});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
          ),
          child: TabBar(
            controller: tabController,
            indicator: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            indicatorPadding: const EdgeInsets.all(2),
            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey[600],
            tabs: const [
              Tab(text: 'Fixed'),
              Tab(text: 'Curve'),
              Tab(text: 'Custom'),
            ],
            onTap: (index) {
              Provider.of<AlarmService>(context, listen: false).setMode(AlarmMode.values[index]);
            },
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 150,
          child: TabBarView(
            controller: tabController,
            children: [
              _buildFixedIntervalView(context),
              _buildCurveIntervalView(),
              _buildCustomIntervalView(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFixedIntervalView(BuildContext context) {
    return Consumer<AlarmService>(
      builder: (context, service, child) {
        return Column(
          children: [
            Text('Interval: ${service.fixedIntervalMinutes} min'),
            Slider(
              value: service.fixedIntervalMinutes.toDouble(),
              min: 5,
              max: 60,
              divisions: 11,
              label: '${service.fixedIntervalMinutes} min',
              onChanged: (value) {
                service.setFixedInterval(value.toInt());
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildCurveIntervalView() {
    return Consumer<AlarmService>(
      builder: (context, service, child) {
        return Column(
          children: [
             const Text('Interval Spacing (Tight -> Loose)'),
             const SizedBox(height: 10),
             // Simple representation of the weights
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
               children: [
                  for (int i = 0; i < service.curveValues.length; i++)
                     _buildSlider(service, i)
               ],
             )
          ],
        );
      }
    );
  }

  Widget _buildSlider(AlarmService service, int index) {
      return Column(
        children: [
           RotatedBox(
             quarterTurns: 3,
             child: Slider(
               value: service.curveValues[index],
               min: 0.1,
               max: 1.0,
               onChanged: (val) {
                  List<double> newValues = List.from(service.curveValues);
                  newValues[index] = val;
                  service.setCurveValues(newValues);
               },
             ),
           ),
           Text('W${index+1}'),
        ],
      );
  }

  Widget _buildCustomIntervalView() {
    return const Center(child: Text('Custom List Management'));
  }
}
