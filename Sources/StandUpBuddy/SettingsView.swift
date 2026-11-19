import Charts
import SwiftUI

// MARK: - Panes

enum SettingsPane: String, CaseIterable, Identifiable {
    case rhythm, stretching, pausing, buddy, appearance, activity

    var id: String { rawValue }

    var title: String {
        switch self {
        case .rhythm: "Rhythm"
        case .stretching: "Stretching"
        case .pausing: "Smart Pausing"
        case .buddy: "Buddy"
        case .appearance: "Appearance"
        case .activity: "Activity"
        }
    }

    var symbol: String {
        switch self {
        case .rhythm: "timer"
        case .stretching: "figure.flexibility"
        case .pausing: "pause.fill"
        case .buddy: "face.smiling.inverse"
        case .appearance: "paintpalette.fill"
        case .activity: "chart.bar.fill"
        }
    }

    var tint: Color {
        switch self {
        case .rhythm: .blue
        case .stretching: .orange
        case .pausing: .indigo
        case .buddy: .pink
        case .appearance: .cyan
        case .activity: .green
        }
    }

    var summary: String {
        switch self {
        case .rhythm: "Choose how long to sit and stand before the buddy reminds you to switch."
        case .stretching: "A short guided stretch before you stand up keeps your back and legs moving."
        case .pausing: "Reminders pause while you're away from your Mac or on a call."
        case .buddy: "Pick the character that pops up to remind you and demonstrates the stretches."
        case .appearance: "Choose how the reminder panel looks on your desktop."
        case .activity: "See how much you sat, stood and stretched over the last week."
        }
    }
}

struct SettingsView: View {
    @AppStorage("settingsPane") private var savedPane = SettingsPane.rhythm.rawValue
    @State private var selection: SettingsPane?

    var body: some View {
        NavigationSplitView {
            List(SettingsPane.allCases, selection: $selection) { pane in
                Label {
                    Text(pane.title)
                } icon: {
                    SettingsIcon(symbol: pane.symbol, tint: pane.tint, size: 20)
                }
                .tag(pane)
            }
            .navigationSplitViewColumnWidth(200)
            .toolbar(removing: .sidebarToggle)
        } detail: {
            let pane = selection ?? .rhythm
            Group {
                switch pane {
                case .rhythm: RhythmPane()
                case .stretching: StretchingPane()
                case .pausing: PausingPane()
                case .buddy: BuddyPane()
                case .appearance: AppearancePane()
                case .activity: ActivityPane()
                }
            }
            .navigationTitle(pane.title)
        }
        .frame(width: 720, height: 540)
        .onAppear { selection = SettingsPane(rawValue: savedPane) ?? .rhythm }
        .onChange(of: selection) { _, pane in
            if let pane { savedPane = pane.rawValue }
        }
    }
}

/// White SF Symbol on a coloured rounded square, like System Settings.
struct SettingsIcon: View {
    let symbol: String
    let tint: Color
    var size: CGFloat = 20

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
            .fill(tint.gradient)
            .frame(width: size, height: size)
            .overlay(
                Image(systemName: symbol)
                    .font(.system(size: size * 0.55, weight: .semibold))
                    .foregroundStyle(.white)
            )
    }
}

/// The centred icon, title and description at the top of each pane.
private struct PaneHeader: View {
    let pane: SettingsPane

