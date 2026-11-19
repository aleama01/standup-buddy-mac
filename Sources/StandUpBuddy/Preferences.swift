import Foundation

/// UserDefaults keys shared by the engine (reads) and SettingsView (@AppStorage writes).
enum Prefs {
    static let sitMinutes = "sitMinutes"
    static let standMinutes = "standMinutes"
    static let stretchOnStand = "stretchOnStand"
    static let stretchesPerRoutine = "stretchesPerRoutine"
    static let idleMinutes = "idleMinutes"
    static let respectCalls = "respectCalls"
    static let playSound = "playSound"
    static let buddyStyle = "buddyStyle"
    static let pipLook = "pipLook"
    static let panelTheme = "panelTheme"
    static let glassTint = "glassTint"
    static let iconOnlyMenuBar = "iconOnlyMenuBar"

    static func registerDefaults() {
        UserDefaults.standard.register(defaults: [
            sitMinutes: 30,
            standMinutes: 15,
            stretchOnStand: true,
            stretchesPerRoutine: 2,
            idleMinutes: 5,
            respectCalls: true,
            playSound: true,
            buddyStyle: "pixelPip",
            panelTheme: "liquidGlass",
            glassTint: "none",
            iconOnlyMenuBar: false,
        ])
    }

    /// STANDUP_FAST=1 turns every "minute" into a second, for testing.
    static let isFastMode = ProcessInfo.processInfo.environment["STANDUP_FAST"] == "1"
    static var secondsPerMinute: Int { isFastMode ? 1 : 60 }

    static var defaults: UserDefaults { .standard }
}
