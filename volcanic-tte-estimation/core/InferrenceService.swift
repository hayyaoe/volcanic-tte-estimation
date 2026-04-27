//
//  InferrenceService.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import Foundation
import CoreML

struct InferenceService {
    /// Predicts time to eruption from raw seismic data.
    /// - Parameters:
    ///   - buffer: Raw sensor data [10 channels][60,000 samples].
    ///             Do not normalize before passing.
    ///   - model: The compiled VolcanoPredictorMultiScale instance.
    /// - Returns: Predicted seconds until eruption.
    static func predict(buffer: [[Double]], model: VolcanoPredictorMultiScale) throws -> Double {
        // 1. Validation: Ensure the buffer matches the model's 10x60000 requirement
        guard buffer.count == 10, buffer.allSatisfy({ $0.count == 60000 }) else {
            throw NSError(domain: "InferenceService", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid buffer shape. Expected 10x60000."])
        }
        
        // 2. Data Flattening
        // We use Float32 to match the PyTorch training precision and ensure parity.
        let flatData = buffer.flatMap { channel in
            channel.map { Float16($0) }
        }
        
        // 3. Create the ShapedArray
        // CoreML expects [Batch, Channels, Samples]
        let inputArray = MLShapedArray<Float16>(scalars: flatData, shape: [1, 10, 60000])
        
        // 4. Run Inference
        let output = try model.prediction(seismic_signal: inputArray)
        
        // 5. Physical Transformation
        // The model outputs log10(seconds + 1). We reverse this here.
        let logPrediction = output.time_to_eruption[0].doubleValue
        
        // Formula: $$10^{y} - 1$$
        let seconds = pow(10, logPrediction) - 1
        
        return seconds
    }
}
