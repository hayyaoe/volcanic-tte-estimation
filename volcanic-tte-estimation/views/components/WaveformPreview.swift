//
//  WaveformPreview.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import SwiftUI
import SwiftData

struct WaveformPreview: View {
    let data: [Double]
    
    var body: some View {
        GeometryReader { geo in
            Path { path in
                guard data.count > 0 else { return }
                // Downsample for performance: only draw every 100th point
                let step = 100
                let width = geo.size.width
                let height = geo.size.height
                let midY = height / 2
                
                path.move(to: CGPoint(x: 0, y: midY))
                
                for i in stride(from: 0, to: data.count, by: step) {
                    let x = CGFloat(i) / CGFloat(data.count) * width
                    let y = midY + (CGFloat(data[i]) * midY * 0.8)
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
            .stroke(Color.blue, lineWidth: 1)
        }
        .background(Color.black.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
