import 'package:flutter/material.dart'; 
import 'package:flutter_background_service/flutter_background_service.dart';
import 'dart:async';
import '../main.dart';

class HomePage extends StatefulWidget {
  HomePage({super.key});  

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {

  bool isRunning = false;
  //late Stopwatch stopwatch;
 // late Timer t; 
 String displayTime = "00:00:00";

@override
void initState() {
  super.initState();

  final service = FlutterBackgroundService();

  service.on('timeUpdate').listen((event) {
    setState(() {
      displayTime = event?['time'] ?? "00:00:00";
      isRunning = event?['running'] ?? false;
    });
  });
}

@override
void didChangeAppLifecycleState(AppLifecycleState state) {
  if (state == AppLifecycleState.detached) {
   // flutterLocalNotificationsPlugin.cancel(id: 888); // same ID you used in show()
    final service = FlutterBackgroundService();
    service.invoke('stopService');

  }
}

@override
void dispose() {
 // flutterLocalNotificationsPlugin.cancel(id: 888);
  FlutterBackgroundService().invoke('stopService');
  WidgetsBinding.instance.removeObserver(this);
  super.dispose();
}


void toggleStopwatch() async {
  final service = FlutterBackgroundService();

  bool running = await service.isRunning();

  if (!running) {
    await service.startService();
    await Future.delayed(
      const Duration(milliseconds: 500),
    );
  }
  service.invoke('toggleStopwatch');
}

String formatTime(int milliseconds) {
  int hours = (milliseconds ~/ (1000 * 60 * 60)) % 24;
  int minutes = (milliseconds ~/ (1000 * 60)) % 60;
  int seconds = (milliseconds ~/ 1000) % 60;

  return
      "${hours.toString().padLeft(2, '0')}:"
      "${minutes.toString().padLeft(2, '0')}:"
      "${seconds.toString().padLeft(2, '0')}";
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Stopwatch"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                    displayTime,
                    style: const TextStyle(
                      fontSize: 64,
                    ),
                  )
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
      
                SizedBox(width: 16),
                ElevatedButton(onPressed: () async {
                  displayTime = "00:00:00";
                  FlutterBackgroundService()
                  .invoke('resetStopwatch');
                  await stopForegroundService();
                  //FlutterBackgroundService().invoke('stopService'); bug that stopped timer update at 0:00:00
                  if (isRunning){  // fixed a bug where reset would also start stopwatch if stopped 
                    toggleStopwatch();
                    //FlutterBackgroundService().invoke('stopService');
                    
                  }

                 // toggleStopwatch();
                }, 
                child: Text("Reset", style: TextStyle(color: Colors.white)), style: ElevatedButton.styleFrom(backgroundColor: Colors.black),),
                SizedBox(width: 16),
                ElevatedButton(
                onPressed: toggleStopwatch, 
                child: Text(isRunning ? 'Stop' : 'Start', style: TextStyle(color: Colors.white)), 
                style: ElevatedButton.styleFrom(backgroundColor: isRunning ? Colors.red : Colors.green),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}