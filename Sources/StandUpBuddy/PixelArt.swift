import SwiftUI

enum HeadView {
    case side, front
}

/// Hand-drawn head, stamped on top of the rasterised body.
/// Each character in a row maps to a colour through `palette`; '.' is transparent.
/// 'e' marks the eye; it is moved for looking up/down and closed for blinking.
struct HeadSprite {
    let rows: [String]
    let palette: [Character: Color]
    /// What to paint where the eye used to be when it moves or blinks.
    let eyeBackground: Character
    /// Drawn over the finished head, after the eyes (glasses).
    var overlay: [String] = []

    var width: Int { rows.first?.count ?? 0 }
    var height: Int { rows.count }

    static func make(_ c: BuddyCharacter, view: HeadView) -> HeadSprite {
        switch c.kind {
        case .human: person(c, view: view)
        case .robot: robot(c, view: view)
        case .cat: cat(c, view: view)
        case .frog: frog(c, view: view)
        case .panda: panda(c, view: view)
        case .astronaut: astronaut(c, view: view)
        }
    }

    /// Later layers replace earlier ones wherever they aren't '.'.
    private static func layered(_ layers: [[String]]) -> [String] {
        guard var result = layers.first?.map(Array.init) else { return [] }
        for layer in layers.dropFirst() {
            for (row, line) in layer.enumerated() where row < result.count {
                for (col, char) in line.enumerated() where char != "." && col < result[row].count {
                    result[row][col] = char
                }
            }
        }
        return result.map { String($0) }
    }

    // MARK: Person (14×14: a bare head, then hair and glasses layers)

    private static func person(_ c: BuddyCharacter, view: HeadView) -> HeadSprite {
        let face = view == .side ? PersonArt.sideFace : PersonArt.frontFace
        let hair = PersonArt.hair(c.hairStyle, view: view)
        let skinShadow = c.skin.mix(with: Color(red: 0.55, green: 0.28, blue: 0.2), by: 0.3)
        return HeadSprite(
            rows: layered([face, hair]),
            palette: [
                "h": c.hair, "H": c.hair.mix(with: .white, by: 0.25), "k": c.hair.mix(with: .black, by: 0.3),
                "s": c.skin, "S": skinShadow, "E": skinShadow, "L": c.skin.mix(with: .white, by: 0.35),
                "e": c.eye, "b": c.accent, "m": c.skin.mix(with: Color(red: 0.6, green: 0.2, blue: 0.2), by: 0.45),
                "G": Color(red: 0.3, green: 0.3, blue: 0.38),
            ],
            eyeBackground: "s",
            overlay: c.glasses ? (view == .side ? PersonArt.sideGlasses : PersonArt.frontGlasses) : [])
    }

    // MARK: Robot

    private static func robot(_ c: BuddyCharacter, view: HeadView) -> HeadSprite {
        let rows = view == .side ? [
            ".....R......",
            ".....a......",
            "..gggggggg..",
            ".gLLLLLLggg.",
            ".gLgggggggdd",
            ".gggvvvvvvvd",
            ".gggvvvvevvd",
            ".gggvvvvevvd",
            ".gggggggggd.",
            ".dgggggggdd.",
            "..dddddddd..",
        ] : [
            ".....RR.....",
            ".....aa.....",
            ".gggggggggg.",
            "gLLLLLLLLLgd",
            "gLgggggggggd",
            "gvvvvvvvvvvd",
            "gvvevvvvevvd",
            "gvvevvvvevvd",
            "gggggggggggd",
            "dgggggggggdd",
            ".dddddddddd.",
        ]
        return HeadSprite(rows: rows, palette: [
            "g": c.skin, "L": c.skin.mix(with: .white, by: 0.45), "d": c.skin.mix(with: .black, by: 0.3),
            "a": c.shirtShade, "R": c.accent, "v": c.hair, "e": c.eye,
        ], eyeBackground: "v")
    }

    // MARK: Cat

