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
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(sensorName.uppercased())
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(.orange)
            
            Chart {
                ForEach(Array(data.suffix(1000).enumerated()), id: \.offset) { index, value in
                    AreaMark(
                        x: .value("Time", index),
                        y: .value("Amp", value)
                    )
                    .foregroundStyle(.linearGradient(colors: [.orange.opacity(0.4), .clear],
                                                     startPoint: .top, endPoint: .bottom))
                    
                    LineMark(
                        x: .value("Time", index),
                        y: .value("Amp", value)
                    )
                    .foregroundStyle(.orange)
                }
            }
            // Scale adjusted to prevent clipping at high activity
            .chartYScale(domain: -4000...4000)
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .frame(height: 80)
            .background(Color.black.opacity(0.4))
            .cornerRadius(4)
        }
    }
}
