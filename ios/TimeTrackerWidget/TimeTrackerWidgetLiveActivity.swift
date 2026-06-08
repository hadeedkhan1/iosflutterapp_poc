import ActivityKit
import WidgetKit
import SwiftUI
//import AppIntents

struct LiveActivitiesAppAttributes: ActivityAttributes, Identifiable { // requred by ActivityKit
  public typealias LiveDeliveryData = ContentState
  public struct ContentState: Codable, Hashable { }
  var id = UUID()
}


struct TimeTrackerWidgetLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: LiveActivitiesAppAttributes.self) { context in
      let sharedDefaults = UserDefaults(suiteName: "group.time_tracker_home") //read data

let startTime = sharedDefaults?.double(
    forKey: context.attributes.prefixedKey("startTime")
) ?? 0

let isRunning = sharedDefaults?.bool(
   forKey: context.attributes.prefixedKey("isRunning")
) ?? false

let startDate = 
Date(
  timeIntervalSince1970: startTime / 1000
  )

VStack (spacing: 16) {

      HStack (spacing: 12) {
        Image(systemName: "timer")
          .foregroundColor(.white)
          if isRunning {
    Text(timerInterval: startDate...Date.distantFuture, countsDown: false)
        .font(.system(size: 20, weight: .bold, design: .monospaced))
        .foregroundColor(.white)
} else {
    Text("Stopped")
        .font(.system(size: 20, weight: .bold, design: .monospaced))
        .foregroundColor(.white)
}
      }
//bad guy
//  if #available(iOS 17.2, *) {
//   HStack(spacing: 16) {
//     Button(intent: StartStopIntent()) {
//       Text(isRunning ? "Stop" : "Start")
//         .font(.caption)
//         .padding(.horizontal, 12)
//         .padding(.vertical, 6)
//         .background(isRunning ? Color.red : Color.green)
//         .foregroundColor(.white)
//         .cornerRadius(8)
//     }
//     .buttonStyle(.plain)
    
//     Button(intent: ResetIntent()) {
//       Text("Reset")
//         .font(.caption)
//         .padding(.horizontal, 12)
//         .padding(.vertical, 6)
//         .background(Color.gray)
//         .foregroundColor(.white)
//         .cornerRadius(8)
//     }
//     .buttonStyle(.plain)
//   }
// }
    Text(isRunning ? "RUNNING: SLB" : "STOPPED") //CHANGE
        .foregroundColor(.yellow)
 }
      .padding()
      .activityBackgroundTint(Color.black)
      .activitySystemActionForegroundColor(Color.white)

    } dynamicIsland: { context in
      let sharedDefaults = UserDefaults(suiteName: "group.time_tracker_home")

let startTime = sharedDefaults?.double(
    forKey: context.attributes.prefixedKey("startTime")
) ?? 0

let isRunning = sharedDefaults?.bool(
   forKey: context.attributes.prefixedKey("isRunning")
) ?? false
      let startDate = Date(timeIntervalSince1970: startTime / 1000)

      return DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          Image(systemName: "timer")
            .foregroundColor(.white)
            .font(.title2)
        }
        DynamicIslandExpandedRegion(.trailing) {
          if isRunning {
    Text(timerInterval: startDate...Date.distantFuture, countsDown: false)
        .font(.system(size: 38, weight: .bold, design: .monospaced))
        .foregroundColor(.white)
} else {
    Text("Stopped")
        .font(.system(size: 38, weight: .bold, design: .monospaced))
        .foregroundColor(.white)
} }
        DynamicIslandExpandedRegion(.bottom) {
            Text("Time Tracker")
                .foregroundColor(.gray)
                .font(.caption)
        }
//good guy
  // HStack(spacing: 16) {
  //   Link(destination: URL(string: "timetracker://startstop")!) {
  //     Text(isRunning ? "Stop" : "Start")
  //       .font(.caption)
  //       .padding(.horizontal, 12)
  //       .padding(.vertical, 6)
  //       .background(isRunning ? Color.red : Color.green)
  //       .foregroundColor(.white)
  //       .cornerRadius(8)
  //   }
  //   Link(destination: URL(string: "timetracker://reset")!) {
  //     Text("Reset")
  //       .font(.caption)
  //       .padding(.horizontal, 12)
  //       .padding(.vertical, 6)
  //       .background(Color.gray)
  //       .foregroundColor(.white)
  //       .cornerRadius(8)
  //   }
  // }

      } compactLeading: {
        Image(systemName: "timer")
          .foregroundColor(.white)
      } compactTrailing: {
    if isRunning {
        Text(timerInterval: startDate...Date.distantFuture, countsDown: false)
            .font(.system(size: 14, weight: .bold, design: .monospaced))
            .foregroundColor(.white)
            .frame(width: 60)
    } else {
        Text("■")
            .foregroundColor(.white)
    }
}
      minimal: {
        Image(systemName: "timer")
          .foregroundColor(.white)
      }
    }
  }
}

extension LiveActivitiesAppAttributes {
  func prefixedKey(_ key: String) -> String {
    return "\(id)_\(key)"
  }
}
