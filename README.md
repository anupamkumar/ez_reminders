# EZ-Reminders

#### *The aggressively persistent timer app for when 'I’ll do it in a second' is a complete lie.*

![EZ-Reminders](images/5.png)

## About

##### Build status
[![macOS Build](https://github.com/anupamkumar/ez_reminders/actions/workflows/objective-c-xcode.yml/badge.svg)](https://github.com/anupamkumar/ez_reminders/actions/workflows/objective-c-xcode.yml)

A lightweight, native macOS menu-bar utility designed to keep you on track. EZ-Reminders allows you to set multiple named timers and recurring reminders with live countdowns and full playback controls directly in your Mac's menu bar.

When a timer hits zero, it triggers a highly visible, always-on-top flashing alert to ensure you never miss a reminder.

#### *Zero excuses. Un-dismissible reminders for your Mac.*

## Features
* **Interactive Menu-Bar Popover:** Runs quietly in the background as an accessory app with live countdowns, automatic sorting of running timers to the top, and one-click **Start**, **Pause/Resume**, **Stop**, **Repeat**, **Delete**, and **Pause All / Resume All** controls.
* **True Pause & Persistent State:** Timers track **Running**, **Paused** (freezing exact remaining time), and **Stopped** states, automatically saving to disk and surviving app quits or system restarts.
* **Aggressive, Smart Alerts:** Always-on-top flashing pop-up windows float above all applications (even full-screen apps), group repeated missed triggers with a **`×2`+ counter badge**, and automatically reset the **OK** button cooldown whenever another reminder arrives on an open dialog.
* **Native Settings UI:** Fully customizable alert colors, flash frequencies, and button delays using modern macOS form styling.
* **Launch on Login:** Seamlessly registers to auto-start when you turn on your Mac without requiring root or admin privileges.

## Installation (Quick Start)

If you just want to use the app without messing with code, you can download the pre-compiled version:

1. Navigate to the **Releases** section on the right side of this GitHub page.
2. Download the latest `EZ-Reminders.app.zip` file.
3. Unzip the downloaded file and drag `EZ-Reminders.app` into your Mac's **Applications** folder. 
   > **Note:** The app will not be able to successfully register its auto-start feature if you run it from your Downloads or Desktop folder.
4. **Bypass Gatekeeper:** Because this is an independently signed app, macOS will initially flag it. To open it the first time:
   * Open your Applications folder in Finder.
   * **Right-click** (or Control-click) on `EZ-Reminders.app` and select **Open**.
   * Click **Open** again in the security prompt that appears.

## Usage

### The Menu Bar Interface
Once launched, EZ-Reminders lives completely in your macOS menu bar. Click the ⏰ icon to open the interactive popover:
* **Live Countdowns & Smart Sorting:** Running timers automatically appear at the top with live countdowns, followed by paused and stopped timers.
* **One-Click Row Controls:** Start, pause/resume, or stop any timer, toggle automatic repetition via the loop icon (**red** when repeating, gray when one-off), or delete a timer with the trashcan button.
* **Bulk Pause / Resume:** Click **Pause All** (or **Resume All**) in the top-right corner when stepping into a meeting or away from your Mac.

![Menu Bar Popover](images/1.png)

### Managing Timers
Click **Manage Timers...** from the popover to open the main dashboard. Here you can:
* **Inline Edit:** Rename your timers or adjust their duration (in minutes) by typing directly into the table cells.
* **Playback & Repeat Controls:** Start, pause/resume, or stop timers via the **Controls** column, toggle the **Repeating** checkbox, or use **Pause All / Resume All** in the bottom toolbar.

![Manage Timers Window](images/2.png)

* **Add New:** Create precise countdowns by selecting combinations of hours and minutes. 

![Add New Timer](images/3.png)

### Aggressive Alerts
When a timer finishes, EZ-Reminders forces a flashing alert window above all your other apps:
* **Forced Cooldown:** The **OK** button is temporarily disabled for your configured delay while the window flashes—and automatically resets its cooldown whenever a new reminder fires while the dialog is still open.
* **Missed Reminder Counter:** If a timer goes off multiple times before you click **OK**, repeated triggers collapse into a single row with a **`×2` / `×3`** multiplier badge.

![Alert Pop-up](images/6.gif)

### Customizing Settings
From the top Apple menu bar (while the Manage Timers window is open), select **EZ-Reminders > Settings...** (`⌘,`) to tailor the app to your preferences. You can pick custom flashing colors, adjust the animation speed, change the required delay before you can dismiss an alert, and toggle automatic background startup.

![Settings Window](images/4.png)

## Release Notes

See [release_v2.0.md](release_v2.0.md) for a full breakdown of what's new in v2.0.

## Getting Started (For Developers)

To build or modify this project on your own macOS machine (macOS 14.0+):

1. **Clone the repository:**
   ```bash
   git clone https://github.com/anupamkumar/ez_reminders.git
   cd ez_reminders
   ```

2. **Open the project in Xcode and run (`⌘R`):**
   ```bash
   open -a Xcode src/timer_reminder.xcodeproj
   ```

3. **Or build from the command line:**
   ```bash
   xcodebuild -project src/timer_reminder.xcodeproj -scheme timer_reminder -destination 'platform=macOS' build
   ```

## Credits

* **Anupam Kumar** – Concept, Architecture, and Lead Development
* **Google Gemini 3 Carbon** – AI Pair Programming & Implementation Assistance