    var body: some View {
        Section {
            VStack(spacing: 8) {
                SettingsIcon(symbol: pane.symbol, tint: pane.tint, size: 52)
                Text(pane.title)
                    .font(.title3.weight(.semibold))
                Text(pane.summary)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
    }
}

/// A pop-up menu of minute values, always including the current one.
private struct MinutesPicker: View {
    let title: String
    @Binding var value: Int
    let options: [Int]

    var body: some View {
        Picker(title, selection: $value) {
            ForEach(Array(Set(options + [value])).sorted(), id: \.self) { minutes in
                Text(minutes == 1 ? "1 minute" : "\(minutes) minutes").tag(minutes)
            }
        }
    }
}

// MARK: - Rhythm

private struct RhythmPane: View {
    @AppStorage(Prefs.sitMinutes) private var sitMinutes = 30
    @AppStorage(Prefs.standMinutes) private var standMinutes = 15
    @AppStorage(Prefs.playSound) private var playSound = true

    var body: some View {
        Form {
            PaneHeader(pane: .rhythm)
            Section {
                MinutesPicker(title: "Sit for", value: $sitMinutes, options: [15, 20, 25, 30, 40, 45, 60, 90])
                MinutesPicker(title: "Stand for", value: $standMinutes, options: [5, 10, 15, 20, 30, 45, 60])
                LabeledContent("One full cycle") {
                    Text(formatDuration(seconds: (sitMinutes + standMinutes) * 60))
                }
            } footer: {
                Text("Changes apply from the next sitting or standing block.")
                    .foregroundStyle(.secondary)
            }
            Section {
                Toggle("Play a sound with reminders", isOn: $playSound)
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Stretching

private struct StretchingPane: View {
    @AppStorage(Prefs.stretchOnStand) private var stretchOnStand = true
    @AppStorage(Prefs.stretchesPerRoutine) private var stretchesPerRoutine = 2

    var body: some View {
        Form {
            PaneHeader(pane: .stretching)
            Section {
                Toggle("Guided stretch before standing up", isOn: $stretchOnStand)
                Picker("Stretches per break", selection: $stretchesPerRoutine) {
                    ForEach(1...6, id: \.self) { count in
                        Text("\(count)").tag(count)
                    }
                }
                .disabled(!stretchOnStand)
            } footer: {
                Text("Stretches that work one side at a time are done for both sides.")
                    .foregroundStyle(.secondary)
            }
            Section {
                LabeledContent("Stretch list") {
                    HStack {
                        Button("Show in Finder") {
                            NSWorkspace.shared.activateFileViewerSelecting([StretchLibrary.fileURL])
                        }
                        Button("Edit…") { StretchLibrary().openInEditor() }
                    }
                }
            } footer: {
                Text("The list is a JSON file you can edit. Changes apply at the next break. Keep stretches gentle, and check with a physio if you have back or nerve pain.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Smart pausing

private struct PausingPane: View {
    @AppStorage(Prefs.idleMinutes) private var idleMinutes = 5
    @AppStorage(Prefs.respectCalls) private var respectCalls = true

    var body: some View {
        Form {
            PaneHeader(pane: .pausing)
            Section {
                MinutesPicker(title: "Pause when idle for", value: $idleMinutes, options: [2, 3, 5, 10, 15, 30])
            } footer: {
                Text("Idle means no keyboard or mouse activity. The timer also pauses when the screen locks or your Mac sleeps. After a break of 5 minutes or more, a fresh sitting block starts.")
                    .foregroundStyle(.secondary)
            }
            Section {
                Toggle("Hold reminders during calls", isOn: $respectCalls)
            } footer: {
                Text("A call is detected when any app is using the camera or microphone. The reminder appears when the call ends.")
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Buddy

private struct BuddyPane: View {
    @AppStorage(Prefs.buddyStyle) private var selected = BuddyStyle.pixelPip.rawValue

    private let columns = [GridItem(.adaptive(minimum: 130), spacing: 12)]

    var body: some View {
        Form {
            PaneHeader(pane: .buddy)
            Section {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(BuddyStyle.allCases) { style in
                        BuddyTile(style: style, isSelected: style.rawValue == selected) {
                            selected = style.rawValue
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            if let style = BuddyStyle(rawValue: selected), style.isPip {
                PipEditor(style: style)
            } else {
                Section {
                    Text("Choose Pixel Pip to customise how your buddy looks.")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .formStyle(.grouped)
    }
}

/// Customise the person buddy: skin, hair, clothes and glasses.
private struct PipEditor: View {
    let style: BuddyStyle
    @AppStorage(Prefs.pipLook) private var lookJSON = ""

    private var look: Binding<PipLook> {
        Binding(get: { PipLook.decode(lookJSON) }, set: { lookJSON = $0.json })
    }

    var body: some View {
        Section {
            HStack(spacing: 16) {
                Spacer()
                StretchFigure(animation: .named("wave"), style: style)
                    .frame(width: 144, height: 144)
                StretchFigure(animation: .named("hamstring"), style: style)
                    .frame(width: 144, height: 144)
                Spacer()
            }
            .padding(.vertical, 4)
        } header: {
            Text("Customise Pip")
        }

        Section {
            LabeledContent("Skin tone") { SwatchRow(swatches: Swatches.skin, selection: look.skin) }
            Picker("Hair style", selection: look.hairStyle) {
                ForEach(HairStyle.allCases) { Text($0.name).tag($0) }
            }
            .pickerStyle(.segmented)
            LabeledContent("Hair colour") { SwatchRow(swatches: Swatches.hair, selection: look.hairColor) }
            Toggle("Glasses", isOn: look.glasses)
        } footer: {
            if style != .pixelPip {
                Text("Hair style and glasses appear on Pixel Pip.")
                    .foregroundStyle(.secondary)
            }
        }

        Section {
            LabeledContent("Shirt") { SwatchRow(swatches: Swatches.clothes, selection: look.shirt) }
            LabeledContent("Trousers") { SwatchRow(swatches: Swatches.clothes, selection: look.pants) }
            LabeledContent("Shoes") { SwatchRow(swatches: Swatches.clothes, selection: look.shoes) }
        }

        Section {
            HStack {
                Button("Randomise") { look.wrappedValue = .random() }
                Spacer()
                Button("Reset to Default") { lookJSON = "" }
                    .disabled(look.wrappedValue == PipLook())
            }
        }
    }
}

/// A row of colour dots like the accent colour picker in System Settings.
private struct SwatchRow: View {
    let swatches: [Swatch]
    @Binding var selection: String

    var body: some View {
        HStack(spacing: 5) {
            ForEach(swatches) { swatch in
                let isSelected = swatch.id == selection
                Button {
                    selection = swatch.id
                } label: {
                    Circle()
                        .fill(swatch.color)
                        .overlay(Circle().strokeBorder(.black.opacity(0.15)))
                        .frame(width: 16, height: 16)
                        .padding(2)
                        .overlay(Circle().strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 2))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help(swatch.name)
                .accessibilityLabel(swatch.name)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}

private struct BuddyTile: View {
    let style: BuddyStyle
    let isSelected: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            VStack(spacing: 6) {
                StretchFigure(animation: .named("wave"), style: style)
                    .frame(width: 96, height: 96)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(.background.secondary, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 3)
                    )
                HStack(spacing: 4) {
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.accentColor)
                    }
                    Text(style.name)
                        .font(.callout.weight(isSelected ? .semibold : .regular))
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Appearance

private struct AppearancePane: View {
    @AppStorage(Prefs.panelTheme) private var theme = PanelTheme.liquidGlass.rawValue
    @AppStorage(Prefs.glassTint) private var tint = GlassTint.none.rawValue
    @AppStorage(Prefs.iconOnlyMenuBar) private var iconOnly = false

    var body: some View {
        let resolved = PanelTheme.resolved(theme)
        Form {
            Section("Menu bar") {
                Toggle("Show only the icon", isOn: $iconOnly)
                Text("Takes less room, so it's less likely to be hidden behind the notch. The time left is still in the menu.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            PaneHeader(pane: .appearance)
            Section {
                PanelPreview(theme: resolved, tint: GlassTint(rawValue: tint) ?? .none)
            }
            Section {
                Picker("Panel style", selection: $theme) {
                    ForEach(PanelTheme.allCases) { option in
                        Text(option.name).tag(option.rawValue)
                    }
                }
                .disabled(!PanelTheme.isGlassAvailable)

                Picker("Glass tint", selection: $tint) {
                    ForEach(GlassTint.allCases) { option in
                        Text(option.name).tag(option.rawValue)
                    }
                }
                .disabled(!resolved.usesGlass)
            } footer: {
                if !PanelTheme.isGlassAvailable {
                    Text("Liquid Glass needs macOS 26 or later.")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .formStyle(.grouped)
    }
}

/// A mock prompt card over a busy backdrop, so the glass has something to refract.
private struct PanelPreview: View {
    let theme: PanelTheme
    let tint: GlassTint

    var body: some View {
        ZStack {
            LinearGradient(colors: [.orange, .pink, .purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
            HStack(spacing: 18) {
                ForEach(0..<6) { i in
                    Circle()
                        .fill(.white.opacity(0.35))
                        .frame(width: 26, height: 26)
                        .offset(y: i.isMultiple(of: 2) ? -40 : 40)
                }
            }
            PreviewCard()
                .padding(14)
                .frame(width: 280)
                .panelBackground(theme, tint: tint, cornerRadius: 18)
        }
        .frame(height: 170)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .animation(.easeInOut(duration: 0.25), value: theme)
        .animation(.easeInOut(duration: 0.25), value: tint)
    }
}

private struct PreviewCard: View {
    @Environment(\.panelTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                StretchFigure(animation: .named("wave"))
                    .frame(width: 48, height: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Time to stand up!").font(.headline)
                    Text("Let's do a quick stretch.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }
            HStack {
                Spacer()
                Button("Snooze") {}
                    .secondaryButton(theme)
                Button("Let's go") {}
                    .prominentButton(theme)
            }
            .controlSize(.small)
        }
    }
}

// MARK: - Activity

/// Validated for colour-blind separation and contrast in light and dark mode.
private enum ActivityColor {
    static let sitting = Color(light: (0x00, 0x7A, 0xFF), dark: (0x0A, 0x84, 0xFF))
    static let standing = Color(red: 0xD9 / 255, green: 0x77 / 255, blue: 0x06 / 255)
}

private struct ActivityPane: View {
    @EnvironmentObject var stats: StatsStore
    @State private var hoveredDay: String?
    @State private var confirmingReset = false

    private struct Entry: Identifiable {
        let id: String
        let label: String
        let date: Date
        let stats: DayStats
    }

    var body: some View {
        let entries = stats.lastDays(7).reversed().map { day in
            Entry(id: day.date.formatted(.dateTime.year().month().day()),
                  label: day.date.formatted(.dateTime.weekday(.abbreviated)),
                  date: day.date, stats: day.stats)
        }
        let today = stats.today

        Form {
            PaneHeader(pane: .activity)
            Section("Today") {
                HStack(spacing: 0) {
                    StatTile(value: formatDuration(seconds: today.standSeconds), label: "Standing", swatch: ActivityColor.standing)
                    Divider()
                    StatTile(value: formatDuration(seconds: today.sitSeconds), label: "Sitting", swatch: ActivityColor.sitting)
                    Divider()
                    StatTile(value: "\(today.stretchesDone)", label: "Stretches", swatch: nil)
                }
                .padding(.vertical, 4)
            }
            Section("Last 7 days") {
                Chart {
                    ForEach(entries) { entry in
                        BarMark(x: .value("Day", entry.label),
                                y: .value("Minutes", entry.stats.sitSeconds / 60))
                            .foregroundStyle(by: .value("Activity", "Sitting"))
                        BarMark(x: .value("Day", entry.label),
                                y: .value("Minutes", entry.stats.standSeconds / 60))
                            .foregroundStyle(by: .value("Activity", "Standing"))
                    }
                    if let hoveredDay, let entry = entries.first(where: { $0.label == hoveredDay }) {
                        RuleMark(x: .value("Day", entry.label))
                            .foregroundStyle(.secondary.opacity(0.15))
                            .lineStyle(StrokeStyle(lineWidth: 28))
                            .zIndex(-1)
                            .annotation(position: .top, overflowResolution: .init(x: .fit, y: .disabled)) {
                                DayTooltip(date: entry.date, stats: entry.stats)
                            }
                    }
                }
                .chartForegroundStyleScale(["Sitting": ActivityColor.sitting, "Standing": ActivityColor.standing])
                .chartLegend(position: .top, alignment: .leading)
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisGridLine().foregroundStyle(.secondary.opacity(0.25))
                        AxisValueLabel {
                            if let minutes = value.as(Int.self) { Text(formatDuration(seconds: minutes * 60)) }
                        }
                    }
                }
                .chartXSelection(value: $hoveredDay)
                .frame(height: 180)
                .padding(.vertical, 6)
            }
            Section {
                ForEach(entries.reversed()) { entry in
                    LabeledContent {
                        Text("🧍 \(formatDuration(seconds: entry.stats.standSeconds))   🪑 \(formatDuration(seconds: entry.stats.sitSeconds))   🙆 \(entry.stats.stretchesDone)")
                            .monospacedDigit()
                    } label: {
                        Text(entry.date, format: .dateTime.weekday(.wide).day().month())
                    }
                }
            }
            Section {
                Button("Reset Stats…", role: .destructive) { confirmingReset = true }
            }
        }
        .formStyle(.grouped)
        .confirmationDialog("Reset all stats?", isPresented: $confirmingReset) {
            Button("Reset Stats", role: .destructive) { stats.reset() }
        } message: {
            Text("This clears sitting, standing and stretch counts for every day, including today. It can't be undone.")
        }
    }
}

private struct StatTile: View {
    let value: String
    let label: String
    let swatch: Color?

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.title2.weight(.semibold).monospacedDigit())
            HStack(spacing: 4) {
                if let swatch {
                    Circle().fill(swatch).frame(width: 7, height: 7)
                }
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

private struct DayTooltip: View {
    let date: Date
    let stats: DayStats

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(date, format: .dateTime.weekday(.wide).day().month())
                .font(.caption.weight(.semibold))
            row(ActivityColor.standing, "Standing", formatDuration(seconds: stats.standSeconds))
            row(ActivityColor.sitting, "Sitting", formatDuration(seconds: stats.sitSeconds))
            Text("\(stats.stretchesDone) stretches")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(8)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
    }

    private func row(_ color: Color, _ label: String, _ value: String) -> some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 2).fill(color).frame(width: 8, height: 8)
            Text(label).font(.caption)
            Spacer(minLength: 12)
            Text(value).font(.caption.monospacedDigit())
        }
    }
}

private extension Color {
    /// A colour with separate light- and dark-mode values.
    init(light: (Int, Int, Int), dark: (Int, Int, Int)) {
        self.init(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let (r, g, b) = isDark ? dark : light
            return NSColor(srgbRed: CGFloat(r) / 255, green: CGFloat(g) / 255, blue: CGFloat(b) / 255, alpha: 1)
        })
    }
}
