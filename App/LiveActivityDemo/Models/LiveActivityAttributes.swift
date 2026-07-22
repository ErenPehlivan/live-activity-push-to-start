//
//  LiveActivityAttributes.swift
//  LiveActivityDemo
//
//  Created by Eren Pehlivan on 22.07.2026.
//

import Foundation
import ActivityKit

struct LiveActivityAttributes: ActivityAttributes {
    var lineName: String
    var stops: [String]
    
    struct ContentState: Codable, Hashable {
        var currentStopIndex: Int
        var progressToNextStop: Double
        var estimatedMinutes: Int
    }
    
}
