//
//  VolcanicEvent.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import Foundation
import SwiftData

@Model
class VolcanicEvent {
    var timestamp: Date
    var predictionSeconds: Double
    var riskLevel: String
    var sensorID: String
    
    init(timestamp: Date, predictionSeconds: Double, riskLevel: String, sensorID: String) {
        self.timestamp = timestamp
        self.predictionSeconds = predictionSeconds
        self.riskLevel = riskLevel
        self.sensorID = sensorID
    }
}
