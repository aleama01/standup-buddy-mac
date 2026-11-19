import SwiftUI

enum BuddyStyle: String, CaseIterable, Identifiable {
    case pixelPip, pixelRobot, pixelCat, pixelFrog, pixelPanda, pixelAstronaut, classic

    var id: String { rawValue }

    var name: String {
        switch self {
        case .pixelPip: "Pixel Pip"
        case .pixelRobot: "Pixel Robot"
        case .pixelCat: "Pixel Cat"
        case .pixelFrog: "Pixel Frog"
        case .pixelPanda: "Pixel Panda"
        case .pixelAstronaut: "Pixel Astronaut"
        case .classic: "Classic"
        }
    }

    var isPixel: Bool { self != .classic }
    var isPip: Bool { self == .pixelPip }

    /// nil for the classic stick figure. The person uses the customised look.
    func character(look: PipLook) -> BuddyCharacter? {
        switch self {
        case .pixelPip: .pip(look)
        case .pixelRobot: .robot
        case .pixelCat: .cat
        case .pixelFrog: .frog
        case .pixelPanda: .panda
        case .pixelAstronaut: .astronaut
        case .classic: nil
        }
    }
}

// MARK: - Characters

struct BuddyCharacter {
    enum Kind { case human, robot, cat, frog, panda, astronaut }

    var kind: Kind
    var skin: Color
    var hair: Color
    var shirt: Color
    var shirtShade: Color
    var pants: Color
    var pantsShade: Color
    var shoes: Color
    var hands: Color
    var eye: Color
    var accent: Color
    /// Person only: drawn by the pixel style.
    var hairStyle: HairStyle = .short
    var glasses = false
    /// Arms in a different colour from the torso (the panda).
    var sleeve: Color?
    /// A lighter patch on the front of the torso (the frog).
    var belly: Color?

    var arm: Color { sleeve ?? shirt }
    var armShade: Color { sleeve.map { $0.mix(with: .black, by: 0.2) } ?? shirtShade }

    static let robot = BuddyCharacter(
        kind: .robot,
        skin: Color(red: 0.78, green: 0.81, blue: 0.86),
        hair: Color(red: 0.16, green: 0.2, blue: 0.3),
        shirt: Color(red: 0.56, green: 0.62, blue: 0.7),
        shirtShade: Color(red: 0.42, green: 0.47, blue: 0.55),
        pants: Color(red: 0.42, green: 0.46, blue: 0.53),
        pantsShade: Color(red: 0.31, green: 0.34, blue: 0.41),
        shoes: Color(red: 0.24, green: 0.26, blue: 0.31),
        hands: Color(red: 0.78, green: 0.81, blue: 0.86),
        eye: Color(red: 0.35, green: 0.95, blue: 1.0),
        accent: Color(red: 1.0, green: 0.35, blue: 0.35))

    static let cat = BuddyCharacter(
        kind: .cat,
        skin: Color(red: 1.0, green: 0.68, blue: 0.32),
        hair: Color(red: 0.85, green: 0.48, blue: 0.18),
        shirt: Color(red: 1.0, green: 0.66, blue: 0.3),
        shirtShade: Color(red: 0.86, green: 0.5, blue: 0.2),
        pants: Color(red: 1.0, green: 0.66, blue: 0.3),
        pantsShade: Color(red: 0.86, green: 0.5, blue: 0.2),
        shoes: Color(red: 1.0, green: 0.92, blue: 0.8),
        hands: Color(red: 1.0, green: 0.92, blue: 0.8),
        eye: Color(red: 0.12, green: 0.1, blue: 0.15),
        accent: Color(red: 1.0, green: 0.55, blue: 0.6))

    static let frog = BuddyCharacter(
        kind: .frog,
        skin: Color(red: 0.47, green: 0.78, blue: 0.35),
        hair: Color(red: 0.3, green: 0.58, blue: 0.24),
        shirt: Color(red: 0.44, green: 0.75, blue: 0.33),
        shirtShade: Color(red: 0.33, green: 0.6, blue: 0.25),
        pants: Color(red: 0.4, green: 0.7, blue: 0.3),
        pantsShade: Color(red: 0.3, green: 0.55, blue: 0.22),
        shoes: Color(red: 0.32, green: 0.6, blue: 0.24),
        hands: Color(red: 0.52, green: 0.83, blue: 0.4),
        eye: Color(red: 0.12, green: 0.1, blue: 0.15),
        accent: Color(red: 1.0, green: 0.55, blue: 0.6),
        belly: Color(red: 0.88, green: 0.92, blue: 0.62))

