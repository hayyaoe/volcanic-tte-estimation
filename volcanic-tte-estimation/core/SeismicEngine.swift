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
    // UI State
    var buffer = SeismicBuffer()
    var predictionInSeconds: Double = 0
    var activityLevel: Double = 0.5
    var isRunning: Bool = false
    var isModelReady: Bool = false
    
    // Internal Logic
    private var timer: Timer?
    private let stepSize = 200
    private var tickCount = 0
    private var model: VolcanoPredictorMultiScale?

    init() {
    }

    func initialize() async {
        guard model == nil else { return }
        
        do {
            let config = MLModelConfiguration()
            // We start with .cpuAndGPU to avoid the strict ANE locking during initial load
            config.computeUnits = .cpuAndGPU
            
            // Swift 6 fix: Since the init is @MainActor, we call it on the MainActor
            // BUT we do it inside a Task so it's scheduled, not executed immediately.
            let result = try await MainActor.run {
                return try VolcanoPredictorMultiScale(configuration: config)
            }
            
            // No need for 'await MainActor.run' here as we are already on the MainActor
            self.model = result
            self.isModelReady = true
            print("Informatics Review: Model linked to Main Actor successfully.")
            
        } catch {
            print("Initialization Error: \(error)")
        }
    }

    func start() {
        guard isModelReady else {
            print("Warning: Engine started before model was ready.")
            return
        }
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.update()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        isRunning = false
    }

    private func update() {
        // Elastic Random Walk simulation
        let newData = DataGenerator.generateTick(stepSize: stepSize, activity: activityLevel)
        
        // Data manipulation (10x60,000 samples)
        for i in 0..<10 {
            // Note: removeFirst is O(N). If UI lags, we must move to a Circular Buffer.
            buffer.sensors[i].removeFirst(stepSize)
            buffer.sensors[i].append(contentsOf: newData[i])
        }
        
        // Inference scheduling: Every 2 seconds
        if tickCount % 20 == 0 {
            runInference()
        }
        tickCount += 1
    }

    private func runInference() {
        guard let activeModel = self.model else { return }
        
        // Capture a snapshot of the buffer to avoid data races during the update
        let currentBuffer = self.buffer.sensors
        
        Task.detached(priority: .userInitiated) {
            do {
                let result = try await InferenceService.predict(buffer: currentBuffer, model: activeModel)
                await MainActor.run {
                    self.predictionInSeconds = result
                }
            } catch {
                print("Inference Task Error: \(error)")
            }
        }
    }
}
