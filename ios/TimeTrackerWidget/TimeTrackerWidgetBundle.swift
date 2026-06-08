//
//  TimeTrackerWidgetBundle.swift
//  TimeTrackerWidget
//
//  Created by hkhan on 6/3/26.
//

import WidgetKit
import SwiftUI

@main
struct TimeTrackerWidgetBundle: WidgetBundle {
    var body: some Widget {
        TimeTrackerWidget()
        TimeTrackerWidgetControl()
        TimeTrackerWidgetLiveActivity()
    }
}