    private static func cat(_ c: BuddyCharacter, view: HeadView) -> HeadSprite {
        let rows = view == .side ? [
            "..f.....f...",
            ".ffp...fpf..",
            ".fffffffff..",
            "fffFFFffffff",
            "ffFFffffffff",
            "ffffffffefff",
            "ffffffffefcc",
            "fdfffffffccn",
            "fdffffffcccc",
            ".dfffffcccc.",
            "..dffffccc..",
            "...dddddd...",
        ] : [
            ".f........f.",
            "fpf......fpf",
            "fpffffffffpf",
            "ffffFFFFffff",
            "ffFFffffffff",
            "fffeffffefff",
            "fffeffffefff",
            "fbffccccffbf",
            "dfffcnncfffd",
            ".dffccccffd.",
            "..dffffffd..",
            "...dddddd...",
        ]
        return HeadSprite(rows: rows, palette: [
            "f": c.skin, "F": c.skin.mix(with: .white, by: 0.3), "d": c.skin.mix(with: .black, by: 0.22),
            "p": c.accent, "n": c.accent, "b": c.accent.opacity(0.7), "c": c.shoes, "e": c.eye,
        ], eyeBackground: "f")
    }

    // MARK: Frog

    private static func frog(_ c: BuddyCharacter, view: HeadView) -> HeadSprite {
        let rows = view == .side ? [
            ".....gggg...",
            "....gWWWWg..",
            "....gWWeeg..",
            "..gggWWeegg.",
            ".gLLgggggggg",
            ".gLggggggggg",
            ".ggggggggggg",
            ".gggggmmmmmm",
            ".gggggggbggd",
            ".dgyyyyyyygd",
            "..dddddddd..",
        ] : [
            ".gggg..gggg.",
            "gWWWWggWWWWg",
            "gWeeWggWeeWg",
            "gWeeWggWeeWg",
            "gLLggggggggg",
            "gggggggggggg",
            "gbmggggggmbg",
            "gggmmmmmmggg",
            "dgyyyyyyyygd",
            ".dyyyyyyyyd.",
            "..dddddddd..",
        ]
        return HeadSprite(rows: rows, palette: [
            "g": c.skin, "L": c.skin.mix(with: .white, by: 0.35), "d": c.skin.mix(with: .black, by: 0.25),
            "W": Color(red: 0.98, green: 0.98, blue: 0.95), "e": c.eye, "b": c.accent,
            "m": c.skin.mix(with: .black, by: 0.5), "y": c.belly ?? c.skin,
        ], eyeBackground: "W")
    }

    // MARK: Panda

    private static func panda(_ c: BuddyCharacter, view: HeadView) -> HeadSprite {
        let rows = view == .side ? [
            ".kkk........",
            ".kkkwwwwww..",
            "..wWWwwwwww.",
            ".wWwwwwwwwww",
            ".wwwwwwkkkww",
            ".wwwwwwkekww",
            ".wwwwwwkekww",
            ".wwwwwwwbwkk",
            ".wwwwwwwwwww",
            ".dwwwwwwwwd.",
            "..dddddddd..",
        ] : [
            "kk........kk",
            "kkkwwwwwwkkk",
            ".kwwwwwwwwk.",
            "wwWWwwwwwwww",
            "wkkkwwwwkkkw",
            "wkekwwwwkekw",
            "wkekwwwwkekw",
            "wbkwwkkwwkbw",
            "wwwwwmmwwwww",
            "dwwwwwwwwwwd",
            ".dwwwwwwwwd.",
            "..dddddddd..",
        ]
        return HeadSprite(rows: rows, palette: [
            "w": c.skin, "W": .white, "d": c.skin.mix(with: Color(red: 0.4, green: 0.4, blue: 0.5), by: 0.3),
            "k": c.hair, "e": c.eye, "b": c.accent, "m": c.hair.mix(with: c.skin, by: 0.3),
        ], eyeBackground: "k")
    }

    // MARK: Astronaut

    private static func astronaut(_ c: BuddyCharacter, view: HeadView) -> HeadSprite {
        let rows = view == .side ? [
            "...wwwwww...",
            ".wwWWwwwwww.",
            ".wWwwwwvvvvw",
            "wwwwwwvGsssv",
            "wwwwwwvssesv",
            "wwwwwwvssesv",
            "wwwwwwvsssmv",
            "wwwwwwvvvvvv",
            "dwwwwwwwwwwd",
            ".dwwwwwwwwd.",
            "..dddddddd..",
        ] : [
            "...wwwwww...",
            ".wwWWwwwwwd.",
            ".wvvvvvvvvwd",
            "wwvGsssssvwd",
            "wwvsesssesvd",
            "wwvsesssesvd",
            "wwvssmmssvwd",
            "wwvvvvvvvvwd",
            "dwwwwwwwwwdd",
            ".dwwwwwwwdd.",
            "..dddddddd..",
        ]
        let face = Color(red: 0.98, green: 0.8, blue: 0.64)
        return HeadSprite(rows: rows, palette: [
            "w": c.skin, "W": .white, "d": c.skin.mix(with: Color(red: 0.4, green: 0.45, blue: 0.6), by: 0.35),
            "v": c.hair, "G": Color(red: 0.8, green: 0.92, blue: 1.0), "s": face, "e": c.eye,
            "m": face.mix(with: Color(red: 0.6, green: 0.2, blue: 0.2), by: 0.45),
        ], eyeBackground: "s")
    }
}

