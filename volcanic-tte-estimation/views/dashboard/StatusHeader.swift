//
//  StatusHeader.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import SwiftUI

struct StatusHeader: View {
    let seconds: Double
    
    private var risk: (text: String, color: Color) {
        if seconds <= 0 { return ("CALIBRATING", .gray) }
        if seconds < 86400 * 7 { return ("CRITICAL", .red) }      // 1 Week
        if seconds < 86400 * 30 { return ("WARNING", .orange) }   // 1 Month
        return ("STABLE", .green)
    }
    
    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(risk.color)
                .frame(width: 10, height: 10)
            
            Text(risk.text)
                .font(.system(.caption, design: .monospaced))
                .fontWeight(.bold)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(risk.color.opacity(0.2))
        .cornerRadius(4)
    }
}