    static let panda = BuddyCharacter(
        kind: .panda,
        skin: Color(red: 0.96, green: 0.96, blue: 0.94),
        hair: Color(red: 0.17, green: 0.17, blue: 0.2),
        shirt: Color(red: 0.95, green: 0.95, blue: 0.93),
        shirtShade: Color(red: 0.8, green: 0.8, blue: 0.79),
        pants: Color(red: 0.2, green: 0.2, blue: 0.23),
        pantsShade: Color(red: 0.13, green: 0.13, blue: 0.15),
        shoes: Color(red: 0.13, green: 0.13, blue: 0.15),
        hands: Color(red: 0.16, green: 0.16, blue: 0.19),
        eye: Color(red: 0.97, green: 0.97, blue: 1.0),
        accent: Color(red: 1.0, green: 0.6, blue: 0.68),
        sleeve: Color(red: 0.2, green: 0.2, blue: 0.23))

    static let astronaut = BuddyCharacter(
        kind: .astronaut,
        skin: Color(red: 0.94, green: 0.95, blue: 0.97),
        hair: Color(red: 0.24, green: 0.34, blue: 0.56),
        shirt: Color(red: 0.92, green: 0.93, blue: 0.95),
        shirtShade: Color(red: 0.74, green: 0.76, blue: 0.81),
        pants: Color(red: 0.88, green: 0.89, blue: 0.92),
        pantsShade: Color(red: 0.7, green: 0.72, blue: 0.77),
        shoes: Color(red: 0.42, green: 0.45, blue: 0.52),
        hands: Color(red: 0.98, green: 0.55, blue: 0.22),
        eye: Color(red: 0.12, green: 0.1, blue: 0.15),
        accent: Color(red: 0.98, green: 0.55, blue: 0.22))
}

// MARK: - Body parts

/// A filled shape in figure space. Parts are listed back to front.
struct Part {
    enum Shape {
        case capsule(CGPoint, CGPoint, CGFloat)
        case circle(CGPoint, CGFloat)
        /// center, half width, half height, rotation (radians)
        case box(CGPoint, CGFloat, CGFloat, Double)
        case triangle(CGPoint, CGPoint, CGPoint)
        /// The part of a circle past `threshold` along `direction` (for hair).
        case cap(CGPoint, CGFloat, CGVector, CGFloat)
    }

    var shape: Shape
    var color: Color
    /// Details like eyes sit inside the silhouette and get no outline.
    var outlined = true
    /// Pixel style: parts in the same group are shaded as one piece.
    var group = 0
    /// Pixel style: false for details that keep their flat colour.
    var shaded = true

    init(shape: Shape, color: Color, outlined: Bool = true, group: Int = 0, shaded: Bool = true) {
        self.shape = shape
        self.color = color
        self.outlined = outlined
        self.group = group
        self.shaded = shaded
    }

    func contains(_ p: CGPoint) -> Bool {
        switch shape {
        case let .capsule(a, b, r):
            return distance(p, toSegment: a, b) <= r
        case let .circle(c, r):
            return hypot(p.x - c.x, p.y - c.y) <= r
        case let .box(c, hw, hh, angle):
            let dx = p.x - c.x, dy = p.y - c.y
            let lx = dx * cos(angle) + dy * sin(angle)
            let ly = -dx * sin(angle) + dy * cos(angle)
            return abs(lx) <= hw && abs(ly) <= hh
        case let .triangle(a, b, c):
            func side(_ p1: CGPoint, _ p2: CGPoint) -> CGFloat {
                (p.x - p2.x) * (p1.y - p2.y) - (p1.x - p2.x) * (p.y - p2.y)
            }
            let d1 = side(a, b), d2 = side(b, c), d3 = side(c, a)
            let hasNeg = d1 < 0 || d2 < 0 || d3 < 0
            let hasPos = d1 > 0 || d2 > 0 || d3 > 0
            return !(hasNeg && hasPos)
        case let .cap(c, r, dir, threshold):
            let dx = p.x - c.x, dy = p.y - c.y
            return hypot(dx, dy) <= r && dx * dir.dx + dy * dir.dy > threshold
        }
    }

