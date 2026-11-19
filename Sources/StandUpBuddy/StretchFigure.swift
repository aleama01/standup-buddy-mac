import SwiftUI

/// Joint angles for a side-view figure facing right, in degrees.
/// Limb angles are measured from straight down, positive = forward.
/// Knee/elbow values bend the lower segment (knee backward, elbow forward).
struct Pose {
    var rootX: Double = 0          // hip offset from the standing spot (+ = forward)
    var rootY: Double = 0          // hip offset (+ = lower)
    var torso: Double = 0          // + leans forward, - leans back
    var head: Double = 0           // + looks down, - looks up
    var frontHip: Double = 3, frontKnee: Double = 0, frontAnkle: Double = 0
    var backHip: Double = -3, backKnee: Double = 0, backAnkle: Double = 0
    var frontShoulder: Double = 6, frontElbow: Double = 8
    var backShoulder: Double = -6, backElbow: Double = 8

    static let stand = Pose()

    func mixed(with other: Pose, _ t: Double) -> Pose {
        var out = self
        for key in Self.fields {
            out[keyPath: key] = self[keyPath: key] + (other[keyPath: key] - self[keyPath: key]) * t
        }
        return out
    }

    private static let fields: [WritableKeyPath<Pose, Double>] = [
        \.rootX, \.rootY, \.torso, \.head,
        \.frontHip, \.frontKnee, \.frontAnkle, \.backHip, \.backKnee, \.backAnkle,
        \.frontShoulder, \.frontElbow, \.backShoulder, \.backElbow,
    ]
}

enum Prop {
    case none, desk, chair
}

/// A looping demo: poses visited in order, each transition taking `seconds`.
struct StretchAnimation {
    var prop: Prop = .none
    var keyframes: [(pose: Pose, seconds: Double)]
    /// When set, the figure faces the viewer and plays this instead.
    var front: FrontAnimation?

    var cycle: Double { keyframes.reduce(0) { $0 + $1.seconds } }

    func pose(at time: Double) -> Pose {
        var t = time.truncatingRemainder(dividingBy: cycle)
        for (i, frame) in keyframes.enumerated() {
            if t < frame.seconds {
                let next = keyframes[(i + 1) % keyframes.count].pose
                let p = t / frame.seconds
                let eased = p * p * (3 - 2 * p)
                return frame.pose.mixed(with: next, eased)
            }
            t -= frame.seconds
        }
        return keyframes[0].pose
    }

    static func named(_ name: String) -> StretchAnimation {
        library[name] ?? reach
    }

    // MARK: - Built-in demos

    private static let library: [String: StretchAnimation] = [
        "hamstring": hamstring,
        "figure4": figure4,
        "nerve-glide": nerveGlide,
        "back-extension": backExtension,
        "hip-flexor": hipFlexor,
        "calf-raises": calfRaises,
        "quad-stretch": quadStretch,
        "chest-opener": chestOpener,
        "side-bend": sideBend,
        "calf-stretch": calfStretch,
        "knee-hug": kneeHug,
        "neck-release": neckRelease,
        "reach": reach,
        "wave": wave,
        "yawn": yawn,
    ]

    private static let deskArms = Pose(frontShoulder: 40, frontElbow: 0, backShoulder: 34, backElbow: 0)

    private static var hamstring: StretchAnimation {
        var stretch = Pose(rootY: 4, torso: 38, frontHip: 30, frontKnee: 0, frontAnkle: 35,
                           backHip: -5, backKnee: 25)
        stretch.frontShoulder = 18; stretch.frontElbow = 5
        stretch.backShoulder = 12; stretch.backElbow = 5
        var deep = stretch
        deep.torso = 46
        deep.frontShoulder = 24
        return StretchAnimation(keyframes: [
            (.stand, 1.2), (stretch, 1.4), (deep, 1.4), (stretch, 1.4), (deep, 1.4), (stretch, 1.2),
        ])
    }