/// Pixel maps for the person. Faces are bare heads; hair and glasses are layered on top.
enum PersonArt {
    static let sideFace = [
        "..............",
        "..............",
        "....ssssss....",
        "...sssssssss..",
        "..sssssssssss.",
        "..sssssssssss.",
        ".ssssssssssss.",
        ".ssssssssssss.",
        ".ssssssssseLs.",
        ".ssssEssssess.",
        ".sssssssssbss.",
        "..sssssssssm..",
        "...sSssssSS...",
        ".....SSSS.....",
    ]

    static let frontFace = [
        "..............",
        "..............",
        "....ssssss....",
        "...ssssssss...",
        "..ssssssssss..",
        ".ssssssssssss.",
        ".ssssssssssss.",
        ".ssssssssssss.",
        ".sssessssesss.",
        "EsssessssesssE",
        ".ssbssssssbss.",
        ".sssssmmsssss.",
        "..SssssssssS..",
        "....SSSSSS....",
    ]

    static let sideGlasses = [
        "", "", "", "", "", "", "",
        ".........GGG..",
        ".....GGGGG.G..",
        ".........G.G..",
    ]

    static let frontGlasses = [
        "", "", "", "", "", "", "",
        "...GGG..GGG...",
        "..GG.GGGG.GG..",
        "...G.G..G.G...",
    ]

    static func hair(_ style: HairStyle, view: HeadView) -> [String] {
        switch (style, view) {
        case (.short, .side): return sideShort
        case (.long, .side): return sideLong
        case (.buzz, .side): return sideBuzz
        case (.bun, .side): return sideBun
        case (.short, .front): return frontShort
        case (.long, .front): return frontLong
        case (.buzz, .front): return frontBuzz
        case (.bun, .front): return frontBun
        }
    }

    private static let sideShort = [
        "..............",
        "..............",
        "....hhhhhh....",
        "...hHHhhhhhh..",
        "..hHHhhhhhhhh.",
        "..hhhhhhhhhhh.",
        ".khhhhhhhh.hh.",
        ".khhhh........",
        ".khhh.........",
        ".khh..........",
        ".kkh..........",
        "..kh..........",
        "...k..........",
    ]

    private static let sideLong = [
        "..............",
        "..............",
        "....hhhhhh....",
        "...hHHhhhhhh..",
        "..hHHhhhhhhhh.",
        "..hhhhhhhhhhh.",
        ".khhhhhhhh.hh.",
        ".khhhhh.......",
        ".khhhh........",
        ".khhhh........",
        ".khhhh........",
        ".khhhh........",
        ".khhhh........",
        "..kkkh........",
    ]

    private static let sideBuzz = [
        "..............",
        "..............",
        "....kkkkkk....",
        "...khhhhhhhk..",
        "..kh..........",
        "..kh..........",
        ".kh...........",
        ".k............",
        ".k............",
    ]

    private static let sideBun = [
        "..hhh.........",
        ".hHhhh........",
        ".hhhhhhhhh....",
        "...hHHhhhhhh..",
        "..hHHhhhhhhhh.",
        "..hhhhhhhhhhh.",
        ".khhhhhhhh.hh.",
        ".khhhh........",
        ".khhh.........",
        ".khh..........",
        ".kkh..........",
        "..kh..........",
        "...k..........",
    ]

    private static let frontShort = [
        "..............",
        "..............",
        "....hhhhhh....",
        "...hHHhhhhh...",
        "..hHHhhhhhhh..",
        ".hhhhhhhhhhhh.",
        ".hhhhhhh.hhhh.",
        ".hh.......hhh.",
        ".h..........h.",
    ]

