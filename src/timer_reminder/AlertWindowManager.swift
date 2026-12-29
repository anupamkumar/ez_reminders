//
//  AlertWindowManager.swift
//  timer_reminder
//
//  Created by dev on 9/8/26.
//


import SwiftUI
import AppKit
import Combine

struct MissedTimerEntry: Identifiable, Equatable {
    let id: UUID
    var name: String
    var count: Int
}

class AlertWindowManager: ObservableObject {
    static let shared = AlertWindowManager()
    
    private var alertWindow: NSWindow?
    
    // Stores the grouped list of unacknowledged timers and their trigger counts
    @Published var missedTimers: [MissedTimerEntry] = []
    @Published var countdown: Int = 0
    
    var totalMissedCount: Int {
        missedTimers.reduce(0) { $0 + $1.count }
    }
    
    func showTimerAlert(timerId: UUID, timerName: String) {
        // Increment counter if this timer (by ID or same name) already triggered since last OK dismissal
        if let index = missedTimers.firstIndex(where: { $0.id == timerId || $0.name == timerName }) {
            missedTimers[index].name = timerName
            missedTimers[index].count += 1
        } else {
            missedTimers.append(MissedTimerEntry(id: timerId, name: timerName, count: 1))
        }
        
        // Always reset the OK button cooldown whenever a new timer alert arrives
        let configuredDelay = UserDefaults.standard.object(forKey: "buttonDelay") as? Int ?? 10
        countdown = configuredDelay
        
        // If window is already visible, bring it to focus and let SwiftUI update
        if let window = alertWindow, window.isVisible {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }
        
        // Build and display the pop-up window
        let alertView = AlertPopUpView(manager: self)
        let hostingController = NSHostingController(rootView: alertView)
        
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 380, height: 260),
            styleMask: [.titled, .closable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        
        window.isReleasedWhenClosed = false
        window.level = .floating
        window.contentViewController = hostingController
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        
        self.alertWindow = window
    }
    
    func dismissAlert() {
        alertWindow?.close()
        alertWindow = nil
        missedTimers.removeAll() // Clear all pending timers on dismissal
    }
}