    private static var figure4: StretchAnimation {
        var ready = deskArms
        ready.rootX = -4
        var cross = ready
        cross.torso = 10
        cross.frontHip = 72; cross.frontKnee = 160; cross.frontAnkle = 10
        cross.backHip = 0
        var sit = cross
        sit.rootY = 9; sit.rootX = -7; sit.torso = 30
        sit.backHip = 40; sit.backKnee = 70
        sit.frontHip = 78; sit.frontKnee = 168
        sit.frontShoulder = 70; sit.backShoulder = 64
        var deep = sit
        deep.rootY = 11; deep.torso = 36; deep.backHip = 44; deep.backKnee = 78
        deep.frontShoulder = 74; deep.backShoulder = 68
        return StretchAnimation(prop: .desk, keyframes: [
            (ready, 1.0), (cross, 1.2), (sit, 1.4), (deep, 1.4), (sit, 1.4), (deep, 1.2), (cross, 1.0),
        ])
    }

    private static var nerveGlide: StretchAnimation {
        var seated = Pose(rootX: -8, rootY: 19,
                          frontHip: 90, frontKnee: 90, frontAnkle: 0,
                          backHip: 90, backKnee: 90, backAnkle: 0)
        seated.frontShoulder = 40; seated.frontElbow = 45
        seated.backShoulder = 34; seated.backElbow = 45
        var out = seated
        out.frontKnee = 8; out.frontAnkle = 15; out.head = -25
        var tuck = seated
        tuck.frontKnee = 112; tuck.frontAnkle = -40; tuck.head = 30
        return StretchAnimation(prop: .chair, keyframes: [
            (seated, 1.0), (out, 1.6), (tuck, 1.6), (out, 1.6), (tuck, 1.0),
        ])
    }

    private static var backExtension: StretchAnimation {
        let hands = Pose(frontShoulder: -35, frontElbow: 80, backShoulder: -40, backElbow: 80)
        var extend = hands
        extend.torso = -20; extend.head = -15; extend.rootX = 3
        extend.frontShoulder = -48; extend.backShoulder = -52
        return StretchAnimation(keyframes: [
            (hands, 1.0), (extend, 1.6), (hands, 1.0), (extend, 1.6),
        ])
    }

    private static var hipFlexor: StretchAnimation {
        var lunge = deskArms
        lunge.rootX = -6; lunge.rootY = 6
        lunge.frontHip = 30; lunge.frontKnee = 30
        lunge.backHip = -35; lunge.backKnee = 20; lunge.backAnkle = -20
        lunge.frontShoulder = 55; lunge.backShoulder = 49
        var shift = lunge
        shift.rootX = -1; shift.rootY = 9; shift.torso = -4
        shift.frontHip = 26; shift.frontKnee = 50
        shift.backHip = -44; shift.backKnee = 14; shift.backAnkle = -25
        shift.frontShoulder = 58; shift.backShoulder = 52
        var ready = deskArms
        ready.rootX = -6
        return StretchAnimation(prop: .desk, keyframes: [
            (ready, 1.0), (lunge, 1.4), (shift, 1.4), (lunge, 1.4), (shift, 1.2), (lunge, 1.0),
        ])
    }

    private static var calfRaises: StretchAnimation {
        var flat = deskArms
        flat.rootX = -6
        var up = flat
        up.rootY = -8; up.frontAnkle = -62; up.backAnkle = -62
        up.frontShoulder = 32; up.backShoulder = 26
        return StretchAnimation(prop: .desk, keyframes: [
            (flat, 0.9), (up, 0.9),
        ])
    }

    private static var quadStretch: StretchAnimation {
        var ready = deskArms
        ready.rootX = -6
        var lift = ready
        lift.backHip = -4; lift.backKnee = 95; lift.backShoulder = -12; lift.backElbow = 20
        var hold = ready
        hold.backHip = -18; hold.backKnee = 150; hold.backAnkle = 20
        hold.backShoulder = -26; hold.backElbow = 5
        var deep = hold
        deep.backHip = -22; deep.backShoulder = -30; deep.head = -6
        return StretchAnimation(prop: .desk, keyframes: [
            (ready, 0.9), (lift, 0.7), (hold, 1.5), (deep, 1.5), (hold, 1.2), (lift, 0.7),
        ])
    }

    private static var chestOpener: StretchAnimation {
        let clasp = Pose(frontShoulder: -30, frontElbow: 0, backShoulder: -34, backElbow: 0)
        var open = clasp
        open.torso = -7; open.head = -14
        open.frontShoulder = -52; open.backShoulder = -56
        return StretchAnimation(keyframes: [
            (clasp, 1.0), (open, 1.6), (open, 0.8), (clasp, 1.2),
        ])
    }