    private static let frontLong = [
        "..............",
        "..............",
        "....hhhhhh....",
        "...hHHhhhhh...",
        "..hHHhhhhhhh..",
        ".hhhhhhhhhhhh.",
        ".hhhhhhh.hhhh.",
        "hhh.......hhhh",
        "hh..........hh",
        "hh..........hh",
        "hh..........hh",
        "hh..........hh",
        "kh..........hk",
        ".k..........k.",
    ]

    private static let frontBuzz = [
        "..............",
        "..............",
        "....kkkkkk....",
        "...khhhhhhk...",
        "..kh......hk..",
        ".k..........k.",
    ]

    private static let frontBun = [
        ".....hhhh.....",
        ".....hHhh.....",
        "....hhhhhh....",
        "...hHHhhhhh...",
        "..hHHhhhhhhh..",
        ".hhhhhhhhhhhh.",
        ".hhhhhhh.hhhh.",
        ".hh.......hhh.",
        ".h..........h.",
    ]
}

/// Code-generated pixel art: the body is rasterised from shapes onto a 48×48 grid,
/// then shaded, separated, outlined and topped with a hand-drawn head.
enum PixelRenderer {
    static let grid = 48
    private static var cell: CGFloat { Metrics.unit / CGFloat(grid) }

    private enum Group {
        static let prop = 1, tail = 9, backLeg = 10, backArm = 11, torso = 12, frontLeg = 13, frontArm = 14, head = 20
        /// Groups that get a dark line where they overlap something behind them.
        static let front: Set<Int> = [frontLeg, frontArm, head]
    }

    private struct Cell {
        var color: Color
        var group: Int
        var shaded: Bool
    }

    private static let floorTop = Color(red: 0.6, green: 0.64, blue: 0.56)
    private static let floor = Color(red: 0.6, green: 0.64, blue: 0.56).opacity(0.4)
    private static let floorShadow = Color(red: 0.42, green: 0.45, blue: 0.4)

    /// Side view, used by every stretch.
    static func draw(_ s: Skeleton, prop: Prop, character c: BuddyCharacter, time: Double, in ctx: inout GraphicsContext) {
        let parts = FigureRenderer.propParts(prop, hip: s.hip).map { Part(shape: $0.shape, color: $0.color, group: Group.prop) }
            + bodyParts(s, c)
        let eyeShift = s.faceAngle > 15 ? 1 : (s.faceAngle < -15 ? -1 : 0)
        render(parts, head: .make(c, view: .side), headCenter: s.headCenter(radius: 12), eyeShift: eyeShift,
               eyeColor: c.eye, time: time, shadowX: s.hip.x, in: &ctx)
    }

    /// Facing the viewer, used for the wave.
    static func drawFront(_ f: FrontSkeleton, character c: BuddyCharacter, time: Double, in ctx: inout GraphicsContext) {
        render(FrontParts.body(f, c), head: .make(c, view: .front), headCenter: f.headCenter(radius: 12), eyeShift: 0,
               eyeColor: c.eye, time: time, shadowX: f.hip.x, in: &ctx)
    }

