import SwiftUI

struct BuddyRootView: View {
    @EnvironmentObject var engine: SessionEngine
    @AppStorage(Prefs.panelTheme) private var theme = PanelTheme.liquidGlass.rawValue
    @AppStorage(Prefs.glassTint) private var tint = GlassTint.none.rawValue

    var body: some View {
        Group {
            switch engine.overlay {
            case .prompt: PromptCard()
            case .stretch: StretchCard()
            case nil: EmptyView()
            }
        }
        .frame(width: 320)
        .padding(18)
        .panelBackground(.resolved(theme), tint: GlassTint(rawValue: tint) ?? .none, behindWindow: true)
    }
}

// MARK: - Switch prompt

struct PromptCard: View {
    @EnvironmentObject var engine: SessionEngine
    @Environment(\.panelTheme) private var theme

    private var goingToStand: Bool { engine.phase == .sitting }

    private var title: String {
        goingToStand ? "Time to stand up!" : "Time to sit down"
    }

    private var message: String {
        let sit = Prefs.defaults.integer(forKey: Prefs.sitMinutes)
        let stand = Prefs.defaults.integer(forKey: Prefs.standMinutes)
        if goingToStand {
            let stretch = Prefs.defaults.bool(forKey: Prefs.stretchOnStand)
            return stretch
                ? "You've been sitting for \(sit) min. Let's do a quick stretch, then raise the desk."
                : "You've been sitting for \(sit) min. Raise the desk and stand for a bit."
        }
        return "Nice, \(stand) min standing. Lower the desk and sit comfortably."
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 14) {
                StretchFigure(animation: .named(goingToStand ? "wave" : "yawn"))
                    .frame(width: 96, height: 96)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.headline)
                    Text(message)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            HStack {
                Button("Skip") { engine.skipSwitch() }
                    .buttonStyle(.borderless)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Snooze 5 min") { engine.snooze() }
                    .secondaryButton(theme)
                Button(goingToStand ? "Let's go" : "Sitting down") { engine.acceptSwitch() }
                    .keyboardShortcut(.defaultAction)
                    .prominentButton(theme)
            }
            .controlSize(.regular)
        }
    }
}

// MARK: - Guided stretch

struct StretchCard: View {
    @EnvironmentObject var engine: SessionEngine
    @Environment(\.panelTheme) private var theme

    var body: some View {
        if let step = engine.currentStep {
            VStack(alignment: .leading, spacing: 12) {
                Text("Stretch \(engine.stepIndex + 1) of \(engine.stretchSteps.count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)

                HStack(alignment: .top, spacing: 14) {
                    StretchFigure(animation: .named(step.animation))
                        .id(step.id)
                        .frame(width: 120, height: 120)
                        .background(.background.opacity(0.5), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(step.emoji) \(step.name)").font(.headline)
                        if let side = step.side {
                            Text(side.capitalized)
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(.orange.opacity(0.2), in: Capsule())
                        }
                        Text(step.instructions)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                HStack(spacing: 10) {
                    ProgressView(value: Double(step.seconds - engine.stepRemaining), total: Double(max(step.seconds, 1)))
                        .tint(.orange)
                        .animation(.linear(duration: 1), value: engine.stepRemaining)
                    Text("\(max(engine.stepRemaining, 0))s")
                        .font(.callout.monospacedDigit().weight(.semibold))
                        .frame(width: 34, alignment: .trailing)
                }

                HStack {
                    Button("Skip stretches") { engine.skipStretch() }
                        .buttonStyle(.borderless)
                        .foregroundStyle(.secondary)
                    Spacer()
                    if engine.stepRunning {
                        Button(engine.stepIndex + 1 < engine.stretchSteps.count ? "Next" : "Done") { engine.nextStep() }
                            .keyboardShortcut(.defaultAction)
                            .secondaryButton(theme)
                    } else {
                        Button("Skip this one") { engine.nextStep() }
                            .secondaryButton(theme)
                        Button("Start") { engine.startStep() }
                            .keyboardShortcut(.defaultAction)
                            .prominentButton(theme)
                    }
                }

                Text("Gentle only. Stop if pain shoots down your leg, and check with your physio which stretches suit you.")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