    private static var sideBend: StretchAnimation {
        StretchAnimation(keyframes: [(.stand, 1)], front: .sideBend)
    }

    private static var calfStretch: StretchAnimation {
        var ready = deskArms
        ready.rootX = -6
        var lean = Pose(rootX: -2, rootY: 4, torso: 12,
                        frontHip: 25, frontKnee: 45, frontAnkle: 20,
                        backHip: -28, backKnee: 0, backAnkle: 28)
        lean.frontShoulder = 75; lean.frontElbow = -72
        lean.backShoulder = 69; lean.backElbow = -70
        var deep = lean
        deep.rootX = 1; deep.rootY = 5; deep.torso = 16; deep.backHip = -32; deep.backAnkle = 32
        deep.frontShoulder = 82; deep.frontElbow = -88; deep.backShoulder = 76; deep.backElbow = -86
        return StretchAnimation(prop: .desk, keyframes: [
            (ready, 1.0), (lean, 1.5), (deep, 1.5), (lean, 1.5), (deep, 1.2),
        ])
    }

    private static var kneeHug: StretchAnimation {
        var seated = Pose(rootX: -8, rootY: 19,
                          frontHip: 90, frontKnee: 90, frontAnkle: 0,
                          backHip: 90, backKnee: 90, backAnkle: 0)
        seated.frontShoulder = 40; seated.frontElbow = 45
        seated.backShoulder = 34; seated.backElbow = 45
        var hug = seated
        hug.torso = 6; hug.head = 8
        hug.frontHip = 128; hug.frontKnee = 140; hug.frontAnkle = 20
        hug.frontShoulder = 62; hug.frontElbow = -48
        hug.backShoulder = 56; hug.backElbow = -44
        var deep = hug
        deep.torso = 10; deep.frontHip = 134; deep.frontKnee = 146
        deep.frontShoulder = 66; deep.backShoulder = 60
        return StretchAnimation(prop: .chair, keyframes: [
            (seated, 1.0), (hug, 1.4), (deep, 1.4), (hug, 1.4), (deep, 1.2), (hug, 1.0),
        ])
    }

    private static var neckRelease: StretchAnimation {
        let tall = Pose()
        var down = tall
        down.head = 30; down.torso = 7
        var roll = tall
        roll.frontShoulder = -14; roll.backShoulder = -18; roll.rootY = 1; roll.head = -6
        return StretchAnimation(keyframes: [
            (tall, 0.8), (down, 1.6), (down, 0.8), (tall, 0.8), (roll, 0.6), (tall, 0.6), (roll, 0.6),
        ])
    }

    /// Fallback for stretches without a demo of their own.
    private static var reach: StretchAnimation {
        var up = Pose()
        up.frontShoulder = 125; up.frontElbow = 5; up.backShoulder = 118; up.backElbow = 5
        up.head = -15
        return StretchAnimation(keyframes: [(.stand, 1.2), (up, 1.6)])
    }

    /// Prompt to stand: a friendly wave, facing the viewer.
    private static var wave: StretchAnimation {
        StretchAnimation(keyframes: [(.stand, 1)], front: .wave)
    }

    /// Prompt to sit: a slow, tired stretch.
    private static var yawn: StretchAnimation {
        var up = Pose(torso: -6, head: -20)
        up.frontShoulder = 160; up.frontElbow = 10; up.backShoulder = 155; up.backElbow = 10
        var rest = Pose(head: 12)
        rest.frontShoulder = 2; rest.backShoulder = -2
        return StretchAnimation(keyframes: [(rest, 1.2), (up, 1.6), (up, 0.6), (rest, 1.6)])
    }
}

// MARK: - Skeleton

enum Metrics {
    static let unit: CGFloat = 120
    static let groundY: CGFloat = 110
    static let standX: CGFloat = 52
    static let thigh: CGFloat = 22, shin: CGFloat = 22, foot: CGFloat = 7
    static let torso: CGFloat = 30, upperArm: CGFloat = 15, forearm: CGFloat = 14

    static func move(_ p: CGPoint, _ degrees: Double, _ length: CGFloat) -> CGPoint {
        let r = degrees * .pi / 180
        return CGPoint(x: p.x + sin(r) * length, y: p.y + cos(r) * length)
    }
}

