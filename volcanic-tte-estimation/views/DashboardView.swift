//
//  DashboardView.swift
//  volcanic-tte-estimation
//
//  Created by Hayya U on 23/04/26.
//
import SwiftUI
import CoreML

struct DashboardView: View {
    @State private var simulator = SeismicSimulator()
    
    var body: some View {
        VStack(spacing: 24) {
            StatusHeader(seconds: simulator.predictionInSeconds)
            
            Spacer()
            
            VStack(spacing: 8) {
                Text("Estimated Time to Eruption")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Text(formatSeconds(simulator.predictionInSeconds))
                    .font(.system(size: 54, weight: .bold, design: .monospaced))
            }
            .padding(32)
            .background(RoundedRectangle(cornerRadius: 16).fill(.quaternary.opacity(0.5)))
            
            WaveformPreview(data: simulator.currentWindow.first ?? [])
                .frame(height: 120)
                .padding(.horizontal)

            Spacer()
            
            HStack(spacing: 16) {
                ScenarioButton(title: "Stable", id: "356854390", color: .green) {
                    simulator.loadAndPredict(fileID: "356854390")
                }
                ScenarioButton(title: "Monitor", id: "534143403", color: .yellow) {
                    simulator.loadAndPredict(fileID: "534143403")
                }
                ScenarioButton(title: "Critical", id: "775594946", color: .red) {
                    simulator.loadAndPredict(fileID: "775594946")
                }
            }
            .padding(.bottom, 20)
        }
        .padding()
        .overlay {
            if simulator.isProcessing {
                ProgressView("Analyzing Seismic Patterns...")
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(10)
            }
        }
    }
    
    private func formatSeconds(_ seconds: Double) -> String {
        if seconds <= 0 { return "00:00:00" }
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.day, .hour, .minute, .second]
        formatter.unitsStyle = .abbreviated
        return formatter.string(from: seconds) ?? "Calculating..."
    }
}
