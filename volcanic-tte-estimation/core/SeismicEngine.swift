//
//  SeismicEngine.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import Foundation
import Observation
import CoreML

@Observable
class SeismicEngine {
    var buffer = SeismicBuffer()
    var predictionInSeconds: Double = 0
    var activityLevel: Double = 0.5
    var isRunning: Bool = false
    
    private var timer: Timer?
    private let stepSize = 200 // Slowed down for visual clarity
    private var tickCount = 0
    
    private let model: VolcanoPredictor20e = {
        let config = MLModelConfiguration()
        config.computeUnits = .all
        return try! VolcanoPredictor20e(configuration: config)
    }()

    func start() {
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            self.update()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        isRunning = false
    }

    private func update() {
        // Use the Elastic Random Walk for better Signal-to-Noise Ratio
        let newData = DataGenerator.generateTick(stepSize: stepSize, activity: activityLevel)
        
        for i in 0..<10 {
            buffer.sensors[i].removeFirst(stepSize)
            buffer.sensors[i].append(contentsOf: newData[i])
        }
        
        // Run inference every 2 seconds (20 ticks at 0.1s interval)
        if tickCount % 20 == 0 {
            runInference()
        }
        tickCount += 1
    }

    private func runInference() {
        // Run on background thread to prevent UI stutter
        Task.detached(priority: .userInitiated) {
            do {
                let result = try await InferenceService.predict(buffer: self.buffer.sensors, model: self.model)
                await MainActor.run {
                    self.predictionInSeconds = result
                }
            } catch {
                print("Inference Error: \(error)")
            }
        }
    }
}
