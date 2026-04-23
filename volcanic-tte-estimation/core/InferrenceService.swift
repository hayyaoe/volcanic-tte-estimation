//
//  InferrenceService.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import Foundation
import CoreML

struct InferenceService {
    static func predict(buffer: [[Double]], model: VolcanoPredictor20e) throws -> Double {
        // Z-Score Normalization: Essential for 1D-CNN stability
        let normalized = buffer.map { channel in
            let mean = channel.reduce(0, +) / Double(channel.count)
            let std = sqrt(channel.map { pow($0 - mean, 2) }.reduce(0, +) / Double(channel.count))
            return channel.map { ($0 - mean) / (std + 1e-6) }
        }
        
        let flatData = normalized.flatMap { $0.map { Float16($0) } }
        let inputArray = MLShapedArray<Float16>(scalars: flatData, shape: [1, 10, 60000])
        
        let output = try model.prediction(seismic_signal: inputArray)
        let logPrediction = output.time_to_eruption[0].doubleValue
        
        // Physical Transformation: log10 space to seconds
        // Formula: $$10^{log\_tte} - 1$$
        return pow(10, logPrediction) - 1
    }
}
