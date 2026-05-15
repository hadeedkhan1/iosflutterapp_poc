import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:live_activities/live_activities.dart';
import 'package:live_activities/models/url_scheme_data.dart';
import 'package:home_widget/home_widget.dart';


class ElapsedTime {
  final int hundreds;
  final int seconds;
  final int minutes;
  final int hours;

  ElapsedTime({
    this.hundreds = 0,
    this.seconds = 0,
    this.minutes = 0,
    this.hours = 0,
  });
}

class Dependencies {

  final List<ValueChanged<ElapsedTime>> timerListeners = <ValueChanged<ElapsedTime>>[];
  final Stopwatch stopwatch = Stopwatch();
  final int timerMillisecondsRefreshRate = 10;
  final String appGroupId = 'group.time_tracker.live_activity';
  final String iOSWidgetName = 'TimeWidgets';
  final String androidWidgetName = 'TimeWidget';
}

class TimerPage extends StatefulWidget {
  const TimerPage({super.key});


  @override
  TimerPageState createState() => TimerPageState();
}

class TimerPageState extends State<TimerPage> {
  final Dependencies dependencies = Dependencies();
  final LiveActivities liveActivitiesPlugin = LiveActivities();
  StreamSubscription<UrlSchemeData>? urlSchemeSubscription;
  bool supportsLiveActivities = false;
  String? latestActivityId;

  
  @override
  void initState() {
    // Web based platforms do not handle the Platform.is____ so we have to ensure it is not web before running those
    supportsLiveActivities = !kIsWeb && (Platform.isAndroid || Platform.isIOS);
    if (supportsLiveActivities)
    {
      liveActivitiesPlugin.init(
        appGroupId: dependencies.appGroupId,
        urlScheme: 'la'
      );
      
      HomeWidget.setAppGroupId(dependencies.appGroupId);
      HomeWidget.saveWidgetData<String>('time', "00:00:00");
      HomeWidget.updateWidget(
        iOSName: dependencies.iOSWidgetName,
        androidName: dependencies.androidWidgetName,
      );
    }
    super.initState();
  }

  void leftButtonPressed() {
    setState(() {
      if (dependencies.stopwatch.isRunning) {
        // Lap
        print("${dependencies.stopwatch.elapsedMilliseconds}");
      } else {
        // Reset
        dependencies.stopwatch.reset();
        if (supportsLiveActivities && latestActivityId != null)
        {
          liveActivitiesPlugin.endAllActivities();
          latestActivityId = null;
        }
      }
    });
  }

