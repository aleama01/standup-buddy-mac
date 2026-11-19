import SwiftUI

/// Arm angles for a figure facing the viewer, in degrees from straight down.
/// Positive = away from the body; elbow values bend the forearm further outward/up.
struct FrontPose {
    var bob: Double = 0
    /// Side bend of the upper body, + = toward the right of the screen.
    var lean: Double = 0
    var leftShoulder: Double = 8, leftElbow: Double = 4
    var rightShoulder: Double = 8, rightElbow: Double = 4

    func mixed(with other: FrontPose, _ t: Double) -> FrontPose {
        var out = self
        for key in [\FrontPose.bob, \.lean, \.leftShoulder, \.leftElbow, \.rightShoulder, \.rightElbow] {
            out[keyPath: key] = self[keyPath: key] + (other[keyPath: key] - self[keyPath: key]) * t
        }
        return out
    }
}

struct FrontAnimation {
    var keyframes: [(pose: FrontPose, seconds: Double)]

    func pose(at time: Double) -> FrontPose {
        let cycle = keyframes.reduce(0) { $0 + $1.seconds }
        var t = time.truncatingRemainder(dividingBy: cycle)
        for (i, frame) in keyframes.enumerated() {
            if t < frame.seconds {
                let next = keyframes[(i + 1) % keyframes.count].pose
                let p = t / frame.seconds
                return frame.pose.mixed(with: next, p * p * (3 - 2 * p))
            }
            t -= frame.seconds
        }
        return keyframes[0].pose
    }

    /// Waves at you with the arm on the right of the screen.
    static var wave: FrontAnimation {
        let rest = FrontPose()
        let out = FrontPose(bob: -1, leftShoulder: 10, rightShoulder: 150, rightElbow: 25)
        var back = out
        back.rightElbow = -22
        return FrontAnimation(keyframes: [
            (rest, 0.45), (out, 0.28), (back, 0.28), (out, 0.28), (back, 0.28), (out, 0.4), (rest, 1.1),
        ])
    }

    /// Reaches one arm overhead and leans away from it, then the other side.
    static var sideBend: FrontAnimation {
        let rest = FrontPose(leftShoulder: 35, leftElbow: -95, rightShoulder: 35, rightElbow: -95)
        var left = rest
        left.lean = -16; left.rightShoulder = 165; left.rightElbow = 30
        var right = rest
        right.lean = 16; right.leftShoulder = 165; right.leftElbow = 30
        return FrontAnimation(keyframes: [
            (rest, 0.9), (left, 1.4), (left, 0.8), (rest, 0.9), (right, 1.4), (right, 0.8),
        ])
    }
}

/// Joint positions for a front-facing figure in the 120×120 figure space.
struct FrontSkeleton {
    let hip: CGPoint
    let neck: CGPoint
    /// Side bend in radians, for rotating the torso.
    let lean: Double
    /// shoulder, elbow, hand (left and right as seen on screen)
    let leftArm: [CGPoint]
    let rightArm: [CGPoint]
    /// hip, ankle
    let leftLeg: [CGPoint]
    let rightLeg: [CGPoint]

    static let centerX: CGFloat = 60
    static let legSpacing: CGFloat = 5.5
    static let shoulderSpacing: CGFloat = 8.5

    init(_ pose: FrontPose) {
        let x = Self.centerX
        hip = CGPoint(x: x, y: Metrics.groundY - Metrics.thigh - Metrics.shin - 2 + pose.bob)
        lean = pose.lean * .pi / 180
        let up = CGVector(dx: sin(lean), dy: -cos(lean))
        let across = CGVector(dx: cos(lean), dy: sin(lean))
        neck = CGPoint(x: hip.x + up.dx * Metrics.torso, y: hip.y + up.dy * Metrics.torso)
        let ankleY = Metrics.groundY - 3
        leftLeg = [CGPoint(x: x - Self.legSpacing, y: hip.y), CGPoint(x: x - Self.legSpacing, y: ankleY)]
        rightLeg = [CGPoint(x: x + Self.legSpacing, y: hip.y), CGPoint(x: x + Self.legSpacing, y: ankleY)]
        let s = Self.shoulderSpacing, rise = Metrics.torso - 4
        let shoulders = CGPoint(x: hip.x + up.dx * rise, y: hip.y + up.dy * rise)
        leftArm = Self.arm(from: CGPoint(x: shoulders.x - across.dx * s, y: shoulders.y - across.dy * s), side: -1,
                           pose.leftShoulder, pose.leftElbow)
        rightArm = Self.arm(from: CGPoint(x: shoulders.x + across.dx * s, y: shoulders.y + across.dy * s), side: 1,
                            pose.rightShoulder, pose.rightElbow)
    }

    /// A point on the torso: `up` along the spine from the hip, `right` across it.
    func torsoPoint(_ up: CGFloat, _ right: CGFloat = 0) -> CGPoint {
        CGPoint(x: hip.x + sin(lean) * up + cos(lean) * right, y: hip.y - cos(lean) * up + sin(lean) * right)
    }

    func headCenter(radius: CGFloat) -> CGPoint {
        torsoPoint(Metrics.torso + radius + 1)
    }

    private static func arm(from shoulder: CGPoint, side: CGFloat, _ angle: Double, _ elbow: Double) -> [CGPoint] {
        func step(_ p: CGPoint, _ degrees: Double, _ length: CGFloat) -> CGPoint {
            let r = degrees * .pi / 180
            return CGPoint(x: p.x + side * sin(r) * length, y: p.y + cos(r) * length)
        }
        let elbowPoint = step(shoulder, angle, Metrics.upperArm)
        return [shoulder, elbowPoint, step(elbowPoint, angle + elbow, Metrics.forearm)]
    }
}

