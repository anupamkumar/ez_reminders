//
//  TimerManager.swift
//  timer_reminder
//
//  Created by dev on 8/25/26.
//

import SwiftUI
import Combine

class TimerManager: ObservableObject {
    @Published var timers: [TimerItem] = []
    private var tickTimer: AnyCancellable?
    
    var hasRunningTimers: Bool {
        timers.contains { $0.isRunning }
    }
    
    var hasPausedTimers: Bool {
        timers.contains { $0.isPaused }
    }
    
    init() {
        loadTimers()
        tickTimer = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { _ in self.checkTimers() }
    }
    
    func checkTimers() {
        let now = Date()
        for index in timers.indices {
            // Skip timers that are stopped or paused
            guard timers[index].isRunning else { continue }
            
            if now >= timers[index].targetDate {
                triggerAlert(for: timers[index])
                
                if timers[index].isRecurring {
                    timers[index].targetDate = now.addingTimeInterval(timers[index].durationInSeconds)
                    timers[index].pausedRemainingSeconds = nil
                } else {
                    timers[index].isEnabled = false // Stop one-off timers
                    timers[index].pausedRemainingSeconds = nil
                }
                saveTimers()
            }
        }
        objectWillChange.send()
    }
    
    func startTimer(id: UUID, now: Date = Date()) {
        guard let index = timers.firstIndex(where: { $0.id == id }) else { return }
        timers[index].isEnabled = true
        timers[index].pausedRemainingSeconds = nil
        timers[index].targetDate = now.addingTimeInterval(timers[index].durationInSeconds)
        saveTimers()
    }
    
    func pauseTimer(id: UUID, now: Date = Date()) {
        guard let index = timers.firstIndex(where: { $0.id == id }),
              timers[index].isRunning else { return }
        timers[index].pausedRemainingSeconds = max(0, timers[index].targetDate.timeIntervalSince(now))
        saveTimers()
    }
    
    func resumeTimer(id: UUID, now: Date = Date()) {
        guard let index = timers.firstIndex(where: { $0.id == id }),
              timers[index].isPaused else { return }
        let remaining = max(0, timers[index].pausedRemainingSeconds ?? timers[index].durationInSeconds)
        timers[index].isEnabled = true
        timers[index].pausedRemainingSeconds = nil
        timers[index].targetDate = now.addingTimeInterval(remaining)
        saveTimers()
    }
    
    func stopTimer(id: UUID) {
        guard let index = timers.firstIndex(where: { $0.id == id }) else { return }
        timers[index].isEnabled = false
        timers[index].pausedRemainingSeconds = nil
        saveTimers()
    }
    
    func deleteTimer(id: UUID) {
        timers.removeAll { $0.id == id }
        saveTimers()
    }
    
    func toggleRepeat(id: UUID) {
        guard let index = timers.firstIndex(where: { $0.id == id }) else { return }
        timers[index].isRecurring.toggle()
        saveTimers()
    }
    
    func pauseAllTimers(now: Date = Date()) {
        var changed = false
        for index in timers.indices where timers[index].isRunning {
            timers[index].pausedRemainingSeconds = max(0, timers[index].targetDate.timeIntervalSince(now))
            changed = true
        }
        if changed {
            saveTimers()
        }
    }
    
    func resumeAllTimers(now: Date = Date()) {
        var changed = false
        for index in timers.indices where timers[index].isPaused {
            let remaining = max(0, timers[index].pausedRemainingSeconds ?? timers[index].durationInSeconds)
            timers[index].isEnabled = true
            timers[index].pausedRemainingSeconds = nil
            timers[index].targetDate = now.addingTimeInterval(remaining)
            changed = true
        }
        if changed {
            saveTimers()
        }
    }
    
    func saveTimers() {
        if let data = try? JSONEncoder().encode(timers) {
            UserDefaults.standard.set(data, forKey: "savedTimers")
        }
    }
    
    func loadTimers() {
        if let data = UserDefaults.standard.data(forKey: "savedTimers"),
           let decoded = try? JSONDecoder().decode([TimerItem].self, from: data) {
            self.timers = decoded
        }
    }
    
    func triggerAlert(for timer: TimerItem) {
        AlertWindowManager.shared.showTimerAlert(timerId: timer.id, timerName: timer.name)
    }
    
    // Helper to make live countdown times human-readable
    static func formatTime(_ seconds: TimeInterval) -> String {
        if seconds <= 0 { return "0s" }
        let h = Int(seconds) / 3600
        let m = (Int(seconds) % 3600) / 60
        let s = Int(seconds) % 60
        
        var parts: [String] = []
        if h > 0 { parts.append("\(h)h") }
        if m > 0 { parts.append("\(m)m") }
        parts.append("\(s)s")
        
        return parts.joined(separator: " ")
    }
    
    // Compact duration formatter for stopped timers (omits 0s when hours/minutes exist)
    static func formatDuration(_ seconds: TimeInterval) -> String {
        if seconds <= 0 { return "0s" }
        let h = Int(seconds) / 3600
        let m = (Int(seconds) % 3600) / 60
        let s = Int(seconds) % 60
        
        var parts: [String] = []
        if h > 0 { parts.append("\(h)h") }
        if m > 0 { parts.append("\(m)m") }
        if s > 0 || parts.isEmpty { parts.append("\(s)s") }
        
        return parts.joined(separator: " ")
    }
}
