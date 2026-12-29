import SwiftUI
import AppKit // Needed to control the Dock icon

struct ManageTimersView: View {
    @EnvironmentObject var manager: TimerManager
    @State private var showingAddSheet = false
    
    var body: some View {
        VStack {
            Table($manager.timers) {
                TableColumn("Message / Name") { $timer in
                    TextField("Name", text: $timer.name)
                        .textFieldStyle(.plain)
                        .onSubmit { manager.saveTimers() }
                }
                
                // Editable Duration Column (in Minutes)
                TableColumn("Duration (mins)") { $timer in
                    let minutesBinding = Binding<String>(
                        get: {
                            // Convert saved seconds into minutes for display
                            String(Int($timer.wrappedValue.durationInSeconds / 60))
                        },
                        set: { newValue in
                            // Convert typed minutes back into seconds
                            if let newMins = TimeInterval(newValue), newMins > 0 {
                                let newSeconds = newMins * 60
                                $timer.wrappedValue.durationInSeconds = newSeconds
                                
                                switch $timer.wrappedValue.state {
                                case .running:
                                    // If running, restart with the new duration
                                    $timer.wrappedValue.targetDate = Date().addingTimeInterval(newSeconds)
                                case .paused:
                                    // If paused, update paused remaining time to the new duration
                                    $timer.wrappedValue.pausedRemainingSeconds = newSeconds
                                case .stopped:
                                    break
                                }
                                manager.saveTimers()
                            }
                        }
                    )
                    
                    TextField("Mins", text: minutesBinding)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit { manager.saveTimers() }
                }
                .width(95)
                
                TableColumn("Remaining") { $timer in
                    let item = $timer.wrappedValue
                    switch item.state {
                    case .running:
                        Text(TimerManager.formatTime(item.remainingSeconds()))
                            .monospacedDigit()
                            .foregroundColor(.primary)
                    case .paused:
                        Text("Paused (\(TimerManager.formatTime(item.remainingSeconds())))")
                            .monospacedDigit()
                            .foregroundColor(.orange)
                    case .stopped:
                        Text("Stopped")
                            .foregroundColor(.secondary)
                    }
                }
                
                TableColumn("Repeating") { $timer in
                    Toggle("", isOn: Binding(
                        get: { $timer.wrappedValue.isRecurring },
                        set: { newValue in
                            $timer.wrappedValue.isRecurring = newValue
                            manager.saveTimers()
                        }
                    ))
                }
                .width(70)
                
                TableColumn("Controls") { $timer in
                    let item = $timer.wrappedValue
                    HStack(spacing: 6) {
                        Button {
                            switch item.state {
                            case .running:
                                manager.pauseTimer(id: item.id)
                            case .paused:
                                manager.resumeTimer(id: item.id)
                            case .stopped:
                                manager.startTimer(id: item.id)
                            }
                        } label: {
                            Image(systemName: item.isRunning ? "pause.fill" : "play.fill")
                                .frame(width: 14, height: 14)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .help(item.isRunning ? "Pause timer" : (item.isPaused ? "Resume timer" : "Start timer"))
                        
                        Button {
                            manager.stopTimer(id: item.id)
                        } label: {
                            Image(systemName: "stop.fill")
                                .frame(width: 14, height: 14)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .disabled(item.state == .stopped)
                        .help("Stop timer")
                    }
                }
                .width(85)
                
                TableColumn("") { $timer in
                    Button("Delete") {
                        manager.deleteTimer(id: $timer.wrappedValue.id)
                    }
                }
                .width(65)
            }
            
            HStack {
                Button("Add New Timer") {
                    showingAddSheet = true
                }
                
                Spacer()
                
                if manager.hasRunningTimers {
                    Button {
                        manager.pauseAllTimers()
                    } label: {
                        Label("Pause All", systemImage: "pause.fill")
                    }
                } else if manager.hasPausedTimers {
                    Button {
                        manager.resumeAllTimers()
                    } label: {
                        Label("Resume All", systemImage: "play.fill")
                    }
                } else {
                    Button {
                        manager.pauseAllTimers()
                    } label: {
                        Label("Pause All", systemImage: "pause.fill")
                    }
                    .disabled(true)
                }
            }
            .padding()
        }
        .frame(minWidth: 750, minHeight: 400)
        .sheet(isPresented: $showingAddSheet) {
            AddTimerSheet(manager: manager)
        }
        // NEW: Dynamic Dock Icon Logic
        .onAppear {
            // Show the app in the Dock and App Switcher (Cmd+Tab)
            NSApp.setActivationPolicy(.regular)
            NSApplication.shared.applicationIconImage = createEmojiIcon(emoji: "⏰")
        }
        .onDisappear {
            // Hide the app from the Dock and go back to Menu Bar only
            NSApp.setActivationPolicy(.accessory)
        }
    }
}

// The sub-view for creating a new timer
struct AddTimerSheet: View {
    @ObservedObject var manager: TimerManager
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var amount: String = "20"
    @State private var unit: TimeUnit = .minutes
    @State private var isRecurring = false
    
    enum TimeUnit: String, CaseIterable, Identifiable {
        case minutes = "Minutes"
        case hours = "Hours"
        var id: Self { self }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Configure Timer").font(.headline)
            
            Form {
                TextField("Message to display", text: $name)
                    .textFieldStyle(.roundedBorder)
                
                LabeledContent("Duration") {
                    HStack {
                        TextField("", text: $amount)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 60)
                        
                        Picker("", selection: $unit) {
                            ForEach(TimeUnit.allCases) { u in
                                Text(u.rawValue).tag(u)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 100)
                    }
                }
                
                Toggle("Repeat automatically", isOn: $isRecurring)
            }
            
            HStack {
                Button("Cancel") { dismiss() }
                Spacer()
                Button("Save Timer") {
                    guard let val = Double(amount), val > 0, !name.isEmpty else { return }
                    let totalSeconds = unit == .hours ? (val * 3600) : (val * 60)
                    
                    let newTimer = TimerItem(
                        name: name,
                        targetDate: Date().addingTimeInterval(totalSeconds),
                        isRecurring: isRecurring,
                        durationInSeconds: totalSeconds,
                        isEnabled: true
                    )
                    manager.timers.append(newTimer)
                    manager.saveTimers()
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .disabled(name.isEmpty || Double(amount) == nil)
            }
        }
        .padding()
        .frame(width: 350)
    }
}
