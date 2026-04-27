//
//  WaveformView.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import SwiftUI
import Charts

struct WaveformView: View {
    let data: [Double]
    let sensorName: String
    
    // Technical Adjustment:
    // We increase windowSize for more history, but plot fewer points.
    private let historySize = 20000
    private let downsampleFactor = 20
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(sensorName.uppercased())
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(.orange)
            
            Chart {
                // We take a large slice of history and downsample it
                // using a stride to keep rendering efficient.
                let visualData = Array(data.suffix(historySize))
                
                ForEach(Array(stride(from: 0, to: visualData.count, by: downsampleFactor)), id: \.self) { index in
                    let value = visualData[index]
                    LineMark(
                        x: .value("Time", index),
                        y: .value("Amp", value)
                    )
                    .foregroundStyle(.orange)
                    .lineStyle(StrokeStyle(lineWidth: 1.5))
                }
            }
            .chartYScale(domain: -32000...32000)
            .chartXAxis(.hidden)
            .chartYAxis {
                AxisMarks(values: .automatic(desiredCount: 3)) {
                    AxisGridLine().foregroundStyle(.orange.opacity(0.1))
                }
            }
            .frame(height: 300)
            .background(Color.black.opacity(0.6))
            .cornerRadius(8)
            .border(Color.orange.opacity(0.3), width: 1)
        }
    }
}
