//
//  SeismicStreamSimulator.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import Foundation
import Observation
import CoreML

@Observable
class SeismicStreamSimulator {
    // The "Live" window the model sees (10 sensors x 60,000 samples)
    var activeBuffer: [[Double]] = Array(repeating: Array(repeating: 0.0, count: 60000), count: 10)
    var predictionSeconds: Double = 0
    var isRunning: Bool = false
    
    private var sourceData: [[Double]] = []
    private var currentIndex = 0
    private var timer: Timer?
    private let windowSize = 60000
    private let stepSize = 500 // How many new samples to "stream" per tick
    
    private let model: VolcanoPredictor20e = {
        let config = MLModelConfiguration()
        config.computeUnits = .all
        return try! VolcanoPredictor20e(configuration: config)
    }()

    func startStreaming(from fileID: String) {
        stopStreaming()
        loadSourceData(fileID: fileID)
        isRunning = true
        
        // Update the "live" feed 10 times per second
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            self.step()
        }
    }

    func stopStreaming() {
        timer?.invalidate()
        isRunning = false
        currentIndex = 0
    }

    private func step() {
        guard currentIndex + stepSize < sourceData[0].count else {
            stopStreaming()
            return
        }

        // 1. Shift the buffer: Drop oldest samples, append newest
        for i in 0..<10 {
            let newSamples = sourceData[i][currentIndex..<(currentIndex + stepSize)]
            activeBuffer[i].removeFirst(stepSize)
            activeBuffer[i].append(contentsOf: newSamples)
        }
        
        currentIndex += stepSize
        
        // 2. Periodic Inference (Don't run every tick to save NPU cycles)
        if currentIndex % 2000 == 0 {
            runInference()
        }
    }

    private func runInference() {
        let normalized = activeBuffer.map { normalize($0) }
        let flatData = normalized.flatMap { $0.map { Float16($0) } }
        
        do {
            let inputArray = try MLShapedArray<Float16>(scalars: flatData, shape: [1, 10, 60000])
            let output = try model.prediction(seismic_signal: inputArray)
            let logPrediction = output.time_to_eruption[0].doubleValue
            
            Task { @MainActor in
                self.predictionSeconds = pow(10, logPrediction) - 1
            }
        } catch {
            print("Inference Failed: \(error)")
        }
    }
    
    private func normalize(_ data: [Double]) -> [Double] {
        guard !data.isEmpty else { return data }
        let mean = data.reduce(0, +) / Double(data.count)
        let sumOfSquareDiff = data.map { pow($0 - mean, 2) }.reduce(0, +)
        let std = sqrt(sumOfSquareDiff / Double(data.count))
        return data.map { ($0 - mean) / (std + 1e-6) }
    }
}
