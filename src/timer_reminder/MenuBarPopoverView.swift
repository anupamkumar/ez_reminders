import SwiftUI
import AppKit

struct MenuBarPopoverView: View {
    @EnvironmentObject var manager: TimerManager
    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header
            HStack {
                Text("⏰ EZ-Reminders")
                    .font(.headline)
                
                Spacer()
                
                if !manager.timers.isEmpty {
                    bulkActionButton
                }
            }
            
            Divider()
            
            // Timer Rows
            if manager.timers.isEmpty {
                VStack(spacing: 4) {
                    Text("No timers configured")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("Click Manage Timers to add one.")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            } else if manager.timers.count > 6 {
                ScrollView {
                    timerRows
                }
                .frame(height: 280)
            } else {
                timerRows
            }
            
            Divider()
            
            // Footer Actions
            HStack {
                Button {
                    dismiss()
                    NSApp.activate(ignoringOtherApps: true)
                    openWindow(id: "manageTimers")
                } label: {
                    Label("Manage Timers...", systemImage: "slider.horizontal.3")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                
                Spacer()
                
                Button {
                    NSApplication.shared.terminate(nil)
                } label: {
                    Text("Quit")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding(12)
        .frame(width: 380)
    }
    
    private var sortedTimers: [TimerItem] {
        manager.timers.sorted { lhs, rhs in
            stateSortPriority(for: lhs.state) < stateSortPriority(for: rhs.state)
        }
    }
    
    private func stateSortPriority(for state: TimerItem.State) -> Int {
        switch state {
        case .running:
            return 0
        case .paused:
            return 1
        case .stopped:
            return 2
        }
    }
    
    private var timerRows: some View {
        VStack(spacing: 6) {
            ForEach(sortedTimers) { timer in
                TimerPopoverRow(timer: timer, manager: manager)
            }
        }
    }
    
    @ViewBuilder
    private var bulkActionButton: some View {
        if manager.hasRunningTimers {
            Button {
                manager.pauseAllTimers()
            } label: {
                Label("Pause All", systemImage: "pause.fill")
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        } else if manager.hasPausedTimers {
            Button {
                manager.resumeAllTimers()
            } label: {
                Label("Resume All", systemImage: "play.fill")
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        } else {
            Button {
                manager.pauseAllTimers()
            } label: {
                Label("Pause All", systemImage: "pause.fill")
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(true)
        }
    }
}

private struct TimerPopoverRow: View {
    let timer: TimerItem
    @ObservedObject var manager: TimerManager
    
    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(timer.name)
                    .font(.system(.body, weight: .medium))
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .help(timer.name)
                
                HStack(spacing: 5) {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 6, height: 6)
                    
                    Text(statusSubtitle)
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(timer.isPaused ? .orange : .secondary)
                }
            }
            
            Spacer(minLength: 4)
            
            HStack(spacing: 5) {
                Button {
                    switch timer.state {
                    case .running:
                        manager.pauseTimer(id: timer.id)
                    case .paused:
                        manager.resumeTimer(id: timer.id)
                    case .stopped:
                        manager.startTimer(id: timer.id)
                    }
                } label: {
                    Image(systemName: timer.isRunning ? "pause.fill" : "play.fill")
                        .frame(width: 12, height: 12)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .help(timer.isRunning ? "Pause timer" : (timer.isPaused ? "Resume timer" : "Start timer"))
                
                Button {
                    manager.stopTimer(id: timer.id)
                } label: {
                    Image(systemName: "stop.fill")
                        .frame(width: 12, height: 12)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .disabled(timer.state == .stopped)
                .help("Stop timer")
                
                Button {
                    manager.toggleRepeat(id: timer.id)
                } label: {
                    Image(systemName: "repeat")
                        .foregroundStyle(timer.isRecurring ? .red : .secondary.opacity(0.45))
                        .frame(width: 12, height: 12)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .help(timer.isRecurring ? "Repeating enabled (click to disable)" : "Repeat disabled (click to repeat)")
                
                Button(role: .destructive) {
                    manager.deleteTimer(id: timer.id)
                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(.red)
                        .frame(width: 12, height: 12)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .help("Delete timer")
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(.quaternary.opacity(0.5))
        )
    }
    
    private var statusColor: Color {
        switch timer.state {
        case .running:
            return .green
        case .paused:
            return .orange
        case .stopped:
            return .secondary.opacity(0.5)
        }
    }
    
    private var statusSubtitle: String {
        switch timer.state {
        case .running:
            return TimerManager.formatTime(timer.remainingSeconds())
        case .paused:
            return "Paused • \(TimerManager.formatTime(timer.remainingSeconds()))"
        case .stopped:
            return "Stopped • \(TimerManager.formatDuration(timer.durationInSeconds))"
        }
    }
}
