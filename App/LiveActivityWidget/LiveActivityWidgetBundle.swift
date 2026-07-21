//
//  LiveActivityWidgetBundle.swift
//  LiveActivityWidget
//
//  Created by Eren Pehlivan on 21.07.2026.
//

import WidgetKit
import SwiftUI

@main
struct LiveActivityWidgetBundle: WidgetBundle {
    var body: some Widget {
        LiveActivityWidget()
        LiveActivityWidgetControl()
        LiveActivityWidgetLiveActivity()
    }
}
