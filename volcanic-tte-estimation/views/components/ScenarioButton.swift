//
//  ScenarioButton.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//
import SwiftUI

struct ScenarioButton: View {
    let title: String
    let id: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(title)
                    .fontWeight(.semibold)
                Text("ID: \(id)")
                    .font(.caption2)
                    .opacity(0.7)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
        .buttonStyle(.bordered)
        .tint(color)
        .controlSize(.large)
    }
}
