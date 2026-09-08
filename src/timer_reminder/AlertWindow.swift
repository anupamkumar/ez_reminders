import SwiftUI
import AppKit
import Combine

struct AlertPopUpView: View {
    @ObservedObject var manager: AlertWindowManager
    
    // Retained your custom settings from the original AlertView
    @AppStorage("primaryColorHex") private var primaryColorHex = "#FF0000"
    @AppStorage("secondaryColorHex") private var secondaryColorHex = "#FFFF00"
    @AppStorage("flashFrequency") private var flashFrequency = 500
    @AppStorage("buttonDelay") private var buttonDelay = 10
    
    @State private var countdown = 0
    @State private var isFlashing = false
    
    let tickTimer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Text("⏰")
                    .font(.title)
                Text(manager.missedTimers.count > 1 ? "You missed the following reminders:" : "Reminder Alert")
                    .font(.headline)
                    .fontWeight(.bold)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // The new dynamic bullet list
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(manager.missedTimers.enumerated()), id: \.offset) { _, timerName in
                        HStack(alignment: .top, spacing: 8) {
                            Text("•")
                                .font(.body)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                            Text(timerName)
                                .font(.body)
                                .lineLimit(2)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 4)
            }
            .frame(maxHeight: 140)
            
            HStack {
                Spacer()
                // Re-integrated your custom delay logic
                Button(countdown > 0 ? "Wait... \(countdown) seconds" : "OK") {
                    manager.dismissAlert()
                }
                .disabled(countdown > 0)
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
            countdown = buttonDelay
            let duration = Double(flashFrequency) / 1000.0
            withAnimation(Animation.easeInOut(duration: duration).repeatForever()) {
                isFlashing.toggle()
            }
        }
        .onReceive(tickTimer) { _ in
            if countdown > 0 {
                countdown -= 1
            }
        }
    }
}
