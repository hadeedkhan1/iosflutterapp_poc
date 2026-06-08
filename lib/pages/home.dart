import 'package:flutter/material.dart'; 
import 'package:flutter_background_service/flutter_background_service.dart';
import 'dart:async';
import '../main.dart';
import 'dart:io';
import 'package:live_activities/live_activities.dart';
import 'package:flutter/services.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});  

  @override
  State<HomePage> createState() => _HomePageState();
}


class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  static final _channel = const MethodChannel('timetracker/actions'); 
  final _liveActivitiesPlugin = LiveActivities();
  bool isRunning = false;
  //late Stopwatch stopwatch;
 // late Timer t; 
 String displayTime = "00:00:00";
 final Stopwatch _stopwatch = Stopwatch();
 Timer? _uiTimer;
 Timer? _notificationTimer;
 String? activityID;
 double? liveActivityStartTime;
 

@override
void initState() {
  if (Platform.isIOS) {
  WidgetsBinding.instance.addPostFrameCallback((_) => _syncFromUserDefaults());
}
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
   // flutterLocalNotificationsPlugin.cancel(id: 888); 
    final service = FlutterBackgroundService();
    service.invoke('stopService');

  }
}

@override
void dispose() {
  if (Platform.isIOS){
    _endLiveActivity();
  }
 // flutterLocalNotificationsPlugin.cancel(id: 888);
  FlutterBackgroundService().invoke('stopService');
  WidgetsBinding.instance.removeObserver(this);
  super.dispose();
}

Future<void> _startLiveActivity() async {
  liveActivityStartTime = DateTime.now().millisecondsSinceEpoch.toDouble();
  print('testing initialization of live activity');
  await _liveActivitiesPlugin.init(
  appGroupId: "group.time_tracker_home",
  );
  print('live activity started hopefully');
  final data = {
    'startTime': liveActivityStartTime,
    'isRunning': true,
  };
  print('DEBUG: attempting to create live activity');
  try {
    activityID = await _liveActivitiesPlugin.createActivity('time_tracker', data);
    print('DEBUG: activity created with id: $activityID');
  } catch (e) {
    print('DEBUG: createActivity failed');
  }
}

Future<void> _updateLiveActivity(bool isRunning) async {
  liveActivityStartTime ??= DateTime.now().millisecondsSinceEpoch.toDouble();
  if (activityID == null) return;
  final data = {
    'startTime': liveActivityStartTime,
    'isRunning': isRunning,
  };
  await _liveActivitiesPlugin.updateActivity(activityID!, data);
}

Future<void> _endLiveActivity() async {
  if (activityID == null) return;
  await _updateLiveActivity(false);
  await _liveActivitiesPlugin.endActivity(activityID!);
  activityID = null;
}

void toggleStopwatch() async {

    if (Platform.isIOS) {
    if (_stopwatch.isRunning) {
      _stopwatch.stop();
      _uiTimer?.cancel();
      _notificationTimer?.cancel();
      await _updateLiveActivity(false);
    } else {
      _stopwatch.start();
      if (activityID == null) {
        await _startLiveActivity();
      } else {
        await _updateLiveActivity(true);
      }
     // await _startLiveActivity(); 
      _uiTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          displayTime = formatTime(_stopwatch.elapsed.inMilliseconds);
          isRunning = _stopwatch.isRunning;
        });
      });
    }
    setState(() => isRunning = _stopwatch.isRunning);
    return; // ios skips android stuff
  }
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

static const _defaultsChannel = MethodChannel('timetracker/userdefaults');

Future<void> _syncFromUserDefaults() async {
  if (!Platform.isIOS) return;
  try {
    final result = await _defaultsChannel.invokeMethod('getState');
    final bool intentIsRunning = result['isRunning'] ?? false;
    final double startTime = result['startTime'] ?? 0.0;
    
    if (startTime == 0.0) return; // nothing written yet
    
    if (intentIsRunning && !_stopwatch.isRunning) {
      // intent started it, sync our stopwatch
      _stopwatch.start();
      _uiTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          displayTime = formatTime(_stopwatch.elapsed.inMilliseconds);
          isRunning = _stopwatch.isRunning;
        });
      });
    } else if (!intentIsRunning && _stopwatch.isRunning) {
      // intent stopped it
      _stopwatch.stop();
      _uiTimer?.cancel();
    }
    setState(() => isRunning = _stopwatch.isRunning);
  } catch (e) {
    print('DEBUG: sync failed: $e');
  }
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
                  if (Platform.isIOS) {
                    _stopwatch.reset();
                    _uiTimer?.cancel();
                    _notificationTimer?.cancel();
                    await _endLiveActivity();
                    await flutterLocalNotificationsPlugin.cancel(id: 888);
                    setState(() { displayTime = "00:00:00"; isRunning = false; });
                    return;
                  }
                  displayTime = "00:00:00";
                  FlutterBackgroundService()
                  .invoke('resetStopwatch');
                  await stopForegroundService();
                  //FlutterBackgroundService().invoke('stopService'); bug that stopped timer update at reset
                  if (isRunning){  // fixed a bug where reset would also start stopwatch if stopped 
                    toggleStopwatch();
                    //FlutterBackgroundService().invoke('stopService'); 
                  }

                 // toggleStopwatch();
                }, style: ElevatedButton.styleFrom(backgroundColor: Colors.black), 
                child: Text("Reset", style: TextStyle(color: Colors.white)),),
                SizedBox(width: 16),
                ElevatedButton(
                onPressed: toggleStopwatch, 
                style: ElevatedButton.styleFrom(backgroundColor: isRunning ? Colors.red : Colors.green), 
                child: Text(isRunning ? 'Stop' : 'Start', style: TextStyle(color: Colors.white)),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}