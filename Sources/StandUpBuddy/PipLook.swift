import SwiftUI

struct Swatch: Identifiable, Hashable {
    let id: String
    let name: String
    let r: Double, g: Double, b: Double

    var color: Color { Color(red: r, green: g, blue: b) }
}

enum Swatches {
    static let skin: [Swatch] = [
        Swatch(id: "skin1", name: "Light", r: 1.0, g: 0.87, b: 0.75),
        Swatch(id: "skin2", name: "Fair", r: 0.98, g: 0.8, b: 0.64),
        Swatch(id: "skin3", name: "Medium", r: 0.9, g: 0.68, b: 0.5),
        Swatch(id: "skin4", name: "Tan", r: 0.76, g: 0.53, b: 0.36),
        Swatch(id: "skin5", name: "Brown", r: 0.56, g: 0.37, b: 0.24),
        Swatch(id: "skin6", name: "Deep", r: 0.38, g: 0.25, b: 0.17),
    ]

    static let hair: [Swatch] = [
        Swatch(id: "black", name: "Black", r: 0.16, g: 0.13, b: 0.13),
        Swatch(id: "darkBrown", name: "Dark brown", r: 0.38, g: 0.23, b: 0.15),
        Swatch(id: "brown", name: "Brown", r: 0.58, g: 0.38, b: 0.22),
        Swatch(id: "blonde", name: "Blonde", r: 0.93, g: 0.78, b: 0.42),
        Swatch(id: "ginger", name: "Ginger", r: 0.82, g: 0.4, b: 0.16),
        Swatch(id: "grey", name: "Grey", r: 0.72, g: 0.72, b: 0.74),
        Swatch(id: "pink", name: "Pink", r: 0.95, g: 0.5, b: 0.7),
        Swatch(id: "blue", name: "Blue", r: 0.32, g: 0.52, b: 0.92),
    ]

    static let clothes: [Swatch] = [
        Swatch(id: "orange", name: "Orange", r: 0.98, g: 0.56, b: 0.22),
        Swatch(id: "red", name: "Red", r: 0.88, g: 0.26, b: 0.26),
        Swatch(id: "yellow", name: "Yellow", r: 0.98, g: 0.82, b: 0.3),
        Swatch(id: "green", name: "Green", r: 0.36, g: 0.7, b: 0.38),
        Swatch(id: "teal", name: "Teal", r: 0.2, g: 0.65, b: 0.66),
        Swatch(id: "blue", name: "Blue", r: 0.3, g: 0.55, b: 0.95),
        Swatch(id: "denim", name: "Denim", r: 0.27, g: 0.42, b: 0.72),
        Swatch(id: "purple", name: "Purple", r: 0.58, g: 0.4, b: 0.85),
        Swatch(id: "pink", name: "Pink", r: 0.95, g: 0.55, b: 0.72),
        Swatch(id: "white", name: "White", r: 0.94, g: 0.94, b: 0.92),
        Swatch(id: "grey", name: "Grey", r: 0.6, g: 0.62, b: 0.66),
        Swatch(id: "charcoal", name: "Charcoal", r: 0.22, g: 0.22, b: 0.27),
        Swatch(id: "khaki", name: "Khaki", r: 0.76, g: 0.68, b: 0.48),
        Swatch(id: "brown", name: "Brown", r: 0.5, g: 0.33, b: 0.22),
    ]

    static func find(_ id: String, in list: [Swatch]) -> Swatch {
        list.first { $0.id == id } ?? list[0]
    }
}

enum HairStyle: String, Codable, CaseIterable, Identifiable {
    case short, long, buzz, bun

    var id: String { rawValue }
    var name: String { rawValue.capitalized }
}

/// How the person buddy looks. Saved as JSON in UserDefaults under `Prefs.pipLook`.
struct PipLook: Codable, Equatable {
    var skin = "skin2"
    var hairColor = "darkBrown"
    var hairStyle: HairStyle = .short
    var shirt = "orange"
    var pants = "denim"
    var shoes = "charcoal"
    var glasses = false

    static func decode(_ json: String) -> PipLook {
        guard let data = json.data(using: .utf8),
              let look = try? JSONDecoder().decode(PipLook.self, from: data)
        else { return PipLook() }
        return look
    }

    var json: String {
        guard let data = try? JSONEncoder().encode(self) else { return "" }
        return String(decoding: data, as: UTF8.self)
    }

    static func random() -> PipLook {
        PipLook(
            skin: Swatches.skin.randomElement()!.id,
            hairColor: Swatches.hair.randomElement()!.id,
            hairStyle: HairStyle.allCases.randomElement()!,
            shirt: Swatches.clothes.randomElement()!.id,
            pants: Swatches.clothes.randomElement()!.id,
            shoes: Swatches.clothes.randomElement()!.id,
            glasses: Bool.random())
    }
}

extension BuddyCharacter {
    static func pip(_ look: PipLook) -> BuddyCharacter {
        let skin = Swatches.find(look.skin, in: Swatches.skin).color
        let shirt = Swatches.find(look.shirt, in: Swatches.clothes).color
        let pants = Swatches.find(look.pants, in: Swatches.clothes).color
        return BuddyCharacter(
            kind: .human,
            skin: skin,
            hair: Swatches.find(look.hairColor, in: Swatches.hair).color,
            shirt: shirt,
            shirtShade: shirt.mix(with: .black, by: 0.2),
            pants: pants,
            pantsShade: pants.mix(with: .black, by: 0.25),
            shoes: Swatches.find(look.shoes, in: Swatches.clothes).color,
            hands: skin,
            eye: Color(red: 0.12, green: 0.1, blue: 0.15),
            accent: Color(red: 1.0, green: 0.55, blue: 0.6),
            hairStyle: look.hairStyle,
            glasses: look.glasses)
    }
}