    var path: Path {
        switch shape {
        case let .capsule(a, b, r):
            return Path { $0.move(to: a); $0.addLine(to: b) }
                .strokedPath(StrokeStyle(lineWidth: r * 2, lineCap: .round))
        case let .circle(c, r):
            return Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2))
        case let .box(c, hw, hh, angle):
            let transform = CGAffineTransform(rotationAngle: angle)
                .concatenating(CGAffineTransform(translationX: c.x, y: c.y))
            return Path(roundedRect: CGRect(x: -hw, y: -hh, width: hw * 2, height: hh * 2), cornerRadius: min(hw, hh) * 0.3)
                .applying(transform)
        case let .triangle(a, b, c):
            return Path { $0.addLines([a, b, c]); $0.closeSubpath() }
        case let .cap(c, r, dir, threshold):
            let perp = CGVector(dx: -dir.dy, dy: dir.dx)
            let near = CGPoint(x: c.x + dir.dx * threshold, y: c.y + dir.dy * threshold)
            let far = CGPoint(x: c.x + dir.dx * r * 2, y: c.y + dir.dy * r * 2)
            let halfPlane = Path {
                $0.addLines([
                    CGPoint(x: near.x + perp.dx * r * 2, y: near.y + perp.dy * r * 2),
                    CGPoint(x: far.x + perp.dx * r * 2, y: far.y + perp.dy * r * 2),
                    CGPoint(x: far.x - perp.dx * r * 2, y: far.y - perp.dy * r * 2),
                    CGPoint(x: near.x - perp.dx * r * 2, y: near.y - perp.dy * r * 2),
                ])
                $0.closeSubpath()
            }
            return Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)).intersection(halfPlane)
        }
    }

    private func distance(_ p: CGPoint, toSegment a: CGPoint, _ b: CGPoint) -> CGFloat {
        let abx = b.x - a.x, aby = b.y - a.y
        let lengthSquared = abx * abx + aby * aby
        var t = lengthSquared > 0 ? ((p.x - a.x) * abx + (p.y - a.y) * aby) / lengthSquared : 0
        t = min(max(t, 0), 1)
        return hypot(p.x - (a.x + abx * t), p.y - (a.y + aby * t))
    }
}

// MARK: - Building a character from a skeleton

enum FigureRenderer {
    static let outline = Color(red: 0.13, green: 0.11, blue: 0.18)
    static let deskColor = Color(red: 0.62, green: 0.64, blue: 0.69)
    static let chairColor = Color(red: 0.62, green: 0.46, blue: 0.33)

    static func draw(_ skeleton: Skeleton, prop: Prop, style: BuddyStyle, look: PipLook, time: Double, in ctx: inout GraphicsContext) {
        guard let character = style.character(look: look) else {
            ClassicRenderer.draw(skeleton, prop: prop, in: &ctx)
            return
        }
        PixelRenderer.draw(skeleton, prop: prop, character: character, time: time, in: &ctx)
    }

    static func drawFront(_ f: FrontSkeleton, style: BuddyStyle, look: PipLook, time: Double, in ctx: inout GraphicsContext) {
        guard let character = style.character(look: look) else {
            FrontParts.drawClassic(f, in: &ctx)
            return
        }
        PixelRenderer.drawFront(f, character: character, time: time, in: &ctx)
    }

    static func propParts(_ prop: Prop, hip: CGPoint) -> [Part] {
        let groundY = Metrics.groundY
        func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color) -> Part {
            Part(shape: .box(CGPoint(x: x + w / 2, y: y + h / 2), w / 2, h / 2, 0), color: color)
        }
        switch prop {
        case .none:
            return []
        case .desk:
            let top = groundY - 51
            return [
                rect(106, top + 4, 4, groundY - top - 4, deskColor),
                rect(60, top, 56, 5, deskColor),
            ]
        case .chair:
            let seatY = hip.y + 4
            return [
                rect(hip.x - 15, seatY - 27, 4, 27, chairColor),
                rect(hip.x - 14, seatY + 4, 3.5, groundY - seatY - 4, chairColor),
                rect(hip.x + 4, seatY + 4, 3.5, groundY - seatY - 4, chairColor),
                rect(hip.x - 15, seatY, 24, 4.5, chairColor),
            ]
        }
    }
}