    private static func render(_ parts: [Part], head: HeadSprite, headCenter: CGPoint, eyeShift: Int, eyeColor: Color,
                               time: Double, shadowX: CGFloat, in ctx: inout GraphicsContext) {
        let n = grid
        var cells = [Cell?](repeating: nil, count: n * n)

        // 1. Rasterise the body and props (later parts are in front).
        for y in 0..<n {
            for x in 0..<n {
                let p = CGPoint(x: (CGFloat(x) + 0.5) * cell, y: (CGFloat(y) + 0.5) * cell)
                if let part = parts.last(where: { $0.contains(p) }) {
                    cells[y * n + x] = Cell(color: part.color, group: part.group, shaded: part.shaded)
                }
            }
        }

        // 2. Stamp the hand-drawn head.
        stamp(head, at: headCenter, eyeShift: eyeShift, eyeColor: eyeColor, time: time, into: &cells)

        // 3. Shade: light on the front/top edge of each piece, dark on the back/bottom.
        var shaded = cells
        for y in 0..<n {
            for x in 0..<n {
                guard let cur = cells[y * n + x] else { continue }
                func differs(_ dx: Int, _ dy: Int) -> Bool {
                    let nx = x + dx, ny = y + dy
                    guard nx >= 0, ny >= 0, nx < n, ny < n, let other = cells[ny * n + nx] else { return true }
                    return other.group != cur.group
                }
                // 4. Separate front limbs and the head from what's behind them.
                if Group.front.contains(cur.group), hasNeighbourBehind(x, y, cur.group, cells) {
                    shaded[y * n + x]?.color = cur.color.mix(with: .black, by: 0.3)
                    continue
                }
                if cur.shaded {
                    let score = (differs(1, 0) ? 1 : 0) + (differs(0, -1) ? 1 : 0) - (differs(-1, 0) ? 1 : 0) - (differs(0, 1) ? 1 : 0)
                    if score > 0 { shaded[y * n + x]?.color = cur.color.mix(with: .white, by: 0.2) }
                    if score < 0 { shaded[y * n + x]?.color = cur.color.mix(with: .black, by: 0.16) }
                }
            }
        }

        // 5. Outline in a dark tone of the neighbouring colour, then the floor.
        let floorRow = Int((Metrics.groundY / cell).rounded(.up))
        let shadowColumn = Int(shadowX / cell)
        var fills: [Color: Path] = [:]
        func paint(_ x: Int, _ y: Int, _ color: Color) {
            fills[color, default: Path()].addRect(CGRect(x: CGFloat(x) * cell, y: CGFloat(y) * cell, width: cell, height: cell))
        }
        for y in 0..<n {
            for x in 0..<n {
                if let cellValue = shaded[y * n + x] {
                    paint(x, y, cellValue.color)
                } else if let neighbour = firstNeighbour(x, y, cells) {
                    paint(x, y, neighbour.color.mix(with: Color(red: 0.1, green: 0.06, blue: 0.12), by: 0.68))
                } else if y == floorRow, x > 2, x < n - 3 {
                    paint(x, y, abs(x - shadowColumn) <= 5 ? floorShadow : floorTop)
                } else if y > floorRow, x > 2, x < n - 3 {
                    paint(x, y, floor)
                }
            }
        }
        for (color, path) in fills {
            ctx.fill(path, with: .color(color))
        }
    }