/// Shapes for the front-facing pixel figure.
enum FrontParts {
    enum Group {
        static let tail = 9, leftLeg = 10, rightLeg = 11, torso = 12, arm = 14
    }

    static func body(_ f: FrontSkeleton, _ c: BuddyCharacter) -> [Part] {
        let legR: CGFloat = 3.9, armR: CGFloat = 3.4
        var parts: [Part] = []

        if c.kind == .cat {
            let base = CGPoint(x: f.hip.x + 7, y: f.hip.y - 1)
            let bend = CGPoint(x: f.hip.x + 15, y: f.hip.y - 4)
            parts.append(Part(shape: .capsule(base, bend, 2.6), color: c.shirtShade, group: Group.tail))
            parts.append(Part(shape: .capsule(bend, CGPoint(x: bend.x + 1, y: bend.y - 11), 2.6), color: c.shirtShade, group: Group.tail))
        }

        for (leg, group, outward) in [(f.leftLeg, Group.leftLeg, CGFloat(-1)), (f.rightLeg, Group.rightLeg, 1)] {
            parts.append(Part(shape: .capsule(leg[0], leg[1], legR), color: c.pants, group: group))
            let shoe = CGPoint(x: leg[1].x + outward * 1.2, y: leg[1].y + 0.6)
            parts.append(Part(shape: .box(shoe, 4.4, 2.6, 0), color: c.shoes, group: group))
        }

        let mid = Metrics.torso / 2, a = f.lean
        parts.append(Part(shape: .box(f.torsoPoint(mid), 9.5, Metrics.torso / 2 + 1, a), color: c.shirt, group: Group.torso))
        parts.append(Part(shape: .box(f.torsoPoint(1), 9.5, 4.5, a), color: c.pants, group: Group.torso))
        if let belly = c.belly {
            parts.append(Part(shape: .box(f.torsoPoint(mid - 2), 5.5, 6.5, a), color: belly, group: Group.torso))
        }
        switch c.kind {
        case .robot:
            parts.append(Part(shape: .box(f.torsoPoint(mid + 3), 2.4, 2.4, a), color: c.eye, group: Group.torso, shaded: false))
        case .astronaut:
            // Control panel with two lights.
            parts.append(Part(shape: .box(f.torsoPoint(mid + 2), 5, 3.2, a), color: c.shirtShade, group: Group.torso, shaded: false))
            parts.append(Part(shape: .box(f.torsoPoint(mid + 2, -2.2), 1.3, 1.3, a), color: c.accent, group: Group.torso, shaded: false))
            parts.append(Part(shape: .box(f.torsoPoint(mid + 2, 2.2), 1.3, 1.3, a), color: Color(red: 0.35, green: 0.75, blue: 1.0),
                              group: Group.torso, shaded: false))
        default:
            break
        }

        for arm in [f.leftArm, f.rightArm] {
            parts.append(Part(shape: .capsule(arm[0], arm[1], armR), color: c.arm, group: Group.arm))
            parts.append(Part(shape: .capsule(arm[1], arm[2], armR - 0.3), color: c.arm, group: Group.arm))
            parts.append(Part(shape: .circle(arm[2], armR + 0.3), color: c.hands, group: Group.arm))
        }
        return parts
    }

    /// The classic stick figure, facing the viewer.
    static func drawClassic(_ f: FrontSkeleton, in ctx: inout GraphicsContext) {
        let limb = Color(red: 0.85, green: 0.45, blue: 0.2)
        let style = StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round)
        ctx.stroke(Path { $0.move(to: CGPoint(x: 6, y: Metrics.groundY)); $0.addLine(to: CGPoint(x: 114, y: Metrics.groundY)) },
                   with: .color(.secondary.opacity(0.4)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
        for leg in [f.leftLeg, f.rightLeg] {
            ctx.stroke(Path { $0.addLines([CGPoint(x: f.hip.x, y: f.hip.y), leg[1]]) }, with: .color(limb), style: style)
        }
        ctx.stroke(Path { $0.addLines([f.hip, f.neck]) }, with: .color(limb), style: StrokeStyle(lineWidth: 6, lineCap: .round))
        for arm in [f.leftArm, f.rightArm] {
            ctx.stroke(Path { $0.addLines([f.torsoPoint(Metrics.torso - 4), arm[1], arm[2]]) },
                       with: .color(limb), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
        }
        let r: CGFloat = 10
        let h = f.headCenter(radius: r)
        ctx.fill(Path(ellipseIn: CGRect(x: h.x - r, y: h.y - r, width: r * 2, height: r * 2)),
                 with: .linearGradient(Gradient(colors: [Color(red: 1.0, green: 0.78, blue: 0.35), Color(red: 1.0, green: 0.68, blue: 0.33)]),
                                       startPoint: CGPoint(x: h.x, y: h.y - r), endPoint: CGPoint(x: h.x, y: h.y + r)))
        for dx in [-r * 0.38, r * 0.38] {
            ctx.fill(Path(ellipseIn: CGRect(x: h.x + dx - 1.3, y: h.y - 3, width: 2.6, height: 3.6)), with: .color(.black.opacity(0.8)))
        }
        var smile = Path()
        smile.move(to: CGPoint(x: h.x - 3.5, y: h.y + 3))
        smile.addQuadCurve(to: CGPoint(x: h.x + 3.5, y: h.y + 3), control: CGPoint(x: h.x, y: h.y + 6.5))
        ctx.stroke(smile, with: .color(.black.opacity(0.7)), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
    }
}
