//
//  AlertWindowManager.swift
//  timer_reminder
//
//  Created by dev on 9/8/26.
//


import SwiftUI
import AppKit
import Combine

class AlertWindowManager: ObservableObject {
    static let shared = AlertWindowManager()
    
    private var alertWindow: NSWindow?
    
    // Stores the list of unacknowledged timers
    @Published var missedTimers: [String] = []
    
    func showTimerAlert(timerName: String) {
        // Add the new timer to the active list
        missedTimers.append(timerName)
        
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
