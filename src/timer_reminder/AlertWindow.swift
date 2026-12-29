import SwiftUI
import AppKit
import Combine

struct AlertPopUpView: View {
    @ObservedObject var manager: AlertWindowManager
    
    // Retained your custom settings from the original AlertView
    @AppStorage("primaryColorHex") private var primaryColorHex = "#FF0000"
    @AppStorage("secondaryColorHex") private var secondaryColorHex = "#FFFF00"
    @AppStorage("flashFrequency") private var flashFrequency = 500
    
    @State private var isFlashing = false
    
    let tickTimer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Text("⏰")
                    .font(.title)
                Text(manager.totalMissedCount > 1 ? "You missed the following reminders:" : "Reminder Alert")
                    .font(.headline)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            
            // Grouped bullet list with per-timer trigger counter badge
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(manager.missedTimers) { entry in
                        HStack(alignment: .center, spacing: 8) {
                            Text("•")
                                .font(.body)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                            Text(entry.name)
                                .font(.body)
                                .fontWeight(.medium)
                                .lineLimit(2)
                            
                            if entry.count >= 2 {
                                Spacer(minLength: 8)
                                
                                Text("×\(entry.count)")
                                    .font(.callout.monospacedDigit().weight(.bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(
                                        Capsule()
                                            .fill(.black.opacity(0.65))
                                    )
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
            }
            .frame(maxHeight: 140)
            
            HStack {
                Spacer()
                // Cooldown resets automatically on manager whenever a new timer fires
                Button(manager.countdown > 0 ? "Wait... \(manager.countdown) seconds" : "OK") {
                    manager.dismissAlert()
                }
                .disabled(manager.countdown > 0)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                Spacer()
            }
        }
        .padding(20)
        .frame(width: 380, height: 260)
        // Re-integrated your flashing background
        .background(isFlashing ? Color(hex: primaryColorHex) : Color(hex: secondaryColorHex))
        .onAppear {
            let duration = Double(flashFrequency) / 1000.0
            withAnimation(Animation.easeInOut(duration: duration).repeatForever()) {
                isFlashing.toggle()
            }
        }
        .onReceive(tickTimer) { _ in
            if manager.countdown > 0 {
                manager.countdown -= 1
            }
        }
    }
}
