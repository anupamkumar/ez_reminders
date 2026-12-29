import SwiftUI
import AppKit

@main
struct timer_reminderApp: App {
    @StateObject var manager = TimerManager()
    
    // This runs the moment your app launches
    init() {
        // Set the Mac's Dock icon to our custom emoji image
        NSApplication.shared.applicationIconImage = createEmojiIcon(emoji: "⏰")
    }
    
    var body: some Scene {
        MenuBarExtra {
            MenuBarPopoverView()
                .environmentObject(manager)
        } label: {
            Text("⏰") // Your custom Menu Bar Icon
        }
        .menuBarExtraStyle(.window)
        
        Window("Manage Timers", id: "manageTimers") {
            ManageTimersView()
                .environmentObject(manager)
        }
        .windowResizability(.contentSize)
        
        Settings {
            SettingsView()
        }
    }
}

// NEW: A slick helper function to turn any emoji string into an NSImage
func createEmojiIcon(emoji: String) -> NSImage {
    let size = NSSize(width: 256, height: 256)
    let image = NSImage(size: size)
    
    // Start drawing
    image.lockFocus()
    
    let attributes: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 220)
    ]
    let string = NSAttributedString(string: emoji, attributes: attributes)
    let stringSize = string.size()
    
    // Center the emoji perfectly inside the 256x256 square
    string.draw(in: NSRect(
        x: (size.width - stringSize.width) / 2,
        y: (size.height - stringSize.height) / 2,
        width: stringSize.width,
        height: stringSize.height
    ))
    
    // Finish drawing
    image.unlockFocus()
    
    return image
}
