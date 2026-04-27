//
//  DataGenerator.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import Foundation

struct DataGenerator {
    static var lastValues: [Double] = Array(repeating: 0.0, count: 10)
    static var phase: Double = 0.0
    static var burstRemaining: [Int] = Array(repeating: 0, count: 10)
    static var burstAmp: [Double] = Array(repeating: 0.0, count: 10)

    static func generateTick(stepSize: Int, activity: Double) -> [[Double]] {
        var tickData: [[Double]] = []
        let energyFactor = pow(activity, 4) // More aggressive non-linearity
        
        // Lower frequency to prevent visual aliasing and match LP-events
        let baseFreq = 0.02 + (energyFactor * 0.08)
        let swarmChance = energyFactor * 0.02
        
        for i in 0..<10 {
            var channel: [Double] = []
            var current = lastValues[i]
            
            for _ in 0..<stepSize {
                // LAYER A: Lower Frequency Harmonic Tremor
                let harmonic = sin(phase) * (energyFactor * 8000)
                
                // LAYER B: Clustered Fracture (Swarm) Logic
                // Instead of 1 sample spikes, we create 'packets' of energy
                if burstRemaining[i] > 0 {
                    let impact = Double.random(in: -1.0...1.0) * burstAmp[i]
                    current += impact
                    burstRemaining[i] -= 1
                } else if Double.random(in: 0...1) < swarmChance {
                    // Trigger a new burst (Earthquake)
                    burstRemaining[i] = Int.random(in: 10...50)
                    burstAmp[i] = Double.random(in: 10000...28000) * energyFactor
                }
                
                // LAYER C: High-frequency 'Screaming' jitter
                let jitter = Double.random(in: -100...100) * (1 + energyFactor * 10)
                
                let elasticity = -current * 0.25
                current += harmonic + jitter + elasticity
                
                // SATURATION: Hard clip to simulate sensor limit
                current = max(min(current, 32767), -32768)
                
                channel.append(current)
                phase += baseFreq
            }
            lastValues[i] = current
            tickData.append(channel)
        }
        return tickData
    }
}
