import 'package:flutter/material.dart';
import 'pages/home.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:async';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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

  await initializeService();
  runApp(const MyApp());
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
      initialNotificationTitle: 'Tracking Your Time',
      initialNotificationContent: '00:00:00',
      foregroundServiceTypes: [AndroidForegroundType.dataSync],  
    ),
    iosConfiguration: IosConfiguration(),
  );
}
// middleman to listen for events and update notification content from home.dart
@pragma('vm:entry-point')
void onStart(ServiceInstance service) async{
  if (service is AndroidServiceInstance) {
    await service.setAsForegroundService();
  }

      // const AndroidNotificationChannel channel = AndroidNotificationChannel(
      //   'ongoing_channel', // id
      //   'Time Tracker', 
      //   description: 'Shows stopwatch time',
      //   importance: Importance.low,
      // );

  //     await flutterLocalNotificationsPlugin
  //         .resolvePlatformSpecificImplementation<
  //             AndroidFlutterLocalNotificationsPlugin>()
  //         ?.createNotificationChannel(channel);

  //     await (service as AndroidServiceInstance).setAsForegroundService();
  // }  
   // service.on('setAsForeground').listen((event) {
      //await service.setAsForegroundService();
    //}
   // );

    service.on('setAsBackground').listen((event) {
      if (service is AndroidServiceInstance) {
        service.setAsBackgroundService();
      }
    }
    );
  

  //ui listenting to close the panel
  service.on('stopService').listen((event) {
    service.stopSelf();
  });

  //listen for live string updates from home.dart
  service.on('updateTime').listen((event) {
    if (service is AndroidServiceInstance) {
      service.setForegroundNotificationInfo(
        title: "Tracking Your Time",
        content: event!['time'] ?? '00:00:00',
      );
    }
  });
}
