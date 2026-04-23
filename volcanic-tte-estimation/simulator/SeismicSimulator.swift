//
//  SeismicSimulator.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import Foundation
import TabularData
import CoreML
import Observation

@Observable
class SeismicSimulator {
    var currentWindow: [[Double]] = []
    var predictionInSeconds: Double = 0
    var isProcessing: Bool = false
    
    private let model: VolcanoPredictor20e = {
        do {
            let config = MLModelConfiguration()
            config.computeUnits = .all
            return try VolcanoPredictor20e(configuration: config)
        } catch {
            fatalError("Informatics Error: Failed to load CoreML Model")
        }
    }()
    
    func loadAndPredict(fileID: String) {
        isProcessing = true
        guard let path = Bundle.main.path(forResource: fileID, ofType: "csv") else { return }
        
        Task(priority: .userInitiated) {
            do {
                // PHASE 1: Define the Schema BEFORE loading
                var sensorTypes: [String: CSVType] = [:]
                for i in 1...10 {
                    sensorTypes["sensor_\(i)"] = .double
                }
                
                // PHASE 2: Load the Data
                let options = CSVReadingOptions(hasHeaderRow: true)
                let dataframe = try DataFrame(
                    contentsOfCSVFile: URL(fileURLWithPath: path),
                    columns: nil,
                    types: sensorTypes,
                    options: options
                )
                
                // PHASE 3: Extract and Pad
                var sensorsData: [[Double]] = []
                for i in 1...10 {
                    let sensorName = "sensor_\(i)"
                    
                    // Safe check using the columns collection directly
                    if let column = dataframe.columns.first(where: { $0.name == sensorName }) {
                        // Extract and truncate to 60,000 samples
                        let samples = Array(dataframe[sensorName, Double.self].prefix(60000).compactMap { $0 })
                        
                        if samples.count == 60000 {
                            sensorsData.append(normalize(samples))
                        } else {
                            // Pad corrupted sensor
                            print("Informatics Warning: Sensor \(sensorName) corrupted. Padding with zeros.")
                            sensorsData.append(Array(repeating: 0.0, count: 60000))
                        }
                    } else {
                        // Pad missing sensor
                        print("Informatics Warning: Sensor \(sensorName) missing. Padding with zeros.")
                        sensorsData.append(Array(repeating: 0.0, count: 60000))
                    }
                }

                print("Informatics Audit: Successfully ingested \(sensorsData.count) channels (including padding).")
                
                // PHASE 4: Tensor Alignment & Inference
                let flatData = sensorsData.flatMap { $0.map { Float16($0) } }
                let inputArray = MLShapedArray<Float16>(scalars: flatData, shape: [1, 10, 60000])

                let output = try model.prediction(seismic_signal: inputArray)
                
                // Physical Truth: output is MLMultiArray, use .doubleValue
                let logPrediction = output.time_to_eruption[0].doubleValue
                
                await MainActor.run {
                    self.currentWindow = sensorsData
                    // 10^x - 1
                    self.predictionInSeconds = pow(10, logPrediction) - 1
                    self.isProcessing = false
                }
            } catch {
                print("Interface Error: \(error)")
                await MainActor.run { self.isProcessing = false }
            }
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