  Future<void> rightButtonPressed() async {
    String? activityId = latestActivityId;
    if (supportsLiveActivities && latestActivityId == null)
    {
      final Map<String, String> activityModel = {
        'hours': '00',
        'minutes': '00',
        'seconds': '00',
      };

      activityId = await liveActivitiesPlugin.createActivity(DateTime.now().millisecondsSinceEpoch.toString(), activityModel);
    }
    setState(() {
      if (dependencies.stopwatch.isRunning) {
        // Stop
        dependencies.stopwatch.stop();
      } else {
        // Start
        latestActivityId = activityId;
        dependencies.stopwatch.start();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(
          child: TimerText(dependencies: dependencies, liveActivitiesPlugin: liveActivitiesPlugin, latestActivityId: latestActivityId, supportsLiveActivities: supportsLiveActivities),
        ),
        Expanded(
          flex: 0,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 50.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                SizedBox(
                  width: 150.0,
                  height: 50.0,
                  child: ElevatedButton(
                    onPressed: leftButtonPressed, 
                    child: Text(
                      dependencies.stopwatch.isRunning ? "lap" : "reset",
                      style: TextStyle(
                        fontSize: 24,
                        color: Colors.blue,
                        fontWeight: FontWeight.bold
                      ),
                    )
                  )
                ),
                SizedBox(
                  width: 150.0,
                  height: 50.0,
                  child: ElevatedButton(
                    onPressed: rightButtonPressed, 
                    child: Text(
                      dependencies.stopwatch.isRunning ? "stop" : "start",
                      style: TextStyle(
                        fontSize: 24,
                        color: Colors.blue,
                        fontWeight: FontWeight.bold
                      ),
                    )
                  )
                ),
                
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class TimerText extends StatefulWidget {
  const TimerText({super.key, required this.dependencies, required this.liveActivitiesPlugin, this.latestActivityId, required this.supportsLiveActivities});
  final Dependencies dependencies;
  final LiveActivities liveActivitiesPlugin;
  final String? latestActivityId;
  final bool supportsLiveActivities;

  @override
  TimerTextState createState() => TimerTextState();
}

class TimerTextState extends State<TimerText> {
  Timer? timer;
  int milliseconds = 0;
  int lastActivityUpdate = 0;

  @override
  void initState() {
    timer = Timer.periodic(Duration(milliseconds: widget.dependencies.timerMillisecondsRefreshRate), callback);
    super.initState();
  }

  @override
  void dispose() {
    timer?.cancel();
    timer = null;
    if (widget.supportsLiveActivities)
    {
      widget.liveActivitiesPlugin.dispose();
    }
    super.dispose();
  }

  void callback(Timer timer) {
    if (milliseconds != widget.dependencies.stopwatch.elapsedMilliseconds) {
      milliseconds = widget.dependencies.stopwatch.elapsedMilliseconds;
      final int hundreds = (milliseconds / 10).truncate();
      final int seconds = (hundreds / 100).truncate();
      final int minutes = (seconds / 60).truncate();
      final int hours = (minutes / 60).truncate();
      final ElapsedTime elapsedTime = ElapsedTime(
        hundreds: hundreds,
        seconds: seconds,
        minutes: minutes,
        hours: hours,
      );
      for (final listener in widget.dependencies.timerListeners) {
        listener(elapsedTime);
      }
      
      if (widget.supportsLiveActivities && widget.latestActivityId != null && (widget.dependencies.stopwatch.elapsedMilliseconds - lastActivityUpdate) > 200)
      {
        lastActivityUpdate = widget.dependencies.stopwatch.elapsedMilliseconds;
        var secStr = (seconds % 60).toString().padLeft(2, '0');
        var minStr = (minutes % 60).toString().padLeft(2, '0');
        var hrStr = (hours % 60).toString().padLeft(2, '0');
        final Map<String, String> activityModel = {
          'minutes': minStr,
          'seconds': secStr,
          'hours': hrStr,
        };
        widget.liveActivitiesPlugin.updateActivity(widget.latestActivityId!, activityModel);
        HomeWidget.saveWidgetData<String>('time', "$hrStr:$minStr:$secStr");
        HomeWidget.updateWidget(
          iOSName: widget.dependencies.iOSWidgetName,
          androidName: widget.dependencies.androidWidgetName,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.contain,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
            RepaintBoundary(
              child: HMSTime(dependencies: widget.dependencies)
            ),
            RepaintBoundary(
              child: Hundreds(dependencies: widget.dependencies)
            ),
        ],
      ),
    );
  }
}

class HMSTime extends StatefulWidget {
  const HMSTime({super.key, required this.dependencies});
  final Dependencies dependencies;

  @override
  HMSTimeState createState() => HMSTimeState();
}

class HMSTimeState extends State<HMSTime> {
  int minutes = 0;
  int seconds = 0;
  int hours = 0;

  @override
  void initState() {
    widget.dependencies.timerListeners.add(onTick);
    super.initState();
  }

  void onTick(ElapsedTime elapsed) {
    if (elapsed.minutes != minutes || elapsed.seconds != seconds || elapsed.hours != hours) {
      setState(() {
        minutes = elapsed.minutes;
        seconds = elapsed.seconds;
        hours = elapsed.hours;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    String minutesStr = (minutes % 60).toString().padLeft(2, '0');
    String secondsStr = (seconds % 60).toString().padLeft(2, '0');
    String hoursStr = (hours % 60).toString().padLeft(2, '0');
    return Text('$hoursStr:$minutesStr:$secondsStr.');
  }
}

class Hundreds extends StatefulWidget {
  const Hundreds({super.key, required this.dependencies});
  final Dependencies dependencies;

  @override
  HundredsState createState() => HundredsState();
}

class HundredsState extends State<Hundreds> {
  int hundreds = 0;

  @override
  void initState() {
    widget.dependencies.timerListeners.add(onTick);
    super.initState();
  }

  void onTick(ElapsedTime elapsed) {
    if (elapsed.hundreds != hundreds) {
      setState(() {
        hundreds = elapsed.hundreds;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    String hundredsStr = (hundreds % 100).toString().padLeft(2, '0');
    return Text(hundredsStr);
  }
}