/// Joint positions for a pose, in the 120×120 figure space.
struct Skeleton {
    let hip: CGPoint
    let neck: CGPoint
    let shoulder: CGPoint
    let torsoAngle: Double
    /// Direction the face points: 0 = straight ahead, + = tilted down.
    let faceAngle: Double
    /// hip, knee, ankle, toe
    let frontLeg: [CGPoint]
    let backLeg: [CGPoint]
    /// shoulder, elbow, hand
    let frontArm: [CGPoint]
    let backArm: [CGPoint]

    init(_ pose: Pose) {
        hip = CGPoint(x: Metrics.standX + pose.rootX, y: Metrics.groundY - Metrics.thigh - Metrics.shin - 2 + pose.rootY)
        torsoAngle = pose.torso
        // Torso angle is measured from straight up.
        neck = Metrics.move(hip, 180 - pose.torso, Metrics.torso)
        shoulder = Metrics.move(hip, 180 - pose.torso, Metrics.torso - 4)
        faceAngle = pose.torso + pose.head
        frontLeg = Self.leg(from: hip, pose.frontHip, pose.frontKnee, pose.frontAnkle)
        backLeg = Self.leg(from: hip, pose.backHip, pose.backKnee, pose.backAnkle)
        frontArm = Self.arm(from: shoulder, pose.frontShoulder, pose.frontElbow)
        backArm = Self.arm(from: shoulder, pose.backShoulder, pose.backElbow)
    }

    func headCenter(radius: CGFloat) -> CGPoint {
        Metrics.move(neck, 180 - torsoAngle, radius + 1)
    }

    private static func leg(from hip: CGPoint, _ hipAngle: Double, _ knee: Double, _ ankle: Double) -> [CGPoint] {
        let kneePoint = Metrics.move(hip, hipAngle, Metrics.thigh)
        let shinAngle = hipAngle - knee
        let anklePoint = Metrics.move(kneePoint, shinAngle, Metrics.shin)
        let toe = Metrics.move(anklePoint, shinAngle + 90 + ankle, Metrics.foot)
        return [hip, kneePoint, anklePoint, toe]
    }

    private static func arm(from shoulder: CGPoint, _ angle: Double, _ elbow: Double) -> [CGPoint] {
        let elbowPoint = Metrics.move(shoulder, angle, Metrics.upperArm)
        let hand = Metrics.move(elbowPoint, angle + elbow, Metrics.forearm)
        return [shoulder, elbowPoint, hand]
    }
}

// MARK: - View

/// The buddy acting out an animation in the chosen style.
struct StretchFigure: View {
    let animation: StretchAnimation
    /// Overrides the style from settings (used for previews).
    var style: BuddyStyle?
    /// Draw a single frame at this time instead of animating.
    var frozenAt: Double?

    @AppStorage(Prefs.buddyStyle) private var savedStyle = BuddyStyle.pixelPip.rawValue
    @AppStorage(Prefs.pipLook) private var pipLook = ""
    @State private var start = Date()

    private var resolvedStyle: BuddyStyle {
        style ?? BuddyStyle(rawValue: savedStyle) ?? .pixelPip
    }

    var body: some View {
        if let frozenAt {
            canvas(at: frozenAt)
        } else {
            // Pixel styles animate at a retro 8 fps.
            TimelineView(.animation(minimumInterval: resolvedStyle.isPixel ? 1.0 / 8 : nil)) { context in
                canvas(at: context.date.timeIntervalSince(start))
            }
            .onAppear { start = Date() }
        }
    }

    private func canvas(at time: Double) -> some View {
        let style = resolvedStyle
        let look = PipLook.decode(pipLook)
        let animation = animation
        return Canvas { ctx, size in
            let s = min(size.width, size.height) / Metrics.unit
            ctx.translateBy(x: (size.width - Metrics.unit * s) / 2, y: (size.height - Metrics.unit * s) / 2)
            ctx.scaleBy(x: s, y: s)
            if let front = animation.front {
                FigureRenderer.drawFront(FrontSkeleton(front.pose(at: time)), style: style, look: look, time: time, in: &ctx)
            } else {
                FigureRenderer.draw(Skeleton(animation.pose(at: time)), prop: animation.prop, style: style, look: look,
                                    time: time, in: &ctx)
            }
        }
    }
}

