//
//  StatusHeader.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import SwiftUI
struct StatusHeader: View {
    let seconds: Double
    
    // Logic: Map physical seconds to Risk Categories
    private var riskStatus: (text: String, color: Color) {
        if seconds <= 0 {
            return ("STANDBY", .gray)
        } else if seconds < 1_000_000 {
            return ("CRITICAL: IMMEDIATE RISK", .red)
        } else if seconds < 25_000_000 {
            return ("MONITOR: ACTIVE ACTIVITY", .yellow)
        } else {
            return ("STABLE: LOW ACTIVITY", .green)
        }
    }
    
    var body: some View {
        HStack {
            Circle()
                .fill(riskStatus.color)
                .frame(width: 12, height: 12)
                
            Text(riskStatus.text)
                .font(.system(.headline, design: .rounded))
                .fontWeight(.bold)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 20)
        .background(riskStatus.color.opacity(0.15))
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(riskStatus.color.opacity(0.3), lineWidth: 1)
        )
    }
}
