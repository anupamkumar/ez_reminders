//
//  TimerItem.swift
//  timer_reminder
//
//  Created by dev on 8/25/26.
//

import Foundation

struct TimerItem: Identifiable, Codable {
    enum State: Equatable {
        case running
        case paused
        case stopped
    }

    var id = UUID()
    var name: String
    var targetDate: Date
    var isRecurring: Bool
    var durationInSeconds: TimeInterval
    var isEnabled: Bool = true
    var pausedRemainingSeconds: TimeInterval? = nil

    var state: State {
        guard isEnabled else { return .stopped }
        return pausedRemainingSeconds != nil ? .paused : .running
    }

    var isRunning: Bool { state == .running }
    var isPaused: Bool { state == .paused }

    func remainingSeconds(at now: Date = Date()) -> TimeInterval {
        switch state {
        case .running:
            return max(0, targetDate.timeIntervalSince(now))
        case .paused:
            return max(0, pausedRemainingSeconds ?? 0)
        case .stopped:
            return durationInSeconds
        }
    }
}
