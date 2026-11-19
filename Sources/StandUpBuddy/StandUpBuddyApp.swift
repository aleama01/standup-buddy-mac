import AppKit
import Combine
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let engine: SessionEngine
    let menuState: MenuState
    private var panel: BuddyPanelController?

    override init() {
        Prefs.registerDefaults()
        engine = SessionEngine()
        menuState = MenuState(engine: engine)
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        panel = BuddyPanelController(engine: engine)
        engine.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        engine.saveStats()
    }
}

@main
struct StandUpBuddyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra {
            MenuContent(engine: delegate.engine, state: delegate.menuState)
        } label: {
            MenuBarLabel(engine: delegate.engine)
        }

        Window("StandUp Buddy", id: "settings") {
            SettingsView()
                .environmentObject(delegate.engine.stats)
        }
        .windowResizability(.contentSize)
        .windowToolbarStyle(.unified)
        .defaultLaunchBehavior(.suppressed)
    }
}

struct MenuBarLabel: View {
    @ObservedObject var engine: SessionEngine
    @AppStorage(Prefs.iconOnlyMenuBar) private var iconOnly = false

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: symbol)
            if !iconOnly {
                Text(text).monospacedDigit()
            }
        }
    }

    private var symbol: String {
        if engine.isPaused { return "pause.circle" }
        if engine.isStretching { return "figure.flexibility" }
        if engine.deferredForCall { return "phone.fill" }
        if engine.awaitingSwitch { return engine.phase.next.symbol }
        return engine.phase.symbol
    }

    private var text: String {
        if engine.isPaused { return engine.pauseReason == .away ? "Away" : "Paused" }
        if engine.isStretching { return "Stretch" }
        if engine.deferredForCall { return "after call" }
        if engine.awaitingSwitch { return engine.phase == .sitting ? "Stand!" : "Sit" }
        return minutesText(engine.remaining)
    }
}

/// Minutes only (rounded up) so the menu bar doesn't flicker every second.
func minutesText(_ seconds: Int) -> String {
    if Prefs.isFastMode { return "\(seconds)s" }
    return "\(Int((Double(seconds) / 60).rounded(.up)))m"
}

/// What the menu shows, published only when the visible text changes.
/// Re-rendering the menu on every timer tick rebuilds its items while it's open,
/// which makes the hover highlight jump to the wrong row.
@MainActor
final class MenuState: ObservableObject {
    struct Snapshot: Equatable {
        var status = ""
        var inCall = false
        var isPaused = false
        var isStretching = false
        var awaitingSwitch = false
        var phase: Phase = .sitting
        var today = ""
    }

    @Published private(set) var snapshot = Snapshot()
    private var cancellable: AnyCancellable?

    init(engine: SessionEngine) {
        snapshot = Self.snapshot(of: engine)
        cancellable = engine.objectWillChange
            .merge(with: engine.stats.objectWillChange)
            .receive(on: RunLoop.main)
            .map { [unowned engine] _ in MainActor.assumeIsolated { Self.snapshot(of: engine) } }
            .removeDuplicates()
            .sink { [weak self] snapshot in
                MainActor.assumeIsolated { self?.snapshot = snapshot }
            }
    }

    private static func snapshot(of engine: SessionEngine) -> Snapshot {
        let today = engine.stats.today
        return Snapshot(
            status: statusLine(engine),
            inCall: engine.isInCall,
            isPaused: engine.isPaused,
            isStretching: engine.isStretching,
            awaitingSwitch: engine.awaitingSwitch,
            phase: engine.phase,
            today: "Today: 🪑 \(formatDuration(seconds: today.sitSeconds))  ·  🧍 \(formatDuration(seconds: today.standSeconds))  ·  🙆 \(today.stretchesDone)")
    }

    private static func statusLine(_ engine: SessionEngine) -> String {
        if engine.isPaused {
            return engine.pauseReason == .away ? "Paused while you're away" : "Paused"
        }
        if engine.isStretching { return "Stretching" }
        if engine.awaitingSwitch {
            return engine.phase == .sitting ? "Time to stand up" : "Time to sit down"
        }
        return "\(engine.phase.title) · \(minutesText(engine.remaining)) left"
    }
}

struct MenuContent: View {
    let engine: SessionEngine
    @ObservedObject var state: MenuState
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        let s = state.snapshot
        Text(s.status)
        if s.inCall {
            Text("📞 Call detected, reminders on hold")
        }

        Divider()

        Button(s.isPaused ? "Resume" : "Pause") { engine.togglePause() }
            .keyboardShortcut("p")
        Button(s.phase == .sitting ? "Stand up now" : "Sit down now") { engine.switchNow() }
        Button("Stretch now") { engine.stretchNow() }
            .disabled(s.isStretching)
        if s.awaitingSwitch {
            Button("Snooze 5 min") { engine.snooze() }
        }

        Divider()

        Text(s.today)

        Divider()

        Button("Settings…") {
            openWindow(id: "settings")
            NSApp.activate()
        }
        .keyboardShortcut(",")
        Button("Edit Stretch List…") { engine.library.openInEditor() }
        Button("Quit StandUp Buddy") {
            engine.saveStats()
            NSApp.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
