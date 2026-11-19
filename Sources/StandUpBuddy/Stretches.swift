import AppKit

struct Stretch: Codable, Identifiable {
    var id: String
    var name: String
    var emoji: String
    var instructions: String
    var seconds: Int
    /// When true the stretch is done once per side (two steps).
    var bothSides: Bool
    /// Which built-in demo to show; defaults to `id`. Unknown names show a generic reach.
    var animation: String?
}

struct StretchStep: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let emoji: String
    let instructions: String
    let seconds: Int
    let side: String?
    let animation: String
}

/// Loads the editable stretch list and hands out routines in rotation.
final class StretchLibrary {
    static let fileURL: URL = {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("StandUpBuddy", isDirectory: true)
        return dir.appendingPathComponent("stretches.json")
    }()

    private let rotationKey = "stretchRotation"
    /// Ids of the built-in stretches already offered, so new ones are added once and deleted ones stay deleted.
    private let knownDefaultsKey = "knownDefaultStretches"
    private static let firstReleaseIDs = ["hamstring", "figure4", "nerve-glide", "back-extension", "hip-flexor", "calf-raises"]

    init() {
        ensureFileExists()
        addNewDefaults()
    }

    /// Re-read on every routine so edits to the JSON apply without restarting.
    func load() -> [Stretch] {
        guard let data = try? Data(contentsOf: Self.fileURL),
              let list = try? JSONDecoder().decode([Stretch].self, from: data),
              !list.isEmpty
        else { return Self.defaults }
        return list
    }

    func nextRoutine(count: Int) -> [StretchStep] {
        let all = load()
        var index = UserDefaults.standard.integer(forKey: rotationKey)
        var steps: [StretchStep] = []
        for _ in 0..<min(max(count, 1), all.count) {
            let s = all[index % all.count]
            index += 1
            if s.bothSides {
                for side in ["left side", "right side"] {
                    steps.append(StretchStep(name: s.name, emoji: s.emoji, instructions: s.instructions, seconds: s.seconds, side: side, animation: s.animation ?? s.id))
                }
            } else {
                steps.append(StretchStep(name: s.name, emoji: s.emoji, instructions: s.instructions, seconds: s.seconds, side: nil, animation: s.animation ?? s.id))
            }
        }
        UserDefaults.standard.set(index % all.count, forKey: rotationKey)
        return steps
    }

    func openInEditor() {
        ensureFileExists()
        NSWorkspace.shared.open(Self.fileURL)
    }

    private func ensureFileExists() {
        let fm = FileManager.default
        guard !fm.fileExists(atPath: Self.fileURL.path) else { return }
        try? fm.createDirectory(at: Self.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        write(Self.defaults)
    }

    /// Appends built-in stretches added in an update to an existing list.
    private func addNewDefaults() {
        let store = UserDefaults.standard
        let known = Set(store.stringArray(forKey: knownDefaultsKey) ?? Self.firstReleaseIDs)
        let added = Self.defaults.filter { !known.contains($0.id) }
        store.set(Self.defaults.map(\.id), forKey: knownDefaultsKey)
        guard !added.isEmpty,
              let data = try? Data(contentsOf: Self.fileURL),
              var list = try? JSONDecoder().decode([Stretch].self, from: data)
        else { return }
        let present = Set(list.map(\.id))
        list += added.filter { !present.contains($0.id) }
        write(list)
    }

    private func write(_ list: [Stretch]) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        if let data = try? encoder.encode(list) {
            try? data.write(to: Self.fileURL)
        }
    }

    /// Gentle, desk-friendly starter set. Check with a physio which ones suit you.
    static let defaults: [Stretch] = [
        Stretch(id: "hamstring", name: "Standing hamstring stretch", emoji: "🦵",
                instructions: "Put one heel forward on the floor, toes up, knee soft. Hinge forward from the hips with a straight back until you feel a gentle pull behind the thigh.",
                seconds: 30, bothSides: true),
        Stretch(id: "figure4", name: "Standing figure-4", emoji: "🪑",
                instructions: "Hold the desk. Cross one ankle over the opposite knee and sit back slightly, as if into a chair, until you feel a stretch in the buttock.",
                seconds: 30, bothSides: true),
        Stretch(id: "nerve-glide", name: "Seated nerve glide", emoji: "🧘",
                instructions: "Sit tall. Slowly straighten one knee while pulling the toes up and looking up, then bend the knee and look down. Smooth and pain-free.",
                seconds: 30, bothSides: true),
        Stretch(id: "back-extension", name: "Standing back extension", emoji: "🙆",
                instructions: "Feet hip-width, hands on your lower back. Gently lean back a little, looking up, then return. Repeat slowly.",
                seconds: 20, bothSides: false),
        Stretch(id: "hip-flexor", name: "Hip flexor stretch", emoji: "🏃",
                instructions: "Hold the desk and step one foot back into a small lunge. Tuck the pelvis under and shift forward until the front of the back hip stretches.",
                seconds: 30, bothSides: true),
        Stretch(id: "calf-raises", name: "Calf raises & glute squeeze", emoji: "🦶",
                instructions: "Rise slowly onto your toes, squeeze your glutes at the top, then lower with control. Keep a steady rhythm.",
                seconds: 30, bothSides: false),
        Stretch(id: "quad-stretch", name: "Standing quad stretch", emoji: "🦩",
                instructions: "Hold the desk with one hand. Bend one knee and hold that ankle behind you, knees together and standing tall, until the front of the thigh stretches.",
                seconds: 30, bothSides: true),
        Stretch(id: "chest-opener", name: "Chest opener", emoji: "🙌",
                instructions: "Clasp your hands behind your back. Squeeze the shoulder blades together, lift the chest and raise the arms a little. Breathe slowly.",
                seconds: 20, bothSides: false),
        Stretch(id: "side-bend", name: "Standing side bend", emoji: "🌙",
                instructions: "Feet hip-width. Reach one arm overhead and lean gently to the other side, then switch. Keep both feet planted and move slowly.",
                seconds: 30, bothSides: false),
        Stretch(id: "calf-stretch", name: "Desk calf stretch", emoji: "👟",
                instructions: "Hands on the desk, step one foot back and press the heel into the floor with the back knee straight. Lean in until the calf stretches.",
                seconds: 30, bothSides: true),
        Stretch(id: "knee-hug", name: "Seated knee hug", emoji: "🤗",
                instructions: "Sit tall near the front of the chair. Lift one knee and hug it gently towards your chest, keeping your back straight and shoulders relaxed.",
                seconds: 30, bothSides: true),
        Stretch(id: "neck-release", name: "Neck & shoulder release", emoji: "🙇",
                instructions: "Stand or sit tall. Slowly lower your chin towards your chest and hold, then lift back up and roll your shoulders back a few times. No forcing.",
                seconds: 20, bothSides: false),
    ]
}
