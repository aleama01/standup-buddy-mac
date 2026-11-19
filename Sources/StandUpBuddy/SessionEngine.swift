import AppKit
import Combine

enum Phase: String {
    case sitting, standing

    var next: Phase { self == .sitting ? .standing : .sitting }
    var symbol: String { self == .sitting ? "chair.fill" : "figure.stand" }
    var title: String { self == .sitting ? "Sitting" : "Standing" }
}

enum PauseReason {
    case manual, away
}

enum Overlay: Equatable {
    case prompt, stretch
}

/// The sit → (stretch) → stand → sit cycle. Ticks once a second on the main run loop.
@MainActor
final class SessionEngine: ObservableObject {
    @Published private(set) var phase: Phase = .sitting
    @Published private(set) var remaining = 0
    @Published private(set) var pauseReason: PauseReason?
    /// The phase timer ran out and we're waiting for the user to switch.
    @Published private(set) var awaitingSwitch = false
    /// The switch prompt is being held back because a call is going on.
    @Published private(set) var deferredForCall = false
    @Published private(set) var overlay: Overlay? {
        didSet { unansweredSeconds = 0 }
    }
    @Published private(set) var stretchSteps: [StretchStep] = []
    @Published private(set) var stepIndex = 0
    @Published private(set) var stepRemaining = 0
    /// Each stretch waits for the user to press Start before counting down.
    @Published private(set) var stepRunning = false

    let stats = StatsStore()
    let library = StretchLibrary()
    private let presence = PresenceMonitor()

    private var timer: Timer?
    private var ticks = 0
    private var awaySince: Date?
    /// A stretch started from the switch prompt ends by moving to standing;
    /// one started from the menu just resumes the current phase.
    private var stretchLeadsToStanding = false
    /// Seconds the panel has been waiting for a click. Real seconds, even in fast mode.
    private var unansweredSeconds = 0
    private let hideUnansweredAfter = 120

    /// When a call was last seen going on.
    private var lastInCall: Date?

    private let snoozeMinutes = 5
    /// Away for at least this long counts as a break, so we start a fresh sitting block.
    private let freshStartAfter: TimeInterval = 5 * 60

    var isPaused: Bool { pauseReason != nil }
    var isStretching: Bool { overlay == .stretch }
    var isInCall: Bool { presence.isInCall }
    var currentStep: StretchStep? { stretchSteps.indices.contains(stepIndex) ? stretchSteps[stepIndex] : nil }
    /// The switch prompt is on screen. Its buttons do nothing otherwise, so a
    /// double click or a click on a fading panel can't act twice.
    private var isPromptShown: Bool { awaitingSwitch && overlay == .prompt }

