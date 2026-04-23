//
//  DataGenerator.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import Foundation

struct DataGenerator {
    static var lastValues: [Double] = Array(repeating: 0.0, count: 10)

    static func generateTick(stepSize: Int, activity: Double) -> [[Double]] {
        var tickData: [[Double]] = []
        for i in 0..<10 {
            var channel: [Double] = []
            var current = lastValues[i]
            
            for _ in 0..<stepSize {
                // Stochastic drift scaled by activity
                let drift = Double.random(in: -30...30) * (1.0 + activity * 10)
                // Return to baseline (elasticity)
                let elasticity = -current * 0.1
                
                current += drift + elasticity
                channel.append(current)
            }
            lastValues[i] = current
            tickData.append(channel)
        }
        return tickData
    }
}
