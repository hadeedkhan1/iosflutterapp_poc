import AppIntents
import ActivityKit

@available(iOS 17.2, *)
struct StartStopIntent: LiveActivityIntent {
  static var title: LocalizedStringResource = "Start/Stop Stopwatch"
  
  func perform() async throws -> some IntentResult {
 
    let defaults = UserDefaults(suiteName: "group.time_tracker_home")!
    let isRunning = defaults.bool(forKey: "global_isRunning")
    defaults.set(!isRunning, forKey: "global_isRunning")
    defaults.set(Date().timeIntervalSince1970 * 1000, forKey: "global_startTime")
    return .result()
  }
}

@available(iOS 17.2, *)
struct ResetIntent: LiveActivityIntent {
  static var title: LocalizedStringResource = "Reset Stopwatch"
  
  func perform() async throws -> some IntentResult {
    let defaults = UserDefaults(suiteName: "group.time_tracker_home")!
    defaults.set(false, forKey: "global_isRunning")
    defaults.set(0.0, forKey: "global_startTime")
    return .result()
  }
}