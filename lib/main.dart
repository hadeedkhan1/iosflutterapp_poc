import 'package:flutter/material.dart';
import 'pages/home.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin(); //noti plugin instance

@pragma('vm:entry-point') // always watching 👀😬😟😰😓
void notificationTapBackground(NotificationResponse notificationResponse) {
  print('Action tapped: ${notificationResponse.actionId}');
  if (notificationResponse.actionId == 'startstop') {
    final service = FlutterBackgroundService();
    service.invoke('toggleStopwatch');
  }

  if (notificationResponse.actionId == 'reset') {
    final service = FlutterBackgroundService();
    //service.invoke('stopService'); kills notification widget but we don't want that rn
    service.invoke('resetStopwatch');
  }  

  if (notificationResponse.actionId == 'newtask') {
    final service = FlutterBackgroundService();
    debugPrint('New task started: ${notificationResponse.input}');
    service.invoke('newTask');
  }  
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (await Permission.notification.isDenied) {
    await Permission.notification.request();
  }

  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'ongoing_channel',
    'Time Tracker',
    description: 'Shows stopwatch time',
    importance: Importance.high,
  );


  await flutterLocalNotificationsPlugin
    .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
    ?.createNotificationChannel(channel);


  final AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
  final DarwinInitializationSettings initializationSettingsIOS = DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
    notificationCategories: [
      DarwinNotificationCategory(
        'stopwatch_category',
        actions: [
          DarwinNotificationAction.plain('startstop', 'Start/Stop'),
          DarwinNotificationAction.plain('reset', 'Reset'),
        ],
      ),
    ],
  );
  final InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );


  await flutterLocalNotificationsPlugin.initialize(
    settings: initializationSettings, 
    onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    onDidReceiveNotificationResponse: notificationTapBackground,
    );

  await initializeService();
  runApp(const MyApp());
}

Future<void> stopForegroundService() async {
  final service = FlutterBackgroundService();
  if (await service.isRunning()) {
    service.invoke("stopService");
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage()
    );
  }
}

 //notification initialization in the background
Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart, //bg logic entry point
      isForegroundMode: true,
      autoStart: false,
      notificationChannelId: 'ongoing_channel',
      foregroundServiceTypes: [AndroidForegroundType.dataSync],  
    ),
    iosConfiguration: IosConfiguration(),
  );
}



//moved the stopwatch logic here so it can run in background and make life easier instead of having two seperate timers
//but then it made my life harder for ios because ios cant do background services
String formatTime(int milliseconds) {
  int hours = (milliseconds ~/ (1000 * 60 * 60)) % 24;
  int minutes = (milliseconds ~/ (1000 * 60)) % 60;
  int seconds = (milliseconds ~/ 1000) % 60;

  String hoursStr = hours.toString().padLeft(2, '0');
  String minutesStr = minutes.toString().padLeft(2, '0');
  String secondsStr = seconds.toString().padLeft(2, '0');
  return "$hoursStr:$minutesStr:$secondsStr";
}



// middleman to listen for events and update notification content from home.dart
@pragma('vm:entry-point')
void onStart(ServiceInstance service) async { // init/onstart
  if (service is AndroidServiceInstance) {
    await service.setAsForegroundService();
  }

  final stopwatch = Stopwatch();
   Timer? notificationTimer;


  // notification button and app button call
  service.on('toggleStopwatch').listen((event) {
    if (stopwatch.isRunning) {
      stopwatch.stop();
      flutterLocalNotificationsPlugin.cancel(id: 888); 
     // service.stopSelf();
    } else {
      stopwatch.start();
    }

    // tell UI
    service.invoke('timeUpdate', {
      'time': formatTime(stopwatch.elapsed.inMilliseconds),
      'running': stopwatch.isRunning,
    });
  });

  notificationTimer = Timer.periodic(Duration(seconds: 1), (_) async {
    final time =
        formatTime(stopwatch.elapsed.inMilliseconds);

    // update UI
    service.invoke('timeUpdate', {
      'time': time,
      'running': stopwatch.isRunning,
    });

    // update notification
    await flutterLocalNotificationsPlugin.show(
      id: 888,
      title: 'Tracking Your Time',
      body: time,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'ongoing_channel',
          'Time Tracker',
          channelDescription: 'Shows stopwatch time',
          importance: Importance.high,
          priority: Priority.high,
          ongoing: false,
          onlyAlertOnce: true,
          
           visibility: NotificationVisibility.public,
          actions: <AndroidNotificationAction>[
            const AndroidNotificationAction(
              'startstop',
              'Start/Stop',
              showsUserInterface: false, // Controls app open for play/pause
            ),
            const AndroidNotificationAction(
              'reset',
              'Reset',
              showsUserInterface: false, //Controlls app open for reset
            ),
           const AndroidNotificationAction(
              'newtask',
              'New Task',
              showsUserInterface: false,
              inputs: <AndroidNotificationActionInput>[ 
                AndroidNotificationActionInput(
                  label: 'Start Next Task',
                )
              ]
            ) 
          ],
        ),
      ),
    );
  });

  service.on('stopService').listen((event) {
    notificationTimer?.cancel();
    notificationTimer = null;
    flutterLocalNotificationsPlugin.cancel(id: 888);
    service.stopSelf();
  });

  service.on('resetStopwatch').listen((event) {
  stopwatch.reset();
  notificationTimer?.cancel(); 
  notificationTimer = null;
  //stopForegroundService ();
  flutterLocalNotificationsPlugin.cancelAll();

  service.invoke('timeUpdate', {
    'time': formatTime(
      stopwatch.elapsed.inMilliseconds,
    ),
    'running': stopwatch.isRunning,
  });
});
}
