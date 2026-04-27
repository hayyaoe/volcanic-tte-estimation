//
//  DashboardView.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//

import SwiftUI


struct DashboardView: View {
    @State private var engine = SeismicEngine()
    @State private var selectedSensor = 0 // NEW: Track active sensor
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if engine.isModelReady {
                    VStack(spacing: 0) {
                        // Top Telemetry Bar
                        HStack {
                            StatusHeader(seconds: engine.predictionInSeconds)
                            Spacer()
                            Text("ACTIVE: SENSOR \(selectedSensor + 1)")
                                .font(.system(.caption, design: .monospaced))
                                .foregroundColor(.orange)
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        
                        ScrollView {
                            VStack(spacing: 24) {
                                // 1. Main Prediction Readout
                                VStack(spacing: 4) {
                                    Text("ESTIMATED TIME TO ERUPTION")
                                        .font(.caption2).bold().foregroundColor(.secondary)
                                    
                                    Text(formatSeconds(engine.predictionInSeconds))
                                        .font(.system(size: 48, weight: .black, design: .monospaced))
                                        // Dynamic color based on geological risk tiers
                                        .foregroundColor(tteStatusColor(seconds: engine.predictionInSeconds))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 30)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(tteStatusColor(seconds: engine.predictionInSeconds).opacity(0.1))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(tteStatusColor(seconds: engine.predictionInSeconds).opacity(0.3), lineWidth: 1)
                                )
                                
                                // 2. Solo High-Fidelity Monitor
                                WaveformView(data: engine.buffer.sensors[selectedSensor],
                                             sensorName: "PRIMARY OSCILLOSCOPE - SENSOR \(selectedSensor + 1)")
                                    .frame(height: 400) // Increased height for the single monitor
                                
                                // 3. Sensor Selector (Segmented Control)
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("CHANNEL SELECT")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(.secondary)
                                    
                                    Picker("Sensor", selection: $selectedSensor) {
                                        ForEach(0..<10, id: \.self) { i in
                                            Text("\(i + 1)").tag(i)
                                        }
                                    }
                                    .pickerStyle(.segmented)
                                }
                                .padding(.top, 10)
                            }
                            .padding()
                        }
                        
                        // Control Console
                        VStack(spacing: 12) {
                            HStack {
                                Text("SIMULATED MAGMA ACTIVITY")
                                    .font(.system(size: 10, design: .monospaced))
                                Spacer()
                                Text("\(Int(engine.activityLevel * 100))%")
                                    .font(.system(size: 10, design: .monospaced))
                            }
                            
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
                } else {
                    ProgressView("HYDRATING NEURAL ENGINE...")
                        .font(.system(.caption, design: .monospaced))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle("Volcanic TTE Station")
        }
        .task {
            await engine.initialize()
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
    
    private func tteStatusColor(seconds: Double) -> Color {
        if seconds < 86400 * 10  {
            return .red
        }
        else if seconds < 86400 * 30  {
            return .orange
        }
        else {
            return .primary
        }
    }
}
