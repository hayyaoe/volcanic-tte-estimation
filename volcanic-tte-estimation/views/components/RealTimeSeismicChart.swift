//
//  RealTimeSeismicChart.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import Foundation
import Charts
import SwiftUI

struct RealTimeSeismicChart: View {
    let data: [Double] // The last 1000 samples from sensor_1
    
    var body: some View {
        Chart {
            ForEach(Array(data.enumerated()), id: \.offset) { index, value in
                LineMark(
                    x: .value("Time", index),
                    y: .value("Amplitude", value)
                )
                .foregroundStyle(.orange)
            }
        }
        .chartYScale(domain: -3...3) // Fixed scale for normalized data
        .frame(height: 200)
        .background(.black.opacity(0.8))
        .cornerRadius(8)
    }
}