    /// True when a cell borders a body part that sits behind it (not a prop).
    private static func hasNeighbourBehind(_ x: Int, _ y: Int, _ group: Int, _ cells: [Cell?]) -> Bool {
        let n = grid
        for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
            let nx = x + dx, ny = y + dy
            if nx >= 0, ny >= 0, nx < n, ny < n, let other = cells[ny * n + nx],
               other.group < group, other.group != Group.prop {
                return true
            }
        }
        return false
    }

    private static func firstNeighbour(_ x: Int, _ y: Int, _ cells: [Cell?]) -> Cell? {
        let n = grid
        for (dx, dy) in [(0, 1), (-1, 0), (1, 0), (0, -1)] {
            let nx = x + dx, ny = y + dy
            if nx >= 0, ny >= 0, nx < n, ny < n, let c = cells[ny * n + nx] { return c }
        }
        return nil
    }

    private static func stamp(_ sprite: HeadSprite, at center: CGPoint, eyeShift: Int, eyeColor: Color, time: Double,
                              into cells: inout [Cell?]) {
        let n = grid
        let left = Int((center.x / cell).rounded()) - sprite.width / 2
        let top = Int((center.y / cell).rounded()) - sprite.height / 2
        let blinking = time.truncatingRemainder(dividingBy: 3.6) < 0.2
        let eyeBackground = sprite.palette[sprite.eyeBackground] ?? eyeColor

        func put(_ rows: [String], eyes: inout [(Int, Int)]) {
            for (row, line) in rows.enumerated() {
                for (col, char) in line.enumerated() where char != "." {
                    let x = left + col, y = top + row
                    guard x >= 0, y >= 0, x < n, y < n else { continue }
                    if char == "e" {
                        eyes.append((x, y))
                        cells[y * n + x] = Cell(color: eyeBackground, group: Group.head, shaded: false)
                    } else if let color = sprite.palette[char] {
                        cells[y * n + x] = Cell(color: color, group: Group.head, shaded: false)
                    }
                }
            }
        }

        var eyes: [(Int, Int)] = []
        put(sprite.rows, eyes: &eyes)
        // A blink keeps only the lowest eye pixel, like a closed eyelid.
        let lowest = eyes.map(\.1).max() ?? 0
        for (x, y) in eyes where !blinking || y == lowest {
            let ny = y + eyeShift
            guard ny >= 0, ny < n else { continue }
            cells[ny * n + x] = Cell(color: eyeColor, group: Group.head, shaded: false)
        }
        var unused: [(Int, Int)] = []
        put(sprite.overlay, eyes: &unused)
    }

    private static func bodyParts(_ s: Skeleton, _ c: BuddyCharacter) -> [Part] {
        let legR: CGFloat = 4.1, armR: CGFloat = 3.5
        var parts: [Part] = []
        let t = s.torsoAngle * .pi / 180

        if c.kind == .cat {
            let back = CGVector(dx: -cos(t), dy: -sin(t))
            let base = CGPoint(x: s.hip.x + back.dx * 4, y: s.hip.y + back.dy * 4)
            let mid = CGPoint(x: base.x + back.dx * 9, y: base.y - 3)
            let tip = CGPoint(x: mid.x - 1, y: mid.y - 12)
            parts.append(Part(shape: .capsule(base, mid, 2.6), color: c.shirtShade, group: Group.tail))
            parts.append(Part(shape: .capsule(mid, tip, 2.6), color: c.shirtShade, group: Group.tail))
        }

        func leg(_ p: [CGPoint], _ color: Color, _ group: Int) {
            parts.append(Part(shape: .capsule(p[0], p[1], legR), color: color, group: group))
            parts.append(Part(shape: .capsule(p[1], p[2], legR - 0.3), color: color, group: group))
            // Shoe: a box along the foot, nudged forward past the ankle.
            let dx = p[3].x - p[2].x, dy = p[3].y - p[2].y
            let angle = atan2(dy, dx)
            let center = CGPoint(x: p[2].x + dx * 0.55, y: p[2].y + dy * 0.55)
            parts.append(Part(shape: .box(center, 5, 2.6, angle), color: c.shoes, group: group))
        }
        func arm(_ p: [CGPoint], _ color: Color, _ group: Int) {
            parts.append(Part(shape: .capsule(p[0], p[1], armR), color: color, group: group))
            parts.append(Part(shape: .capsule(p[1], p[2], armR - 0.3), color: color, group: group))
            parts.append(Part(shape: .circle(p[2], armR + 0.2), color: c.hands, group: group))
        }

        if c.kind == .astronaut {
            // Life-support backpack behind the shoulders.
            let pack = Metrics.move(Metrics.move(s.hip, 180 - s.torsoAngle, 15), 270 - s.torsoAngle, 9)
            parts.append(Part(shape: .box(pack, 4, 8, t), color: c.shirtShade, group: Group.tail))
        }

        leg(s.backLeg, c.pantsShade, Group.backLeg)
        arm(s.backArm, c.armShade, Group.backArm)

        // Torso: a box along the spine, with trousers over the lower part.
        let mid = CGPoint(x: (s.hip.x + s.neck.x) / 2, y: (s.hip.y + s.neck.y) / 2)
        parts.append(Part(shape: .box(mid, 8.5, Metrics.torso / 2 + 1, t), color: c.shirt, group: Group.torso))
        let waist = Metrics.move(s.hip, 180 - s.torsoAngle, 1)
        parts.append(Part(shape: .box(waist, 8.5, 4.5, t), color: c.pants, group: Group.torso))
        switch c.kind {
        case .robot:
            let chest = Metrics.move(Metrics.move(s.hip, 180 - s.torsoAngle, 17), 90 - s.torsoAngle, 2)
            parts.append(Part(shape: .box(chest, 2.2, 2.2, t), color: c.eye, group: Group.torso, shaded: false))
        case .astronaut:
            let chest = Metrics.move(Metrics.move(s.hip, 180 - s.torsoAngle, 17), 90 - s.torsoAngle, 4)
            parts.append(Part(shape: .box(chest, 2.6, 2.2, t), color: c.accent, group: Group.torso, shaded: false))
        default:
            break
        }
        if let belly = c.belly {
            // A strip down the front of the torso.
            let front = Metrics.move(Metrics.move(s.hip, 180 - s.torsoAngle, 9), 90 - s.torsoAngle, 5.5)
            parts.append(Part(shape: .box(front, 3, 7, t), color: belly, group: Group.torso))
        }

        leg(s.frontLeg, c.pants, Group.frontLeg)
        arm(s.frontArm, c.arm, Group.frontArm)
        return parts
    }
}
