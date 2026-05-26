import 'package:flutter/material.dart'; 
import '../main.dart';
//import main.dart
import 'dart:async';

class HomePage extends StatefulWidget {
  HomePage({super.key});  

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  bool isRunning = false; //variable for start stop button state track
  late Stopwatch stopwatch; //stopwatch variable to track time
  late Timer t; //timer variable to update the UI every second

  @override
  void initState() {
    super.initState();
    stopwatch = Stopwatch();// to fix init error for stopwatch
    t = Timer.periodic(Duration(milliseconds: 30), (timer) {
      setState(() {});
    });
    
  }

  void toggleStopwatch() { //function to switch stopwatch states for stop start button
    if (stopwatch.isRunning) {
      stopwatch.stop();
    } 
    else {
      stopwatch.start();

      };
    
    setState(() { //button state change
      isRunning = !isRunning;
    });
  }

  String formatTime(int milliseconds) { 
    var milli = stopwatch.elapsed.inMilliseconds; //incoming time
    int hours = (milli ~/ (1000 * 60 * 60)) % 24;
    int minutes = (milli ~/ (1000 * 60)) % 60;
    int seconds = (milli ~/ 1000) % 60;

    String hoursStr = hours.toString().padLeft(2, '0');
    String minutesStr = minutes.toString().padLeft(2, '0');
    String secondsStr = seconds.toString().padLeft(2, '0');

    return "$hoursStr:$minutesStr:$secondsStr";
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
              child: Text(formatTime(stopwatch.elapsed.inMilliseconds), style: TextStyle(fontSize: 48)),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
      
                SizedBox(width: 16),
                ElevatedButton(onPressed: () {
                  stopwatch.reset();
                  if (isRunning){ //Fixed a bug where reset would also start stopwatch if stopped 
                    toggleStopwatch();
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