// MARK: - Classic stick figure

enum ClassicRenderer {
    private static let headRadius: CGFloat = 10
    private static let skin = Color(red: 1.0, green: 0.68, blue: 0.33)
    private static let limb = Color(red: 0.85, green: 0.45, blue: 0.2)

    static func draw(_ s: Skeleton, prop: Prop, in ctx: inout GraphicsContext) {
        drawProp(prop, hip: s.hip, in: &ctx)

        ctx.stroke(Path { $0.move(to: CGPoint(x: 6, y: Metrics.groundY)); $0.addLine(to: CGPoint(x: 114, y: Metrics.groundY)) },
                   with: .color(.secondary.opacity(0.4)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))

        // Back limbs first (lighter), then torso, then front limbs.
        polyline(s.backLeg, color: limb.opacity(0.5), width: 5, in: &ctx)
        polyline(s.backArm, color: limb.opacity(0.5), width: 4, in: &ctx)
        polyline([s.hip, s.neck], color: limb, width: 6, in: &ctx)
        polyline(s.frontLeg, color: limb, width: 5, in: &ctx)
        polyline(s.frontArm, color: limb, width: 4, in: &ctx)
        drawHead(at: s.headCenter(radius: headRadius), facing: s.faceAngle, in: &ctx)
    }

    private static func polyline(_ points: [CGPoint], color: Color, width: CGFloat, in ctx: inout GraphicsContext) {
        var path = Path()
        path.addLines(points)
        ctx.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }

    private static func drawHead(at center: CGPoint, facing degrees: Double, in ctx: inout GraphicsContext) {
        let r = headRadius
        let headRect = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
        ctx.fill(Path(ellipseIn: headRect),
                 with: .linearGradient(Gradient(colors: [Color(red: 1.0, green: 0.78, blue: 0.35), skin]),
                                       startPoint: CGPoint(x: center.x, y: center.y - r),
                                       endPoint: CGPoint(x: center.x, y: center.y + r)))

        func facePoint(_ offset: Double, _ distance: CGFloat) -> CGPoint {
            let a = (degrees + offset) * .pi / 180
            return CGPoint(x: center.x + cos(a) * distance, y: center.y + sin(a) * distance)
        }
        let eye = facePoint(-28, r * 0.5)
        ctx.fill(Path(ellipseIn: CGRect(x: eye.x - 1.3, y: eye.y - 1.8, width: 2.6, height: 3.6)), with: .color(.black.opacity(0.8)))
        let cheek = facePoint(18, r * 0.55)
        ctx.fill(Path(ellipseIn: CGRect(x: cheek.x - 1.8, y: cheek.y - 1.2, width: 3.6, height: 2.4)), with: .color(.pink.opacity(0.45)))
        var smile = Path()
        smile.move(to: facePoint(22, r * 0.75))
        smile.addQuadCurve(to: facePoint(42, r * 0.55), control: facePoint(40, r * 0.85))
        ctx.stroke(smile, with: .color(.black.opacity(0.7)), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
    }

    private static func drawProp(_ prop: Prop, hip: CGPoint, in ctx: inout GraphicsContext) {
        let wood = GraphicsContext.Shading.color(.secondary.opacity(0.35))
        let groundY = Metrics.groundY
        switch prop {
        case .none:
            break
        case .desk:
            let top = groundY - 51
            ctx.fill(Path(roundedRect: CGRect(x: 60, y: top, width: 56, height: 4), cornerRadius: 1.5), with: wood)
            ctx.fill(Path(CGRect(x: 108, y: top + 4, width: 3, height: groundY - top - 4)), with: wood)
        case .chair:
            let seatY = hip.y + 3
            ctx.fill(Path(roundedRect: CGRect(x: hip.x - 14, y: seatY, width: 22, height: 3.5), cornerRadius: 1.5), with: wood)
            ctx.fill(Path(CGRect(x: hip.x - 14, y: seatY - 26, width: 3, height: 26)), with: wood)
            ctx.fill(Path(CGRect(x: hip.x - 13, y: seatY + 3.5, width: 2.5, height: groundY - seatY - 3.5)), with: wood)
            ctx.fill(Path(CGRect(x: hip.x + 4, y: seatY + 3.5, width: 2.5, height: groundY - seatY - 3.5)), with: wood)
        }
    }
}
