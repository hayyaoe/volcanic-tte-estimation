//
//  DashboardView.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import SwiftUI

struct DashboardView: View {
    @State private var engine = SeismicEngine()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Top Telemetry Bar
                HStack {
                    StatusHeader(seconds: engine.predictionInSeconds)
                    Spacer()
                    Text("ACTIVITY: \(Int(engine.activityLevel * 100))%")
                        .font(.system(.caption, design: .monospaced))
                }
                .padding()
                .background(.ultraThinMaterial)
                
                ScrollView {
                    VStack(spacing: 16) {
                        // Main Prediction Readout
                        VStack(spacing: 4) {
                            Text("ESTIMATED TIME TO ERUPTION")
                                .font(.caption2).bold().foregroundColor(.secondary)
                            Text(formatSeconds(engine.predictionInSeconds))
                                .font(.system(size: 48, weight: .black, design: .monospaced))
                                .foregroundColor(engine.predictionInSeconds < 1_000_000 ? .red : .primary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 30)
                        .background(RoundedRectangle(cornerRadius: 12).fill(.quaternary.opacity(0.4)))
                        
                        // Live Sensor Grid (Top 4 Sensors for layout)
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            ForEach(0..<10, id: \.self) { i in
                                WaveformView(data: engine.buffer.sensors[i], sensorName: "Sensor \(i+1)")
                            }
                        }
                    }
                    .padding()
                }
                
                // Control Console
                VStack(spacing: 12) {
                    Slider(value: $engine.activityLevel, in: 0...1)
                        .tint(.orange)
                    
                    Button(action: { engine.isRunning ? engine.stop() : engine.start() }) {
                        Text(engine.isRunning ? "TERMINAL STOP" : "INITIALIZE MONITOR")
                            .font(.system(.callout, design: .monospaced)).bold()
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(engine.isRunning ? .red : .blue)
                }
                .padding()
                .background(.ultraThinMaterial)
            }
            .navigationTitle("Volcanic TTE Station")
        }
    }
    
    private func formatSeconds(_ seconds: Double) -> String {
        if seconds <= 0 { return "00:00:00:00" }
        let day = Int(seconds) / 86400
        let hour = (Int(seconds) % 86400) / 3600
        let minute = (Int(seconds) % 3600) / 60
        let second = Int(seconds) % 60
        return String(format: "%02d:%02d:%02d:%02d", day, hour, minute, second)
    }
}
