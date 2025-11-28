import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:null_wake/src/app.dart';
import 'package:null_wake/src/services/alarm_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AlarmService()),
      ],
      child: MaterialApp(
        title: 'NullWake',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.grey,
          scaffoldBackgroundColor: Colors.grey[100],
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