    func start() {
        presence.onAway = { [weak self] in self?.wentAway() }
        presence.onBack = { [weak self] in self?.cameBack() }
        beginPhase(.sitting)

        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    // MARK: - User actions

    func togglePause() {
        switch pauseReason {
        case nil:
            pauseReason = .manual
            if overlay == .prompt { overlay = nil }
        case .manual, .away:
            pauseReason = nil
            awaySince = nil
            unansweredSeconds = 0
            if awaitingSwitch && !deferredForCall { showPrompt() }
        }
    }

    /// "Let's go" on the switch prompt.
    func acceptSwitch() {
        guard isPromptShown else { return }
        stats.update { $0.switches += 1 }
        if phase == .sitting && Prefs.defaults.bool(forKey: Prefs.stretchOnStand) {
            startStretch(leadsToStanding: true)
        } else {
            beginPhase(phase.next)
        }
    }

    /// From the prompt, or from the menu while a switch is due.
    func snooze() {
        guard awaitingSwitch, !isStretching else { return }
        stats.update { $0.snoozes += 1 }
        awaitingSwitch = false
        deferredForCall = false
        overlay = nil
        remaining = snoozeMinutes * Prefs.secondsPerMinute
    }

    /// Stay in the current position for another full block.
    func skipSwitch() {
        guard isPromptShown else { return }
        beginPhase(phase)
    }

    func switchNow() {
        stats.update { $0.switches += 1 }
        beginPhase(phase.next)
    }

    func stretchNow() {
        guard !isStretching else { return }
        if isPaused { togglePause() }
        startStretch(leadsToStanding: phase == .sitting && awaitingSwitch)
    }

    func startStep() {
        guard isStretching else { return }
        unansweredSeconds = 0
        stepRunning = true
    }

    func nextStep() {
        guard isStretching else { return }
        if stepRunning { stats.update { $0.stretchesDone += 1 } }
        stepRunning = false
        unansweredSeconds = 0
        if stepIndex + 1 < stretchSteps.count {
            stepIndex += 1
            stepRemaining = stretchSteps[stepIndex].seconds
        } else {
            finishStretch()
        }
    }

    func skipStretch() {
        guard isStretching else { return }
        stats.update { $0.routinesSkipped += 1 }
        finishStretch()
    }

    func saveStats() {
        stats.save()
    }

    // MARK: - Timer

    private func tick() {
        ticks += 1
        checkIdle()
        if ticks % 5 == 0 { refreshCalls() }
        if ticks % 30 == 0 { stats.save() }

        guard pauseReason == nil else { return }

        // A running stretch counts as an answer; anything else waits for a click.
        if overlay != nil && !(overlay == .stretch && stepRunning) {
            unansweredSeconds += 1
            if unansweredSeconds >= hideUnansweredAfter {
                hideUnanswered()
                return
            }
        }

        if overlay == .stretch {
            guard stepRunning else { return }
            stepRemaining -= 1
            if stepRemaining <= 0 {
                playSound("Tink")
                nextStep()
            }
            return
        }

        stats.update { day in
            if phase == .sitting { day.sitSeconds += 1 } else { day.standSeconds += 1 }
        }

        guard !awaitingSwitch else { return }
        remaining -= 1
        if remaining <= 0 { phaseEnded() }
    }

    private func checkIdle() {
        let idleLimit = Double(Prefs.defaults.integer(forKey: Prefs.idleMinutes) * 60)
        var idle = presence.idleSeconds
        // Sitting through a call without touching anything isn't being away:
        // count idle time from the end of the call at the earliest.
        if presence.isInCall { lastInCall = Date() }
        if let lastInCall { idle = min(idle, Date().timeIntervalSince(lastInCall)) }
        // Don't count the user as away while they're stretching away from the keyboard.
        if pauseReason == nil, overlay != .stretch, idleLimit > 0, idle >= idleLimit {
            wentAway(since: Date().addingTimeInterval(-idle))
        } else if pauseReason == .away, idle < 2, !presence.isScreenLocked {
            // Input on the lock screen doesn't count; unlocking does.
            cameBack()
        }
    }

    private func refreshCalls() {
        guard Prefs.defaults.bool(forKey: Prefs.respectCalls) else {
            if presence.isInCall {
                presence.clearCallState()
                objectWillChange.send()
            }
            if deferredForCall {
                deferredForCall = false
                // While paused, resuming shows the prompt instead.
                if pauseReason == nil { showPrompt() }
            }
            return
        }
        let wasInCall = presence.isInCall
        presence.refreshCallState()
        if deferredForCall && !presence.isInCall && pauseReason == nil {
            deferredForCall = false
            showPrompt()
        }
        if wasInCall != presence.isInCall { objectWillChange.send() }
    }

    private func phaseEnded() {
        awaitingSwitch = true
        if Prefs.defaults.bool(forKey: Prefs.respectCalls) && presence.isInCall {
            deferredForCall = true
        } else {
            showPrompt()
        }
    }

    /// Nobody clicked for a while: hide the panel and ask again after a snooze.
    private func hideUnanswered() {
        overlay = nil
        stretchSteps = []
        stepRunning = false
        if awaitingSwitch || stretchLeadsToStanding {
            awaitingSwitch = false
            deferredForCall = false
            remaining = snoozeMinutes * Prefs.secondsPerMinute
        }
    }

    // MARK: - Away handling

    private func wentAway(since: Date = Date()) {
        guard pauseReason == nil else { return }
        pauseReason = .away
        awaySince = since
        if overlay == .prompt { overlay = nil }
    }

    private func cameBack() {
        guard pauseReason == .away else { return }
        let awayFor = awaySince.map { Date().timeIntervalSince($0) } ?? 0
        pauseReason = nil
        awaySince = nil
        if awayFor >= freshStartAfter {
            // They had a break — start a fresh sitting block.
            beginPhase(.sitting)
        } else if awaitingSwitch && !deferredForCall {
            showPrompt()
        }
    }

    // MARK: - Helpers

    private func beginPhase(_ newPhase: Phase) {
        phase = newPhase
        let key = newPhase == .sitting ? Prefs.sitMinutes : Prefs.standMinutes
        remaining = max(1, Prefs.defaults.integer(forKey: key)) * Prefs.secondsPerMinute
        awaitingSwitch = false
        deferredForCall = false
        overlay = nil
    }

    private func showPrompt() {
        overlay = .prompt
        playSound("Glass")
    }

    private func startStretch(leadsToStanding: Bool) {
        let count = Prefs.defaults.integer(forKey: Prefs.stretchesPerRoutine)
        stretchSteps = library.nextRoutine(count: count)
        guard let first = stretchSteps.first else {
            if leadsToStanding { beginPhase(.standing) }
            return
        }
        stretchLeadsToStanding = leadsToStanding
        stepIndex = 0
        stepRemaining = first.seconds
        stepRunning = false
        overlay = .stretch
    }

    private func finishStretch() {
        overlay = nil
        stretchSteps = []
        if stretchLeadsToStanding {
            beginPhase(.standing)
        } else if awaitingSwitch {
            showPrompt()
        }
    }

    private func playSound(_ name: String) {
        guard Prefs.defaults.bool(forKey: Prefs.playSound) else { return }
        NSSound(named: NSSound.Name(name))?.play()
    }
}
