import Foundation
import SceneKit
import CoreGraphics
import Combine
import UIKit

struct GameHUD: Equatable {
    var isIt = false
    var tags = 0
    var timeLeft = 90
    var message = "Tag the IT gorilla!"
    var gripping = false
    var grounded = true
    var gameOver = false
    var banned = false
    var banTimeLeft = 0
    var banBy = ""
}

struct MapDefinition: Identifiable {
    let id: String
    let name: String
    let tagline: String
    let arenaHalf: Float
    let skyTop: UIColor
    let skyBottom: UIColor
    let ground: UIColor
    let wall: UIColor
    let palette: [UIColor]
    let style: SceneryStyle
    let seed: UInt64
}

enum SceneryStyle: Hashable {
    case grove
    case canyon
    case frost
    case neon
    case sky
}

enum MapCatalog {
    static let maps: [MapDefinition] = [
        MapDefinition(
            id: "grove", name: "Mossy Grove", tagline: "Big trees, tiered towers, soft green hills",
            arenaHalf: 32,
            skyTop: UIColor(red: 0.35, green: 0.66, blue: 0.96, alpha: 1),
            skyBottom: UIColor(red: 0.78, green: 0.90, blue: 0.98, alpha: 1),
            ground: UIColor(red: 0.28, green: 0.58, blue: 0.32, alpha: 1),
            wall: UIColor(red: 0.16, green: 0.42, blue: 0.26, alpha: 1),
            palette: [
                UIColor(red: 0.96, green: 0.58, blue: 0.28, alpha: 1),
                UIColor(red: 0.40, green: 0.68, blue: 0.95, alpha: 1),
                UIColor(red: 0.90, green: 0.40, blue: 0.52, alpha: 1),
                UIColor(red: 0.98, green: 0.82, blue: 0.26, alpha: 1),
                UIColor(red: 0.60, green: 0.45, blue: 0.90, alpha: 1),
                UIColor(red: 0.28, green: 0.78, blue: 0.72, alpha: 1)
            ],
            style: .grove, seed: 0xB0660
        ),
        MapDefinition(
            id: "canyon", name: "Sunset Canyon", tagline: "Red mesas, long bridges, huge open basin",
            arenaHalf: 38,
            skyTop: UIColor(red: 0.42, green: 0.24, blue: 0.55, alpha: 1),
            skyBottom: UIColor(red: 0.98, green: 0.58, blue: 0.30, alpha: 1),
            ground: UIColor(red: 0.72, green: 0.38, blue: 0.23, alpha: 1),
            wall: UIColor(red: 0.48, green: 0.22, blue: 0.18, alpha: 1),
            palette: [
                UIColor(red: 0.95, green: 0.62, blue: 0.28, alpha: 1),
                UIColor(red: 0.86, green: 0.34, blue: 0.28, alpha: 1),
                UIColor(red: 0.98, green: 0.80, blue: 0.46, alpha: 1),
                UIColor(red: 0.55, green: 0.34, blue: 0.62, alpha: 1),
                UIColor(red: 0.90, green: 0.48, blue: 0.52, alpha: 1),
                UIColor(red: 0.42, green: 0.58, blue: 0.72, alpha: 1)
            ],
            style: .canyon, seed: 0xCA770
        ),
        MapDefinition(
            id: "frost", name: "Frost Peak", tagline: "Ice shelves, pine ridge and tall frozen spires",
            arenaHalf: 35,
            skyTop: UIColor(red: 0.22, green: 0.38, blue: 0.72, alpha: 1),
            skyBottom: UIColor(red: 0.74, green: 0.88, blue: 0.98, alpha: 1),
            ground: UIColor(red: 0.88, green: 0.94, blue: 0.99, alpha: 1),
            wall: UIColor(red: 0.55, green: 0.72, blue: 0.88, alpha: 1),
            palette: [
                UIColor(red: 0.58, green: 0.84, blue: 0.98, alpha: 1),
                UIColor(red: 0.36, green: 0.60, blue: 0.92, alpha: 1),
                UIColor(red: 0.92, green: 0.97, blue: 1.00, alpha: 1),
                UIColor(red: 0.48, green: 0.74, blue: 0.90, alpha: 1),
                UIColor(red: 0.30, green: 0.48, blue: 0.80, alpha: 1),
                UIColor(red: 0.70, green: 0.88, blue: 1.00, alpha: 1)
            ],
            style: .frost, seed: 0xF2057
        ),
        MapDefinition(
            id: "neon", name: "Neon Ruins", tagline: "Glowing towers in a giant dark arena",
            arenaHalf: 42,
            skyTop: UIColor(red: 0.06, green: 0.04, blue: 0.18, alpha: 1),
            skyBottom: UIColor(red: 0.22, green: 0.08, blue: 0.40, alpha: 1),
            ground: UIColor(red: 0.10, green: 0.10, blue: 0.16, alpha: 1),
            wall: UIColor(red: 0.16, green: 0.12, blue: 0.30, alpha: 1),
            palette: [
                UIColor(red: 0.95, green: 0.24, blue: 0.72, alpha: 1),
                UIColor(red: 0.20, green: 0.86, blue: 0.96, alpha: 1),
                UIColor(red: 0.95, green: 0.82, blue: 0.22, alpha: 1),
                UIColor(red: 0.56, green: 0.38, blue: 0.98, alpha: 1),
                UIColor(red: 0.32, green: 0.96, blue: 0.58, alpha: 1),
                UIColor(red: 0.98, green: 0.42, blue: 0.28, alpha: 1)
            ],
            style: .neon, seed: 0x4E04
        ),
        MapDefinition(
            id: "sky", name: "Sky Islands", tagline: "Floating islands above the clouds, widest map",
            arenaHalf: 44,
            skyTop: UIColor(red: 0.22, green: 0.52, blue: 0.94, alpha: 1),
            skyBottom: UIColor(red: 0.98, green: 0.78, blue: 0.90, alpha: 1),
            ground: UIColor(red: 0.42, green: 0.74, blue: 0.48, alpha: 1),
            wall: UIColor(red: 0.86, green: 0.92, blue: 1.00, alpha: 0.55),
            palette: [
                UIColor(red: 0.96, green: 0.48, blue: 0.58, alpha: 1),
                UIColor(red: 0.42, green: 0.72, blue: 0.98, alpha: 1),
                UIColor(red: 0.98, green: 0.82, blue: 0.36, alpha: 1),
                UIColor(red: 0.62, green: 0.48, blue: 0.94, alpha: 1),
                UIColor(red: 0.32, green: 0.82, blue: 0.72, alpha: 1),
                UIColor(red: 0.96, green: 0.64, blue: 0.32, alpha: 1)
            ],
            style: .sky, seed: 0x5B1
        )
    ]
}

enum GhostKind {
    case pbbv
    case daisy09
    case run
    case happymonkey
    case questionbot
    case seven77
    case one
    case bird
    case unreal
}

struct GhostEncounter {
    let code: String
    let name: String
    let mapID: String
    let area: String
    let hint: String
    let kind: GhostKind
}

/// Ghost mechanics follow the community ghost index:
/// PBBV walks a bridge between two platforms, bans players and hijacks speakers;
/// Daisy09 sings "Daisy Bell" and behaves like PBBV; RUN chases players with
/// "Run Rabids"; happymonkey watches and hums Daisy09's tune; QUESTIONBOT answers
/// yes/no and scans for threats; 777 becomes "Alternate"; 1 judges real/fake;
/// Bird chirps; UNREAL flickers on the rim.
enum GhostCatalog {
    static let encounters: [GhostEncounter] = [
        GhostEncounter(code: "PBBV", name: "PBBV", mapID: "neon",
                       area: "the neon bridge above the ruins",
                       hint: "PBBV walks the bridge between the two towers. Do not let him touch you — he bans players and hijacks the speakers.",
                       kind: .pbbv),
        GhostEncounter(code: "DAISY09", name: "Daisy09", mapID: "grove",
                       area: "the west treeline of Mossy Grove",
                       hint: "Daisy09 drifts through the trees singing Daisy Bell. Get caught in her song and she can kick you from the room.",
                       kind: .daisy09),
        GhostEncounter(code: "RUN", name: "RUN", mapID: "canyon",
                       area: "the Sunset Canyon floor",
                       hint: "RUN plays Run Rabids while chasing you. Outrun him — if he catches you, he bans you.",
                       kind: .run),
        GhostEncounter(code: "HAPPYMONKEY", name: "happymonkey", mapID: "frost",
                       area: "the frozen ridge of Frost Peak",
                       hint: "happymonkey watches from the ridge and softly hums Daisy09's tune. He vanishes when approached.",
                       kind: .happymonkey),
        GhostEncounter(code: "QUESTIONBOT", name: "QUESTIONBOT", mapID: "sky",
                       area: "the floating Sky Islands",
                       hint: "QUESTIONBOT answers yes/no: JUMP for YES, hold GRIP for NO, and listens for incoming ghosts.",
                       kind: .questionbot),
        GhostEncounter(code: "777", name: "777", mapID: "neon",
                       area: "the Neon Ruins",
                       hint: "777 moves around the ruins and temporarily changes its name to Alternate.",
                       kind: .seven77),
        GhostEncounter(code: "1", name: "1", mapID: "frost",
                       area: "the Frost Peak ice shelves",
                       hint: "1 appears to determine whether ghosts are real or fake. Related to QUESTIONBOT.",
                       kind: .one),
        GhostEncounter(code: "BIRD", name: "Bird", mapID: "grove",
                       area: "the Mossy Grove canopy",
                       hint: "Bird perches in the treetops and chirps. It faded out in 2022, so it only flickers into view.",
                       kind: .bird),
        GhostEncounter(code: "UNREAL", name: "UNREAL", mapID: "canyon",
                       area: "the Sunset Canyon rim",
                       hint: "UNREAL flickers at the edge of sight. No clear pattern or effect.",
                       kind: .unreal)
    ]

    static func encounter(for raw: String) -> GhostEncounter? {
        let c = MultiplayerManager.sanitize(raw)
        return encounters.first { $0.code == c }
    }
}

private func vAdd(_ a: SCNVector3, _ b: SCNVector3) -> SCNVector3 { SCNVector3(a.x + b.x, a.y + b.y, a.z + b.z) }
private func vSub(_ a: SCNVector3, _ b: SCNVector3) -> SCNVector3 { SCNVector3(a.x - b.x, a.y - b.y, a.z - b.z) }
private func vScale(_ a: SCNVector3, _ s: Float) -> SCNVector3 { SCNVector3(a.x * s, a.y * s, a.z * s) }
private func vLenXZ(_ a: SCNVector3) -> Float { sqrtf(a.x * a.x + a.z * a.z) }
private func vDistXZ(_ a: SCNVector3, _ b: SCNVector3) -> Float {
    let dx = a.x - b.x, dz = a.z - b.z
    return sqrtf(dx * dx + dz * dz)
}

private struct SeededRNG {
    var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }
    mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
    mutating func float(_ lo: Float, _ hi: Float) -> Float {
        let u = Float(next() & 0xFFFFFF) / Float(0xFFFFFF)
        return lo + (hi - lo) * u
    }
    mutating func int(_ lo: Int, _ hi: Int) -> Int {
        guard hi > lo else { return lo }
        return lo + Int(next() % UInt64(hi - lo + 1))
    }
}

private struct PlatformBox {
    let center: SCNVector3
    let size: SCNVector3
    let climbable: Bool
    var top: Float { center.y + size.y * 0.5 }
    var bottom: Float { center.y - size.y * 0.5 }
    var halfX: Float { size.x * 0.5 }
    var halfZ: Float { size.z * 0.5 }
    var minX: Float { center.x - halfX }
    var maxX: Float { center.x + halfX }
    var minZ: Float { center.z - halfZ }
    var maxZ: Float { center.z + halfZ }
}

final class GorillaRig {
    let root = SCNNode()
    let body = SCNNode()
    let head = SCNNode()
    let leftArm = SCNNode()
    let rightArm = SCNNode()
    let leftLeg = SCNNode()
    let rightLeg = SCNNode()
    let itMarker = SCNNode()
    let mouth = SCNNode()
}

private struct Bot {
    let root: SCNNode
    let rig: GorillaRig
    var pos: SCNVector3
    var isIt: Bool
    var wanderTarget: SCNVector3
    var speed: Float
    var name: String
    var phase: Float
    var moving: Bool = false
}

private struct RemotePlayer {
    let id: String
    let name: String
    let root: SCNNode
    let rig: GorillaRig
    var pos: SCNVector3
    var targetPos: SCNVector3
    var yaw: Float
    var targetYaw: Float
    var isIt: Bool
    var lastSeen: TimeInterval
}

final class GameController: NSObject, ObservableObject, SCNSceneRendererDelegate {
    let scene = SCNScene()
    let cameraNode = SCNNode()
    @Published var hud = GameHUD()
    @Published private(set) var selectedMapIndex = 0
    @Published private(set) var onlineCode = ""

    private let worldRoot = SCNNode()
    private let botsRoot = SCNNode()
    private let remoteRoot = SCNNode()
    private let handsNode = SCNNode()
    private let leftHandRoot = SCNNode()
    private let rightHandRoot = SCNNode()
    private var handMaterial = SCNMaterial()
    private var armMaterial = SCNMaterial()

    private var platforms: [PlatformBox] = []
    private var climbBoxes: [PlatformBox] = []
    private var walls: [PlatformBox] = []
    private var bots: [Bot] = []
    private var remotePlayers: [String: RemotePlayer] = [:]

    private var arenaHalf: Float = 32
    private var currentMap: MapDefinition = MapCatalog.maps[0]
    private let eyeHeight: Float = 1.6
    private let playerHeight: Float = 1.72
    private let playerRadius: Float = 0.38
    private let stepHeight: Float = 0.46
    private let gravity: Float = 22.0

    private var playerPos = SCNVector3(0, 1.6, 26)
    private var vx: Float = 0
    private var vy: Float = 0
    private var vz: Float = 0
    private var yaw: Float = 0
    private var pitch: Float = 0
    private var grounded = true
    private var grippingFrame = false
    private var playerIsIt = false
    private var tags = 0
    private var gameTime: TimeInterval = 90
    private var tagCooldown: TimeInterval = 0
    private var message = "Tag the IT gorilla!"
    private var lastTime: TimeInterval = 0
    private var hudAccumulator: TimeInterval = 0
    private var running = false
    private var gameOver = false
    private var furColor = UIColor(red: 0.24, green: 0.20, blue: 0.18, alpha: 1)
    private var furImageCache: [String: UIImage] = [:]
    private var groundImageCache: [String: UIImage] = [:]

    // Multiplayer
    private var multiplayer: MultiplayerManager?
    private var multiplayerActive = false
    private var multiplayerHost = false
    private var pendingPackets: [[String: Any]] = []
    private let packetLock = NSLock()
    private var sendAccumulator: TimeInterval = 0

    // Ghost encounter state
    private let ghostRoot = SCNNode()
    private var activeGhost: GhostEncounter?
    private var ghostRig: GorillaRig?
    private var ghostWaypoints: [SCNVector3] = []
    private var ghostIndex = 0
    private var ghostPos = SCNVector3Zero
    private var ghostTarget = SCNVector3Zero
    private var ghostVisible = false
    private var ghostReappear: TimeInterval = 0
    private var ghostStareTime: Float = 0
    private var ghostMessageCooldown: TimeInterval = 0
    private var ghostTeleportTimer: TimeInterval = 0
    private var ghostAltName = false
    private var ghostFlickerTime: Float = 0
    private var banTimer: Float = 0
    private var banSource = ""
    private var wasBanned = false
    private var questionCooldown: TimeInterval = 0
    private var activeGhostAudio = ""

    // Movement feel
    private var coyoteTimer: Float = 0
    private var jumpBuffer: Float = 0
    private var bobPhase: Float = 0
    private var cameraRoll: Float = 0
    private var cameraBob: Float = 0
    private var currentFOV: CGFloat = 96
    private var lastMoveInput = CGPoint.zero

    private struct Input {
        var move = CGPoint.zero
        var lookDX: CGFloat = 0
        var lookDY: CGFloat = 0
        var jump = false
        var grip = false
    }
    private var input = Input()
    private let lock = NSLock()

    override init() {
        super.init()
        scene.rootNode.addChildNode(worldRoot)
        scene.rootNode.addChildNode(botsRoot)
        scene.rootNode.addChildNode(remoteRoot)
        scene.rootNode.addChildNode(ghostRoot)
        buildCameraAndHands()
        buildBots()
        buildWorld(MapCatalog.maps[0])
        resetRound()
    }

    // MARK: - Public map / color API

    var maps: [MapDefinition] { MapCatalog.maps }
    var currentMapName: String { currentMap.name }

    func selectMap(_ index: Int) {
        guard index >= 0 && index < MapCatalog.maps.count else { return }
        selectedMapIndex = index
        buildWorld(MapCatalog.maps[index])
        resetRound()
    }

    func setFurColor(_ color: UIColor) {
        furColor = color
        let img = furTexture(color)
        handMaterial.diffuse.contents = img
        armMaterial.diffuse.contents = img
        handMaterial.diffuse.wrapS = .repeat
        handMaterial.diffuse.wrapT = .repeat
        armMaterial.diffuse.wrapS = .repeat
        armMaterial.diffuse.wrapT = .repeat
    }

    // MARK: - Materials and textures

    private func furTexture(_ base: UIColor) -> UIImage {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        base.getRed(&r, green: &g, blue: &b, alpha: &a)
        let key = String(format: "%.2f-%.2f-%.2f", r, g, b)
        if let cached = furImageCache[key] { return cached }
        let size = CGSize(width: 128, height: 128)
        let renderer = UIGraphicsImageRenderer(size: size)
        let img = renderer.image { ctx in
            base.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            var rng = SeededRNG(seed: UInt64(r * 1000) << 32 | UInt64(g * 1000) << 16 | UInt64(b * 1000) | 77)
            for _ in 0..<420 {
                let light = rng.float(0.55, 1.35)
                let alpha = rng.float(0.10, 0.28)
                UIColor(red: min(1, r * CGFloat(light)), green: min(1, g * CGFloat(light)), blue: min(1, b * CGFloat(light)), alpha: CGFloat(alpha)).setStroke()
                let x = CGFloat(rng.float(0, 128))
                let y = CGFloat(rng.float(0, 128))
                let len = CGFloat(rng.float(5, 14))
                let dx = CGFloat(rng.float(-2.5, 2.5))
                let path = UIBezierPath()
                path.move(to: CGPoint(x: x, y: y))
                path.addQuadCurve(to: CGPoint(x: x + dx, y: y + len), controlPoint: CGPoint(x: x + dx * 1.5, y: y + len * 0.5))
                path.lineWidth = CGFloat(rng.float(0.7, 1.6))
                path.stroke()
            }
            for _ in 0..<90 {
                let dark = rng.float(0.45, 0.85)
                UIColor(red: r * CGFloat(dark), green: g * CGFloat(dark), blue: b * CGFloat(dark), alpha: 0.18).setStroke()
                let x = CGFloat(rng.float(0, 128))
                let y = CGFloat(rng.float(0, 128))
                let len = CGFloat(rng.float(4, 10))
                let path = UIBezierPath()
                path.move(to: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x + CGFloat(rng.float(-1.5, 1.5)), y: y + len))
                path.lineWidth = 1.0
                path.stroke()
            }
        }
        furImageCache[key] = img
        return img
    }

    private func furMaterial(_ color: UIColor, roughness: CGFloat = 0.95) -> SCNMaterial {
        let m = SCNMaterial()
        m.diffuse.contents = furTexture(color)
        m.diffuse.wrapS = .repeat
        m.diffuse.wrapT = .repeat
        m.diffuse.contentsTransform = SCNMatrix4MakeScale(1.6, 1.6, 1.0)
        m.roughness.contents = NSNumber(value: Double(roughness))
        m.metalness.contents = NSNumber(value: 0.0)
        return m
    }

    private func material(_ color: UIColor, roughness: CGFloat = 0.82, emissive: UIColor? = nil) -> SCNMaterial {
        let m = SCNMaterial()
        m.diffuse.contents = color
        m.roughness.contents = NSNumber(value: Double(roughness))
        m.metalness.contents = NSNumber(value: 0.0)
        if let emissive {
            m.emission.contents = emissive
        }
        return m
    }

    private func gradientImage(top: UIColor, bottom: UIColor) -> UIImage {
        let size = CGSize(width: 8, height: 256)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let colors = [top.cgColor, bottom.cgColor] as CFArray
            let space = CGColorSpaceCreateDeviceRGB()
            if let grad = CGGradient(colorsSpace: space, colors: colors, locations: [0, 1]) {
                ctx.cgContext.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: size.height), options: [])
            }
        }
    }

    // MARK: - World construction

    private func groundTexture(_ base: UIColor, style: SceneryStyle) -> UIImage {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        base.getRed(&r, green: &g, blue: &b, alpha: &a)
        let key = String(format: "ground-%.2f-%.2f-%.2f-%d", r, g, b, style.hashValue)
        if let cached = groundImageCache[key] { return cached }
        let size = CGSize(width: 256, height: 256)
        let renderer = UIGraphicsImageRenderer(size: size)
        var rng = SeededRNG(seed: UInt64(r * 1000) << 32 | UInt64(g * 1000) << 16 | UInt64(b * 1000) | UInt64(style.hashValue & 0xFF))
        let img = renderer.image { ctx in
            base.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            // Large soft mottles
            for _ in 0..<160 {
                let light = rng.float(0.72, 1.28)
                let alpha = CGFloat(rng.float(0.05, 0.16))
                let col = UIColor(red: min(1, r * CGFloat(light)), green: min(1, g * CGFloat(light)), blue: min(1, b * CGFloat(light)), alpha: alpha)
                col.setFill()
                let w = CGFloat(rng.float(8, 42))
                let h = CGFloat(rng.float(6, 30))
                let x = CGFloat(rng.float(0, 256))
                let y = CGFloat(rng.float(0, 256))
                UIBezierPath(ovalIn: CGRect(x: x, y: y, width: w, height: h)).fill()
            }
            // Fine speckles / grain
            for _ in 0..<900 {
                let light = rng.float(0.65, 1.35)
                let alpha = CGFloat(rng.float(0.08, 0.22))
                UIColor(red: min(1, r * CGFloat(light)), green: min(1, g * CGFloat(light)), blue: min(1, b * CGFloat(light)), alpha: alpha).setFill()
                let s = CGFloat(rng.float(1.0, 3.2))
                let x = CGFloat(rng.float(0, 256))
                let y = CGFloat(rng.float(0, 256))
                UIBezierPath(ovalIn: CGRect(x: x, y: y, width: s, height: s * CGFloat(rng.float(0.6, 1.6)))).fill()
            }
            switch style {
            case .grove:
                for _ in 0..<300 {
                    let shade = rng.float(0.55, 1.25)
                    UIColor(red: 0.10 * CGFloat(shade), green: 0.34 * CGFloat(shade), blue: 0.12 * CGFloat(shade), alpha: 0.30).setStroke()
                    let x = CGFloat(rng.float(0, 256)), y = CGFloat(rng.float(0, 256))
                    let len = CGFloat(rng.float(3, 9))
                    let path = UIBezierPath()
                    path.move(to: CGPoint(x: x, y: y))
                    path.addQuadCurve(to: CGPoint(x: x + CGFloat(rng.float(-2, 2)), y: y - len), controlPoint: CGPoint(x: x + CGFloat(rng.float(-3, 3)), y: y - len * 0.5))
                    path.lineWidth = CGFloat(rng.float(0.6, 1.3))
                    path.stroke()
                }
            case .canyon:
                for _ in 0..<26 {
                    let dark = rng.float(0.62, 0.90)
                    UIColor(red: r * CGFloat(dark), green: g * CGFloat(dark), blue: b * CGFloat(dark), alpha: 0.45).setStroke()
                    let x = CGFloat(rng.float(0, 256)), y = CGFloat(rng.float(0, 256))
                    let path = UIBezierPath()
                    path.move(to: CGPoint(x: x, y: y))
                    path.addCurve(to: CGPoint(x: x + CGFloat(rng.float(-70, 70)), y: y + CGFloat(rng.float(20, 80))),
                                  controlPoint1: CGPoint(x: x + CGFloat(rng.float(-20, 20)), y: y + CGFloat(rng.float(10, 40))),
                                  controlPoint2: CGPoint(x: x + CGFloat(rng.float(-50, 50)), y: y + CGFloat(rng.float(10, 60))))
                    path.lineWidth = CGFloat(rng.float(1.0, 2.4))
                    path.stroke()
                }
            case .frost:
                for _ in 0..<420 {
                    let alpha = CGFloat(rng.float(0.15, 0.55))
                    UIColor(white: 1.0, alpha: alpha).setFill()
                    let x = CGFloat(rng.float(0, 256)), y = CGFloat(rng.float(0, 256))
                    let s = CGFloat(rng.float(0.8, 2.5))
                    UIBezierPath(ovalIn: CGRect(x: x, y: y, width: s, height: s)).fill()
                }
                for _ in 0..<16 {
                    UIColor(white: 1.0, alpha: 0.25).setStroke()
                    let x = CGFloat(rng.float(0, 256)), y = CGFloat(rng.float(0, 256))
                    let path = UIBezierPath()
                    for k in 0..<5 {
                        let ang = CGFloat(k) * .pi / 5
                        path.move(to: CGPoint(x: x, y: y))
                        path.addLine(to: CGPoint(x: x + cos(ang) * 10, y: y + sin(ang) * 10))
                    }
                    path.lineWidth = 0.8
                    path.stroke()
                }
            case .neon:
                let glow = UIColor(red: 0.25, green: 0.80, blue: 0.95, alpha: 0.25)
                glow.setStroke()
                for i in 0..<8 {
                    let p = CGFloat(i) * 32 + 8
                    let path = UIBezierPath()
                    path.move(to: CGPoint(x: p, y: 0)); path.addLine(to: CGPoint(x: p, y: 256))
                    path.move(to: CGPoint(x: 0, y: p)); path.addLine(to: CGPoint(x: 256, y: p))
                    path.lineWidth = 1.2
                    path.stroke()
                }
                for _ in 0..<18 {
                    let col = [UIColor(red: 0.95, green: 0.25, blue: 0.72, alpha: 0.28),
                               UIColor(red: 0.20, green: 0.86, blue: 0.96, alpha: 0.24),
                               UIColor(red: 0.60, green: 0.38, blue: 0.98, alpha: 0.24)][Int(rng.int(0, 2))]
                    col.setFill()
                    UIBezierPath(ovalIn: CGRect(x: CGFloat(rng.float(0, 240)), y: CGFloat(rng.float(0, 240)), width: CGFloat(rng.float(10, 40)), height: CGFloat(rng.float(4, 14)))).fill()
                }
            case .sky:
                for _ in 0..<24 {
                    UIColor(white: 1.0, alpha: CGFloat(rng.float(0.16, 0.42))).setFill()
                    let w = CGFloat(rng.float(35, 95))
                    let h = CGFloat(rng.float(12, 30))
                    UIBezierPath(ovalIn: CGRect(x: CGFloat(rng.float(0, 230)), y: CGFloat(rng.float(0, 230)), width: w, height: h)).fill()
                }
                for _ in 0..<220 {
                    UIColor(red: 0.20, green: 0.52, blue: 0.28, alpha: 0.25).setStroke()
                    let x = CGFloat(rng.float(0, 256)), y = CGFloat(rng.float(0, 256))
                    let p = UIBezierPath()
                    p.move(to: CGPoint(x: x, y: y)); p.addLine(to: CGPoint(x: x + CGFloat(rng.float(-2, 2)), y: y - CGFloat(rng.float(2, 6))))
                    p.lineWidth = 1
                    p.stroke()
                }
            }
        }
        groundImageCache[key] = img
        return img
    }

    private enum PlatformShape {
        case slab
        case disc
        case island
        case mesa
        case crystal
        case spire
    }

    private func topColor(for color: UIColor, style: SceneryStyle) -> UIColor {
        switch style {
        case .frost: return UIColor(red: 0.94, green: 0.97, blue: 1.0, alpha: 1)
        case .canyon: return color.lighter(1.18)
        case .neon: return color.lighter(1.08)
        case .sky: return color.lighter(1.15)
        case .grove: return color.lighter(1.10)
        }
    }

    private func addNeonTrim(center: SCNVector3, size: SCNVector3, color: UIColor, topY: Float) {
        let mats = material(color, roughness: 0.3, emissive: color)
        let h: Float = 0.07
        let w = size.x * 0.94, d = size.z * 0.94
        let specs: [(SCNVector3, SCNVector3)] = [
            (SCNVector3(center.x, topY + 0.06, center.z - d * 0.5), SCNVector3(w, h, 0.09)),
            (SCNVector3(center.x, topY + 0.06, center.z + d * 0.5), SCNVector3(w, h, 0.09)),
            (SCNVector3(center.x - w * 0.5, topY + 0.06, center.z), SCNVector3(0.09, h, d)),
            (SCNVector3(center.x + w * 0.5, topY + 0.06, center.z), SCNVector3(0.09, h, d))
        ]
        for (pos, sz) in specs {
            let b = SCNBox(width: CGFloat(sz.x), height: CGFloat(sz.y), length: CGFloat(sz.z), chamferRadius: 0.02)
            b.materials = [mats]
            let n = SCNNode(geometry: b)
            n.position = pos
            n.castsShadow = false
            worldRoot.addChildNode(n)
        }
    }

    private func addBox(center: SCNVector3, size: SCNVector3, color: UIColor, climbable: Bool, support: Bool, emissive: UIColor? = nil, parent: SCNNode? = nil) {
        let box = SCNBox(width: CGFloat(size.x), height: CGFloat(size.y), length: CGFloat(size.z), chamferRadius: 0.14)
        box.materials = [material(color, emissive: emissive)]
        let node = SCNNode(geometry: box)
        node.position = center
        node.name = "decor"
        (parent ?? worldRoot).addChildNode(node)
        if support || climbable {
            let pb = PlatformBox(center: center, size: size, climbable: climbable)
            if support { platforms.append(pb) }
            if climbable { climbBoxes.append(pb) }
        }
    }

    private func addPlatform(center: SCNVector3, size: SCNVector3, color: UIColor, shape: PlatformShape = .slab, emissive: UIColor? = nil) {
        let pb = PlatformBox(center: center, size: size, climbable: true)
        platforms.append(pb)
        climbBoxes.append(pb)
        let style = currentMap.style
        let hx = size.x / 2, hz = size.z / 2
        let minHalf = min(hx, hz)
        let sideMat = material(color, roughness: style == .neon ? 0.45 : 0.88, emissive: emissive)
        let capMat = material(topColor(for: color, style: style), roughness: style == .frost ? 0.28 : 0.92, emissive: emissive)
        let rockMat = material(UIColor(red: 0.38, green: 0.33, blue: 0.30, alpha: 1), roughness: 0.95)

        switch shape {
        case .slab:
            let chamfer = CGFloat(min(0.46, max(0.12, min(size.x, size.z, max(0.4, size.y)) * 0.22)))
            let box = SCNBox(width: CGFloat(size.x), height: CGFloat(size.y), length: CGFloat(size.z), chamferRadius: chamfer)
            box.materials = [sideMat]
            let node = SCNNode(geometry: box)
            node.position = center
            worldRoot.addChildNode(node)
            if size.y >= 0.45 {
                let cap = SCNBox(width: CGFloat(size.x * 0.93), height: 0.08, length: CGFloat(size.z * 0.93), chamferRadius: chamfer * 0.85)
                cap.materials = [capMat]
                let cn = SCNNode(geometry: cap)
                cn.position = SCNVector3(center.x, pb.top + 0.02, center.z)
                cn.castsShadow = false
                worldRoot.addChildNode(cn)
            }
            if style == .neon { addNeonTrim(center: center, size: size, color: emissive ?? color, topY: pb.top) }
        case .disc:
            let radius = minHalf * 0.98
            let cyl = SCNCylinder(radius: CGFloat(radius), height: CGFloat(size.y))
            cyl.radialSegmentCount = 36
            cyl.materials = [sideMat]
            let node = SCNNode(geometry: cyl)
            node.position = center
            worldRoot.addChildNode(node)
            let cap = SCNCylinder(radius: CGFloat(radius * 0.93), height: 0.08)
            cap.radialSegmentCount = 36
            cap.materials = [capMat]
            let cn = SCNNode(geometry: cap)
            cn.position = SCNVector3(center.x, pb.top + 0.02, center.z)
            cn.castsShadow = false
            worldRoot.addChildNode(cn)
            if style == .neon {
                let ring = SCNTorus(ringRadius: CGFloat(radius * 0.95), pipeRadius: 0.06)
                ring.materials = [material(emissive ?? color, roughness: 0.3, emissive: emissive ?? color)]
                let rn = SCNNode(geometry: ring)
                rn.position = SCNVector3(center.x, pb.top + 0.08, center.z)
                rn.eulerAngles = SCNVector3(Float.pi / 2, 0, 0)
                rn.castsShadow = false
                worldRoot.addChildNode(rn)
            }
        case .island:
            let radius = minHalf * 0.96
            let topThickness = min(max(0.42, size.y * 0.35), max(0.42, size.y))
            let top = SCNCylinder(radius: CGFloat(radius), height: CGFloat(topThickness))
            top.radialSegmentCount = 32
            top.materials = [sideMat]
            let topNode = SCNNode(geometry: top)
            topNode.position = SCNVector3(center.x, pb.top - topThickness / 2, center.z)
            worldRoot.addChildNode(topNode)
            let cap = SCNCylinder(radius: CGFloat(radius * 0.94), height: 0.08)
            cap.radialSegmentCount = 32
            cap.materials = [capMat]
            let cn = SCNNode(geometry: cap)
            cn.position = SCNVector3(center.x, pb.top + 0.02, center.z)
            cn.castsShadow = false
            worldRoot.addChildNode(cn)
            let depth = max(1.6, size.y * 0.8 + 2.2)
            let cone = SCNCone(topRadius: CGFloat(radius * 0.94), bottomRadius: 0.12, height: CGFloat(depth))
            cone.radialSegmentCount = 24
            cone.materials = [style == .sky ? rockMat : material(color.darker(0.62), roughness: 0.95)]
            let coneNode = SCNNode(geometry: cone)
            coneNode.position = SCNVector3(center.x, pb.top - topThickness - depth / 2 + 0.05, center.z)
            worldRoot.addChildNode(coneNode)
            // Hanging rock chunks under the island
            for k in 0..<3 {
                let a = Float(k) * 2.1 + center.x * 0.13
                let rr = CGFloat(minHalf * 0.35)
                let rock = SCNSphere(radius: rr)
                rock.materials = [rockMat]
                let rn = SCNNode(geometry: rock)
                rn.position = SCNVector3(center.x + cosf(a) * radius * 0.35, pb.top - topThickness - depth * 0.35 - Float(k) * 0.3, center.z + sinf(a) * radius * 0.35)
                rn.scale = SCNVector3(0.8, 1.6, 0.8)
                worldRoot.addChildNode(rn)
            }
        case .mesa:
            let tiers = 3
            let tierH = size.y / Float(tiers)
            for t in 0..<tiers {
                let frac = Float(tiers - t) / Float(tiers)
                let shrink = 0.86 + 0.14 * frac
                let w = size.x * shrink
                let d = size.z * shrink
                let h = tierH + 0.06
                let cy = pb.bottom + tierH * Float(t + 1) - h / 2
                let box = SCNBox(width: CGFloat(w), height: CGFloat(h), length: CGFloat(d), chamferRadius: 0.30)
                let shade = 0.82 + 0.12 * Float(t)
                box.materials = [material(color.darker(CGFloat(shade)), roughness: 0.92)]
                let n = SCNNode(geometry: box)
                n.position = SCNVector3(center.x, cy, center.z)
                worldRoot.addChildNode(n)
            }
            let cap = SCNBox(width: CGFloat(size.x * 0.72), height: 0.08, length: CGFloat(size.z * 0.72), chamferRadius: 0.22)
            cap.materials = [capMat]
            let cn = SCNNode(geometry: cap)
            cn.position = SCNVector3(center.x, pb.top + 0.02, center.z)
            cn.castsShadow = false
            worldRoot.addChildNode(cn)
        case .crystal:
            let radius = minHalf * 0.90
            let cyl = SCNCylinder(radius: CGFloat(radius), height: CGFloat(size.y))
            cyl.radialSegmentCount = 6
            let mat = material(color, roughness: 0.16)
            mat.transparency = 0.86
            mat.emission.contents = color.withAlphaComponent(0.25)
            cyl.materials = [mat]
            let node = SCNNode(geometry: cyl)
            node.position = center
            worldRoot.addChildNode(node)
            let cap = SCNCylinder(radius: CGFloat(radius * 0.88), height: 0.10)
            cap.radialSegmentCount = 6
            cap.materials = [material(UIColor(red: 0.94, green: 0.97, blue: 1.0, alpha: 1), roughness: 0.28)]
            let cn = SCNNode(geometry: cap)
            cn.position = SCNVector3(center.x, pb.top + 0.02, center.z)
            worldRoot.addChildNode(cn)
        case .spire:
            let radius = minHalf * 0.88
            switch style {
            case .neon:
                let cyl = SCNCylinder(radius: CGFloat(radius), height: CGFloat(size.y))
                cyl.radialSegmentCount = 16
                cyl.materials = [material(UIColor(red: 0.10, green: 0.09, blue: 0.18, alpha: 1), roughness: 0.4, emissive: emissive ?? color)]
                let node = SCNNode(geometry: cyl)
                node.position = center
                worldRoot.addChildNode(node)
                for k in 1...4 {
                    let y = pb.bottom + size.y * Float(k) / 5.0
                    let ring = SCNTorus(ringRadius: CGFloat(radius * 1.02), pipeRadius: 0.055)
                    ring.materials = [material(emissive ?? color, roughness: 0.25, emissive: emissive ?? color)]
                    let rn = SCNNode(geometry: ring)
                    rn.position = SCNVector3(center.x, y, center.z)
                    rn.eulerAngles = SCNVector3(Float.pi / 2, 0, 0)
                    rn.castsShadow = false
                    worldRoot.addChildNode(rn)
                }
            case .frost:
                let cone = SCNCone(topRadius: CGFloat(radius * 0.28), bottomRadius: CGFloat(radius), height: CGFloat(size.y))
                cone.radialSegmentCount = 7
                cone.materials = [material(color, roughness: 0.25)]
                let n = SCNNode(geometry: cone)
                n.position = center
                worldRoot.addChildNode(n)
                let cap = SCNCone(topRadius: 0.10, bottomRadius: CGFloat(radius * 0.48), height: CGFloat(size.y * 0.28))
                cap.radialSegmentCount = 7
                cap.materials = [material(UIColor(white: 0.95, alpha: 1), roughness: 0.55)]
                let cn = SCNNode(geometry: cap)
                cn.position = SCNVector3(center.x, pb.top - size.y * 0.14 + 0.06, center.z)
                worldRoot.addChildNode(cn)
            case .canyon:
                let tiers = 4
                let th = size.y / Float(tiers)
                for t in 0..<tiers {
                    let shrink = 1.0 - Float(t) * 0.12
                    let b = SCNBox(width: CGFloat(size.x * shrink), height: CGFloat(th + 0.05), length: CGFloat(size.z * shrink), chamferRadius: 0.24)
                    b.materials = [material(color.darker(0.82 + CGFloat(t) * 0.04), roughness: 0.93)]
                    let n = SCNNode(geometry: b)
                    n.position = SCNVector3(center.x, pb.bottom + th * Float(t) + th / 2, center.z)
                    worldRoot.addChildNode(n)
                }
                let cap = SCNBox(width: CGFloat(size.x * 0.62), height: 0.10, length: CGFloat(size.z * 0.62), chamferRadius: 0.2)
                cap.materials = [capMat]
                let cn = SCNNode(geometry: cap)
                cn.position = SCNVector3(center.x, pb.top + 0.03, center.z)
                worldRoot.addChildNode(cn)
            case .grove:
                let cyl = SCNCylinder(radius: CGFloat(radius * 0.9), height: CGFloat(size.y))
                cyl.radialSegmentCount = 18
                cyl.materials = [material(UIColor(red: 0.42, green: 0.36, blue: 0.30, alpha: 1), roughness: 0.95)]
                let n = SCNNode(geometry: cyl)
                n.position = center
                worldRoot.addChildNode(n)
                let cap = SCNCylinder(radius: CGFloat(radius * 0.82), height: 0.12)
                cap.radialSegmentCount = 18
                cap.materials = [capMat]
                let cn = SCNNode(geometry: cap)
                cn.position = SCNVector3(center.x, pb.top + 0.03, center.z)
                worldRoot.addChildNode(cn)
            case .sky:
                let cyl = SCNCylinder(radius: CGFloat(radius), height: CGFloat(size.y))
                cyl.radialSegmentCount = 24
                cyl.materials = [sideMat]
                let n = SCNNode(geometry: cyl)
                n.position = center
                worldRoot.addChildNode(n)
                let depth = max(2.2, size.y)
                let cone = SCNCone(topRadius: CGFloat(radius), bottomRadius: 0.1, height: CGFloat(depth))
                cone.radialSegmentCount = 20
                cone.materials = [rockMat]
                let cn = SCNNode(geometry: cone)
                cn.position = SCNVector3(center.x, pb.bottom - depth / 2 + 0.06, center.z)
                worldRoot.addChildNode(cn)
            }
        }
    }

    private func addWall(center: SCNVector3, size: SCNVector3, color: UIColor) {
        let box = SCNBox(width: CGFloat(size.x), height: CGFloat(size.y), length: CGFloat(size.z), chamferRadius: 0.32)
        let mat = material(color, roughness: 0.95)
        mat.diffuse.contents = groundTexture(color, style: currentMap.style)
        mat.diffuse.wrapS = .repeat
        mat.diffuse.wrapT = .repeat
        mat.diffuse.contentsTransform = SCNMatrix4MakeScale(3, 2, 1)
        box.materials = [mat]
        let node = SCNNode(geometry: box)
        node.position = center
        worldRoot.addChildNode(node)
        let top = SCNBox(width: CGFloat(size.x * 0.96), height: 0.12, length: CGFloat(size.z * 0.96), chamferRadius: 0.22)
        top.materials = [material(topColor(for: color, style: currentMap.style), roughness: 0.9)]
        let tn = SCNNode(geometry: top)
        tn.position = SCNVector3(center.x, center.y + size.y / 2 + 0.05, center.z)
        tn.castsShadow = false
        worldRoot.addChildNode(tn)
        let pb = PlatformBox(center: center, size: size, climbable: true)
        climbBoxes.append(pb)
        walls.append(pb)
    }

    func buildWorld(_ map: MapDefinition) {
        currentMap = map
        arenaHalf = map.arenaHalf
        platforms.removeAll()
        climbBoxes.removeAll()
        walls.removeAll()
        for child in worldRoot.childNodes { child.removeFromParentNode() }
        scene.background.contents = gradientImage(top: map.skyTop, bottom: map.skyBottom)
        scene.fogColor = map.skyBottom
        scene.fogStartDistance = CGFloat(map.arenaHalf * 1.15)
        scene.fogEndDistance = CGFloat(map.arenaHalf * 2.7)
        scene.fogDensityExponent = 1.5

        let half = map.arenaHalf
        let spawnZ = half - 4.5

        // Ground with mottled terrain texture
        let groundGeo = SCNBox(width: CGFloat(half * 2 + 2), height: 0.4, length: CGFloat(half * 2 + 2), chamferRadius: 0.0)
        let groundMat = material(map.ground, roughness: 0.96)
        groundMat.diffuse.contents = groundTexture(map.ground, style: map.style)
        groundMat.diffuse.wrapS = .repeat
        groundMat.diffuse.wrapT = .repeat
        groundMat.diffuse.contentsTransform = SCNMatrix4MakeScale(8, 8, 1)
        groundGeo.materials = [groundMat]
        let ground = SCNNode(geometry: groundGeo)
        ground.position = SCNVector3(0, -0.2, 0)
        ground.castsShadow = false
        worldRoot.addChildNode(ground)

        // Boundary walls
        let wallHeight: Float = 6.4
        addWall(center: SCNVector3(half + 0.4, wallHeight / 2, 0), size: SCNVector3(0.8, wallHeight, half * 2 + 1.6), color: map.wall)
        addWall(center: SCNVector3(-half - 0.4, wallHeight / 2, 0), size: SCNVector3(0.8, wallHeight, half * 2 + 1.6), color: map.wall)
        addWall(center: SCNVector3(0, wallHeight / 2, half + 0.4), size: SCNVector3(half * 2 + 1.6, wallHeight, 0.8), color: map.wall)
        addWall(center: SCNVector3(0, wallHeight / 2, -half - 0.4), size: SCNVector3(half * 2 + 1.6, wallHeight, 0.8), color: map.wall)

        var rng = SeededRNG(seed: map.seed)
        let palette = map.palette
        let ringShape: (Int) -> PlatformShape = { idx in
            switch map.style {
            case .grove: return idx % 2 == 0 ? .island : .disc
            case .canyon: return idx % 2 == 0 ? .mesa : .slab
            case .frost: return idx % 2 == 0 ? .crystal : .disc
            case .neon: return idx % 2 == 0 ? .disc : .slab
            case .sky: return idx % 2 == 0 ? .island : .disc
            }
        }

        // Central tiered structure
        addPlatform(center: SCNVector3(0, 0.4, 0), size: SCNVector3(11, 0.8, 11), color: palette[0], shape: .slab)
        addPlatform(center: SCNVector3(0, 2.5, 0), size: SCNVector3(5.5, 4.2, 5.5), color: palette[1], shape: map.style == .canyon ? .mesa : .slab)
        addPlatform(center: SCNVector3(0, 5.2, 0), size: SCNVector3(6.6, 1.3, 6.6), color: palette[2], shape: .slab)
        addPlatform(center: SCNVector3(0, 6.4, 0), size: SCNVector3(2.2, 1.1, 2.2), color: palette[3], shape: .slab)
        addPlatform(center: SCNVector3(0, 7.4, 0), size: SCNVector3(0.6, 1.0, 0.6), color: palette[4], shape: .slab)
        addPlatform(center: SCNVector3(0, 0.2, 6.8), size: SCNVector3(3.0, 0.4, 1.4), color: palette[3], shape: .slab)
        addPlatform(center: SCNVector3(0, 0.4, 6.1), size: SCNVector3(2.8, 0.8, 1.2), color: palette[4], shape: .slab)

        if map.id == "neon" {
            // PBBV's bridge between two platforms (lore: walks a bridge between two platforms)
            let bz = -half * 0.43
            addPlatform(center: SCNVector3(-11, 1.5, bz), size: SCNVector3(4.0, 3.0, 4.0), color: palette[1], shape: .slab)
            addPlatform(center: SCNVector3(11, 1.5, bz), size: SCNVector3(4.0, 3.0, 4.0), color: palette[1], shape: .slab)
            addPlatform(center: SCNVector3(0, 2.85, bz), size: SCNVector3(18.5, 0.3, 2.2), color: palette[0], shape: .slab)
        }

        // Spiral steps up the central tower
        for i in 0..<7 {
            let top = 0.8 + Float(i + 1) * 0.58
            let ang = Float(i) * 0.85
            let cx = cosf(ang) * 4.4
            let cz = sinf(ang) * 4.4
            addPlatform(center: SCNVector3(cx, top / 2, cz), size: SCNVector3(2.2, top, 1.5),
                        color: palette[(i + 1) % palette.count], shape: i % 2 == 0 ? .slab : .disc)
        }

        // Ring platforms + stepping bridges
        let ringCount = map.style == .sky ? 10 : 8
        let ringRadius = half * 0.58
        for i in 0..<ringCount {
            let ang = Float(i) / Float(ringCount) * Float.pi * 2 + rng.float(-0.12, 0.12)
            let r = ringRadius * rng.float(0.88, 1.08)
            let x = cosf(ang) * r
            let z = sinf(ang) * r
            let w = rng.float(4.8, 7.8)
            let d = rng.float(4.8, 7.8)
            let h = rng.float(1.4, 4.4)
            if abs(x) < 4.5 && abs(z - spawnZ) < 4.8 { continue }
            addPlatform(center: SCNVector3(x, h / 2, z), size: SCNVector3(w, h, d),
                        color: palette[i % palette.count], shape: ringShape(i))
            if i % 2 == 0 {
                let tw = w * 0.55
                addPlatform(center: SCNVector3(x + rng.float(-0.8, 0.8), h + 0.55, z + rng.float(-0.8, 0.8)),
                            size: SCNVector3(tw, 1.1, tw), color: palette[(i + 2) % palette.count], shape: .disc)
            }
            let steps = 3
            for s in 1...steps {
                let t = Float(s) / Float(steps + 1)
                let bx = x * t
                let bz = z * t
                let bh = Float(s) * (h / Float(steps + 1))
                let bw = rng.float(2.4, 3.2)
                if abs(bx) < 3.0 && abs(bz) < 3.0 { continue }
                addPlatform(center: SCNVector3(bx, bh / 2, bz), size: SCNVector3(bw, max(0.4, bh), 2.2),
                            color: palette[(i + s) % palette.count], shape: .slab)
            }
        }

        // Mid-ring islands
        let midCount = 8
        let midRadius = half * 0.36
        for i in 0..<midCount {
            let ang = Float(i) / Float(midCount) * Float.pi * 2 + 0.35
            let x = cosf(ang) * midRadius + rng.float(-1.4, 1.4)
            let z = sinf(ang) * midRadius + rng.float(-1.4, 1.4)
            if abs(x) < 4.3 && abs(z) < 6.2 { continue }
            let h = rng.float(1.0, 2.8)
            let w = rng.float(2.4, 3.8)
            let shape: PlatformShape
            switch map.style {
            case .sky: shape = .island
            case .canyon: shape = .mesa
            case .frost: shape = .crystal
            default: shape = .disc
            }
            addPlatform(center: SCNVector3(x, h / 2, z), size: SCNVector3(w, h, w),
                        color: palette[(i + 3) % palette.count], shape: shape)
        }

        // Tall spires
        let spireCount = map.style == .sky ? 4 : 6
        for i in 0..<spireCount {
            let ang = Float(i) / Float(spireCount) * Float.pi * 2 + 0.5
            let r = half * rng.float(0.70, 0.84)
            let x = cosf(ang) * r
            let z = sinf(ang) * r
            if abs(x) < 5 && abs(z - spawnZ) < 5 { continue }
            let h = rng.float(7.0, 11.5)
            let w = rng.float(2.6, 3.6)
            addPlatform(center: SCNVector3(x, h / 2, z), size: SCNVector3(w, h, w),
                        color: palette[(i + 2) % palette.count], shape: .spire)
            for ledge in 1...3 {
                let ly = h * Float(ledge) / 4.0
                let la = Float(ledge) * 1.3 + Float(i)
                addPlatform(center: SCNVector3(x + cosf(la) * (w * 0.65), ly, z + sinf(la) * (w * 0.65)),
                            size: SCNVector3(1.8, 0.24, 1.8), color: palette[(i + ledge) % palette.count], shape: .disc)
            }
        }

        // Outer small platforms
        let outerCount = 12
        for i in 0..<outerCount {
            let ang = Float(i) / Float(outerCount) * Float.pi * 2 + rng.float(-0.15, 0.15)
            let r = half - rng.float(3.2, 6.5)
            let x = cosf(ang) * r
            let z = sinf(ang) * r
            if abs(x) < 4.5 && abs(z - spawnZ) < 4.8 { continue }
            let w = rng.float(2.4, 4.2)
            let h = rng.float(0.8, 2.2)
            addPlatform(center: SCNVector3(x, h / 2, z), size: SCNVector3(w, h, w),
                        color: palette[(i + 4) % palette.count], shape: i % 2 == 0 ? .disc : ringShape(i + 1))
        }

        // Extra challenge towers on bigger maps
        if half > 34 {
            let extra = map.style == .sky ? 5 : 4
            for i in 0..<extra {
                let ang = Float(i) / Float(extra) * Float.pi * 2 + 0.9
                let r = half * 0.48
                let x = cosf(ang) * r
                let z = sinf(ang) * r
                if abs(x) < 5 && abs(z - spawnZ) < 5 { continue }
                let h = rng.float(5.0, 8.5)
                addPlatform(center: SCNVector3(x, h / 2, z), size: SCNVector3(2.4, h, 2.4),
                            color: palette[(i + 1) % palette.count], shape: .spire)
                addPlatform(center: SCNVector3(x, h + 0.4, z), size: SCNVector3(3.6, 0.8, 3.6),
                            color: palette[(i + 5) % palette.count], shape: .disc)
            }
        }

        buildTerrainDecor(map: map, half: half, spawnZ: spawnZ, rng: &rng)
        buildScenery(map: map, half: half, spawnZ: spawnZ, rng: &rng)
        buildLights(map: map)

    }

    private func addTerrainPatch(radius: Float, x: Float, z: Float, color: UIColor, y: Float = 0.012) {
        let cyl = SCNCylinder(radius: CGFloat(radius), height: 0.02)
        cyl.radialSegmentCount = 18
        cyl.materials = [material(color, roughness: 0.96)]
        let n = SCNNode(geometry: cyl)
        n.position = SCNVector3(x, y, z)
        n.castsShadow = false
        worldRoot.addChildNode(n)
    }

    private func buildTerrainDecor(map: MapDefinition, half: Float, spawnZ: Float, rng: inout SeededRNG) {
        // Ground patches / paths / puddles
        for _ in 0..<34 {
            let x = rng.float(-half + 1.5, half - 1.5)
            let z = rng.float(-half + 1.5, half - 1.5)
            if abs(x) < 6 && abs(z) < 6 { continue }
            let r = rng.float(0.7, 2.8)
            let col: UIColor
            switch map.style {
            case .grove, .sky:
                col = map.ground.darker(CGFloat(rng.float(0.78, 0.92)))
            case .canyon:
                col = map.ground.lighter(CGFloat(rng.float(0.88, 1.08))).withAlphaComponent(1)
            case .frost:
                col = map.ground.darker(CGFloat(rng.float(0.88, 0.98)))
            case .neon:
                col = UIColor(red: 0.12, green: 0.11, blue: 0.20, alpha: 1)
            }
            addTerrainPatch(radius: r, x: x, z: z, color: col)
        }
        for _ in 0..<4 {
            let x = rng.float(-half * 0.7, half * 0.7)
            let z = rng.float(-half * 0.7, half * 0.7)
            if abs(x) < 7 && abs(z) < 7 { continue }
            if map.style == .grove || map.style == .frost {
                let r = rng.float(1.4, 2.6)
                let puddle = SCNCylinder(radius: CGFloat(r), height: 0.015)
                puddle.radialSegmentCount = 22
                let m = material(map.style == .frost ? UIColor(red: 0.72, green: 0.88, blue: 1.0, alpha: 0.82) : UIColor(red: 0.30, green: 0.66, blue: 0.86, alpha: 0.72), roughness: 0.08)
                puddle.materials = [m]
                let pn = SCNNode(geometry: puddle)
                pn.position = SCNVector3(x, 0.02, z)
                pn.scale = SCNVector3(1.0, 1.0, rng.float(0.65, 1.0))
                pn.castsShadow = false
                worldRoot.addChildNode(pn)
            }
        }
        // Grass tufts / snow mounds / glow shards / pebbles
        let tuftCount = map.style == .neon ? 36 : 90
        for _ in 0..<tuftCount {
            let x = rng.float(-half + 1.2, half - 1.2)
            let z = rng.float(-half + 1.2, half - 1.2)
            if abs(x) < 5 && abs(z) < 5 { continue }
            if abs(x) < 4 && abs(z - spawnZ) < 4 { continue }
            switch map.style {
            case .grove:
                let h = rng.float(0.25, 0.65)
                let cone = SCNCone(topRadius: 0.01, bottomRadius: CGFloat(rng.float(0.08, 0.18)), height: CGFloat(h))
                cone.radialSegmentCount = 5
                cone.materials = [material(UIColor(red: 0.16, green: 0.48 + CGFloat(rng.float(0, 0.16)), blue: 0.20, alpha: 1))]
                let n = SCNNode(geometry: cone)
                n.position = SCNVector3(x, h / 2, z)
                n.eulerAngles = SCNVector3(rng.float(-0.15, 0.15), rng.float(0, 6.28), rng.float(-0.15, 0.15))
                n.castsShadow = false
                worldRoot.addChildNode(n)
            case .frost:
                let r = rng.float(0.3, 0.9)
                let mound = SCNSphere(radius: CGFloat(r))
                mound.materials = [material(UIColor(red: 0.96, green: 0.98, blue: 1.0, alpha: 1), roughness: 0.65)]
                let n = SCNNode(geometry: mound)
                n.position = SCNVector3(x, r * 0.22, z)
                n.scale = SCNVector3(1.4, 0.35, 1.2)
                n.castsShadow = false
                worldRoot.addChildNode(n)
            case .canyon:
                let h = rng.float(0.3, 0.8)
                let bush = SCNCone(topRadius: 0.02, bottomRadius: CGFloat(rng.float(0.12, 0.24)), height: CGFloat(h))
                bush.radialSegmentCount = 6
                bush.materials = [material(UIColor(red: 0.38, green: 0.34, blue: 0.20, alpha: 1))]
                let n = SCNNode(geometry: bush)
                n.position = SCNVector3(x, h / 2, z)
                n.castsShadow = false
                worldRoot.addChildNode(n)
            case .neon:
                let h = rng.float(0.4, 1.6)
                let shard = SCNCylinder(radius: CGFloat(rng.float(0.04, 0.11)), height: CGFloat(h))
                shard.radialSegmentCount = 4
                let col = map.palette[Int(rng.int(0, map.palette.count - 1))]
                shard.materials = [material(col, roughness: 0.3, emissive: col)]
                let n = SCNNode(geometry: shard)
                n.position = SCNVector3(x, h / 2, z)
                n.eulerAngles = SCNVector3(rng.float(-0.3, 0.3), rng.float(0, 6.28), rng.float(-0.3, 0.3))
                n.castsShadow = false
                worldRoot.addChildNode(n)
            case .sky:
                let r = rng.float(0.35, 0.8)
                let flower = SCNSphere(radius: CGFloat(r * 0.55))
                let col = map.palette[Int(rng.int(0, map.palette.count - 1))]
                flower.materials = [material(col, roughness: 0.75)]
                let n = SCNNode(geometry: flower)
                n.position = SCNVector3(x, r * 0.3, z)
                n.scale = SCNVector3(1, 0.6, 1)
                n.castsShadow = false
                worldRoot.addChildNode(n)
            }
        }
        // Small rock clusters
        for _ in 0..<18 {
            let x = rng.float(-half * 0.9, half * 0.9)
            let z = rng.float(-half * 0.9, half * 0.9)
            if abs(x) < 7 && abs(z) < 7 { continue }
            if abs(x) < 4.5 && abs(z - spawnZ) < 4.5 { continue }
            let base = rng.float(0.35, 0.85)
            let rockMat = material(map.style == .frost ? UIColor(red: 0.62, green: 0.72, blue: 0.82, alpha: 1) : (map.style == .neon ? UIColor(red: 0.20, green: 0.18, blue: 0.28, alpha: 1) : map.ground.darker(0.62)), roughness: 0.95)
            for k in 0..<3 {
                let r = base * rng.float(0.5, 1.0)
                let rock = SCNSphere(radius: CGFloat(r))
                rock.segmentCount = 10
                rock.materials = [rockMat]
                let n = SCNNode(geometry: rock)
                n.position = SCNVector3(x + Float(k) * base * 0.8 - base * 0.5, r * 0.55, z + rng.float(-0.4, 0.4) * base)
                n.scale = SCNVector3(rng.float(0.9, 1.5), rng.float(0.55, 0.95), rng.float(0.9, 1.4))
                n.eulerAngles = SCNVector3(rng.float(-0.3, 0.3), rng.float(0, 6.28), rng.float(-0.3, 0.3))
                worldRoot.addChildNode(n)
            }
        }

        // Backdrop terrain beyond the walls
        let rimCount = 30
        for i in 0..<rimCount {
            let ang = Float(i) / Float(rimCount) * Float.pi * 2 + rng.float(-0.08, 0.08)
            let r = half + rng.float(3.0, 16.0)
            let x = cosf(ang) * r
            let z = sinf(ang) * r
            switch map.style {
            case .grove:
                let h = rng.float(5.0, 15.0)
                let hill = SCNSphere(radius: CGFloat(h * 0.6 + rng.float(2, 5)))
                hill.segmentCount = 14
                hill.materials = [material(UIColor(red: 0.18, green: 0.42 + CGFloat(rng.float(0, 0.12)), blue: 0.22, alpha: 1), roughness: 0.95)]
                let hn = SCNNode(geometry: hill)
                hn.position = SCNVector3(x, -h * 0.15 + 0.5, z)
                hn.scale = SCNVector3(1.0, 0.55, 1.0)
                worldRoot.addChildNode(hn)
                // giant background tree
                let trunk = SCNCylinder(radius: CGFloat(rng.float(0.5, 0.9)), height: CGFloat(h * 0.7))
                trunk.materials = [material(UIColor(red: 0.36, green: 0.24, blue: 0.14, alpha: 1))]
                let tn = SCNNode(geometry: trunk)
                tn.position = SCNVector3(x, h * 0.35, z)
                worldRoot.addChildNode(tn)
                for k in 0..<3 {
                    let leaf = SCNSphere(radius: CGFloat(rng.float(2.2, 3.8)))
                    leaf.segmentCount = 12
                    leaf.materials = [material(UIColor(red: 0.12 + CGFloat(k) * 0.02, green: 0.42 + CGFloat(k) * 0.04, blue: 0.18, alpha: 1))]
                    let ln = SCNNode(geometry: leaf)
                    ln.position = SCNVector3(x + Float(k - 1) * 1.7, h * 0.72 + Float(k) * 1.4, z + rng.float(-1.2, 1.2))
                    worldRoot.addChildNode(ln)
                }
            case .canyon:
                let h = rng.float(8.0, 22.0)
                let w = rng.float(7.0, 15.0)
                for t in 0..<4 {
                    let shrink = 1.0 - Float(t) * 0.12
                    let b = SCNBox(width: CGFloat(w * shrink), height: CGFloat(h / 4), length: CGFloat(w * shrink * 0.8), chamferRadius: 0.5)
                    b.materials = [material(UIColor(red: 0.52 + CGFloat(t) * 0.03, green: 0.24 + CGFloat(t) * 0.02, blue: 0.16, alpha: 1), roughness: 0.95)]
                    let n = SCNNode(geometry: b)
                    n.position = SCNVector3(x, h / 8 + Float(t) * h / 4, z)
                    worldRoot.addChildNode(n)
                }
            case .frost:
                let h = rng.float(12.0, 28.0)
                let w = rng.float(5.0, 11.0)
                let cone = SCNCone(topRadius: 0.4, bottomRadius: CGFloat(w), height: CGFloat(h))
                cone.radialSegmentCount = 16
                cone.materials = [material(UIColor(red: 0.30, green: 0.46, blue: 0.68, alpha: 1), roughness: 0.85)]
                let n = SCNNode(geometry: cone)
                n.position = SCNVector3(x, h / 2, z)
                worldRoot.addChildNode(n)
                let cap = SCNCone(topRadius: 0.25, bottomRadius: CGFloat(w * 0.42), height: CGFloat(h * 0.32))
                cap.radialSegmentCount = 16
                cap.materials = [material(UIColor(white: 0.94, alpha: 1), roughness: 0.65)]
                let cn = SCNNode(geometry: cap)
                cn.position = SCNVector3(x, h * 0.84, z)
                worldRoot.addChildNode(cn)
            case .neon:
                let h = rng.float(10.0, 26.0)
                let w = rng.float(1.6, 4.2)
                let b = SCNBox(width: CGFloat(w), height: CGFloat(h), length: CGFloat(w), chamferRadius: 0.2)
                let dark = material(UIColor(red: 0.08, green: 0.07, blue: 0.16, alpha: 1), roughness: 0.5)
                let glow = map.palette[i % map.palette.count]
                dark.emission.contents = glow.withAlphaComponent(0.22)
                b.materials = [dark]
                let n = SCNNode(geometry: b)
                n.position = SCNVector3(x, h / 2, z)
                worldRoot.addChildNode(n)
                let ring = SCNTorus(ringRadius: CGFloat(w * 2.2), pipeRadius: 0.09)
                ring.materials = [material(glow, roughness: 0.25, emissive: glow)]
                let rn = SCNNode(geometry: ring)
                rn.position = SCNVector3(x, h * 0.82, z)
                rn.eulerAngles = SCNVector3(1.1, ang, 0.3)
                rn.castsShadow = false
                worldRoot.addChildNode(rn)
            case .sky:
                let y = rng.float(4.0, 18.0)
                let w = rng.float(4.0, 9.0)
                let isl = SCNCylinder(radius: CGFloat(w), height: 0.9)
                isl.radialSegmentCount = 20
                isl.materials = [material(map.ground.lighter(1.08), roughness: 0.9)]
                let inode = SCNNode(geometry: isl)
                inode.position = SCNVector3(x, y, z)
                worldRoot.addChildNode(inode)
                let cone = SCNCone(topRadius: CGFloat(w), bottomRadius: 0.2, height: CGFloat(w * 1.4))
                cone.radialSegmentCount = 18
                cone.materials = [material(UIColor(red: 0.42, green: 0.38, blue: 0.42, alpha: 1), roughness: 0.95)]
                let cn = SCNNode(geometry: cone)
                cn.position = SCNVector3(x, y - 0.45 - Float(w) * 0.7, z)
                worldRoot.addChildNode(cn)
            }
        }
        // Sky clouds for every map (higher/fewer except sky)
        let cloudCount = map.style == .sky ? 22 : 10
        let cloudMat = material(UIColor(white: 1.0, alpha: map.style == .neon ? 0.12 : 0.78), roughness: 0.9)
        for _ in 0..<cloudCount {
            let ang = rng.float(0, Float.pi * 2)
            let r = half * rng.float(0.75, 1.45)
            let x = cosf(ang) * r, z = sinf(ang) * r
            let y = rng.float(16.0, 34.0)
            let base = rng.float(1.5, 4.0)
            for k in 0..<4 {
                let puff = SCNSphere(radius: CGFloat(base * rng.float(0.55, 1.0)))
                puff.segmentCount = 10
                puff.materials = [cloudMat]
                let pn = SCNNode(geometry: puff)
                pn.position = SCNVector3(x + Float(k) * base * 0.8 - base * 1.2, y + rng.float(-0.4, 0.4), z + rng.float(-1.2, 1.2))
                pn.scale = SCNVector3(1.5, 0.55, 1.1)
                pn.castsShadow = false
                worldRoot.addChildNode(pn)
            }
        }
    }

    private func buildScenery(map: MapDefinition, half: Float, spawnZ: Float, rng: inout SeededRNG) {
        switch map.style {
        case .grove:
            let treeCount = 26
            for i in 0..<treeCount {
                let ang = Float(i) / Float(treeCount) * Float.pi * 2 + rng.float(-0.2, 0.2)
                let r = half * rng.float(0.70, 0.94)
                let x = cosf(ang) * r, z = sinf(ang) * r
                if abs(x) < 5 && abs(z - spawnZ) < 5 { continue }
                let th = rng.float(3.8, 6.8)
                let trunkR = rng.float(0.22, 0.38)
                let trunk = SCNCylinder(radius: CGFloat(trunkR), height: CGFloat(th))
                trunk.radialSegmentCount = 12
                let trunkMat = material(UIColor(red: 0.38, green: 0.24, blue: 0.14, alpha: 1), roughness: 0.95)
                trunkMat.diffuse.contents = furTexture(UIColor(red: 0.38, green: 0.24, blue: 0.14, alpha: 1))
                trunkMat.diffuse.wrapS = .repeat
                trunkMat.diffuse.wrapT = .repeat
                trunk.materials = [trunkMat]
                let tn = SCNNode(geometry: trunk)
                tn.position = SCNVector3(x, th / 2, z)
                worldRoot.addChildNode(tn)
                // roots
                for k in 0..<3 {
                    let ra = Float(k) * 2.1 + ang
                    let root = SCNCone(topRadius: 0.02, bottomRadius: CGFloat(trunkR), height: CGFloat(trunkR * 3.0))
                    root.radialSegmentCount = 7
                    root.materials = [material(UIColor(red: 0.32, green: 0.20, blue: 0.12, alpha: 1))]
                    let rn = SCNNode(geometry: root)
                    rn.position = SCNVector3(x + cosf(ra) * trunkR * 1.3, trunkR * 0.4, z + sinf(ra) * trunkR * 1.3)
                    rn.eulerAngles = SCNVector3(0, -ra, Float.pi / 2 - 0.35)
                    worldRoot.addChildNode(rn)
                }
                // branches
                for k in 0..<2 {
                    let ba = rng.float(0, 6.28)
                    let branch = SCNCylinder(radius: CGFloat(trunkR * 0.45), height: CGFloat(rng.float(1.2, 2.0)))
                    branch.materials = [material(UIColor(red: 0.36, green: 0.23, blue: 0.13, alpha: 1))]
                    let bn = SCNNode(geometry: branch)
                    bn.position = SCNVector3(x + cosf(ba) * 0.5, th - 0.5 - Float(k) * 0.7, z + sinf(ba) * 0.5)
                    bn.eulerAngles = SCNVector3(cosf(ba) * 0.9, 0, sinf(ba) * 0.9)
                    worldRoot.addChildNode(bn)
                }
                // layered foliage clusters
                let baseLeaf = rng.float(1.3, 2.2)
                for k in 0..<5 {
                    let leaves = SCNSphere(radius: CGFloat(baseLeaf * rng.float(0.55, 0.95)))
                    leaves.segmentCount = 14
                    let g = 0.42 + CGFloat(rng.float(0, 0.18))
                    leaves.materials = [material(UIColor(red: 0.12 + CGFloat(k) * 0.015, green: g, blue: 0.16, alpha: 1), roughness: 0.9)]
                    let ln = SCNNode(geometry: leaves)
                    ln.position = SCNVector3(x + rng.float(-1.1, 1.1), th + 0.6 + Float(k) * 0.55, z + rng.float(-1.1, 1.1))
                    ln.scale = SCNVector3(1.0, 0.82, 1.0)
                    worldRoot.addChildNode(ln)
                }
            }
            for _ in 0..<24 {
                let x = rng.float(-half * 0.92, half * 0.92)
                let z = rng.float(-half * 0.92, half * 0.92)
                if abs(x) < 7 && abs(z) < 7 { continue }
                if abs(x) < 4 && abs(z - spawnZ) < 4 { continue }
                let r = CGFloat(rng.float(0.35, 0.95))
                let bush = SCNSphere(radius: r)
                bush.segmentCount = 12
                bush.materials = [material(UIColor(red: 0.14, green: 0.48, blue: 0.20, alpha: 1), roughness: 0.92)]
                let bn = SCNNode(geometry: bush)
                bn.position = SCNVector3(x, Float(r) * 0.55, z)
                bn.scale = SCNVector3(1.2, 0.7, 1.2)
                worldRoot.addChildNode(bn)
                if rng.int(0, 3) == 0 {
                    let berry = SCNSphere(radius: 0.09)
                    berry.materials = [material(UIColor(red: 0.92, green: 0.22, blue: 0.24, alpha: 1))]
                    let bn2 = SCNNode(geometry: berry)
                    bn2.position = SCNVector3(x + Float(r) * 0.5, Float(r) * 0.95, z - Float(r) * 0.2)
                    worldRoot.addChildNode(bn2)
                }
            }
        case .canyon:
            for i in 0..<11 {
                let ang = Float(i) / 11.0 * Float.pi * 2 + rng.float(-0.18, 0.18)
                let r = half * rng.float(0.74, 0.94)
                let x = cosf(ang) * r, z = sinf(ang) * r
                if abs(x) < 6 && abs(z - spawnZ) < 6 { continue }
                let h = rng.float(4.5, 10.5)
                let w = rng.float(3.8, 7.5)
                addPlatform(center: SCNVector3(x, h / 2, z), size: SCNVector3(w, h, w * 0.82),
                            color: UIColor(red: 0.64, green: 0.29, blue: 0.18, alpha: 1), shape: .mesa)
                if rng.int(0, 2) == 0 {
                    // rock arch / stone spire next to mesa
                    let sh = rng.float(2.5, 4.5)
                    let b = SCNCone(topRadius: 0.25, bottomRadius: 1.0, height: CGFloat(sh))
                    b.radialSegmentCount = 10
                    b.materials = [material(UIColor(red: 0.58, green: 0.26, blue: 0.18, alpha: 1), roughness: 0.94)]
                    let n = SCNNode(geometry: b)
                    n.position = SCNVector3(x + w * 0.8, sh / 2, z + rng.float(-1.5, 1.5))
                    worldRoot.addChildNode(n)
                }
            }
            for _ in 0..<22 {
                let x = rng.float(-half * 0.9, half * 0.9)
                let z = rng.float(-half * 0.9, half * 0.9)
                if abs(x) < 8 && abs(z) < 8 { continue }
                if abs(x) < 4.5 && abs(z - spawnZ) < 4.5 { continue }
                let h = rng.float(1.5, 3.6)
                let cactusMat = material(UIColor(red: 0.20, green: 0.46, blue: 0.24, alpha: 1), roughness: 0.9)
                let cactus = SCNCapsule(capRadius: 0.25, height: CGFloat(h))
                cactus.materials = [cactusMat]
                let cn = SCNNode(geometry: cactus)
                cn.position = SCNVector3(x, h / 2, z)
                worldRoot.addChildNode(cn)
                for side in [-1.0, 1.0] as [Float] {
                    let arm = SCNCapsule(capRadius: 0.14, height: CGFloat(h * 0.35))
                    arm.materials = [cactusMat]
                    let an = SCNNode(geometry: arm)
                    an.position = SCNVector3(x + side * 0.35, h * 0.55, z)
                    an.eulerAngles = SCNVector3(0, 0, side * 0.9)
                    worldRoot.addChildNode(an)
                }
            }
        case .frost:
            for i in 0..<24 {
                let ang = Float(i) / 24.0 * Float.pi * 2 + rng.float(-0.2, 0.2)
                let r = half * rng.float(0.70, 0.94)
                let x = cosf(ang) * r, z = sinf(ang) * r
                if abs(x) < 5 && abs(z - spawnZ) < 5 { continue }
                let th = rng.float(3.4, 5.8)
                let trunk = SCNCylinder(radius: 0.18, height: CGFloat(th))
                trunk.materials = [material(UIColor(red: 0.40, green: 0.26, blue: 0.17, alpha: 1))]
                let tn = SCNNode(geometry: trunk)
                tn.position = SCNVector3(x, th / 2, z)
                worldRoot.addChildNode(tn)
                for tier in 0..<4 {
                    let rr = CGFloat(1.7 - Float(tier) * 0.32)
                    let cone = SCNCone(topRadius: 0.05, bottomRadius: rr, height: 1.5)
                    cone.radialSegmentCount = 12
                    cone.materials = [material(UIColor(red: 0.11, green: 0.38, blue: 0.26, alpha: 1), roughness: 0.9)]
                    let cn = SCNNode(geometry: cone)
                    cn.position = SCNVector3(x, th - 1.3 + Float(tier) * 0.9, z)
                    worldRoot.addChildNode(cn)
                    let snow = SCNCone(topRadius: 0.04, bottomRadius: rr * 0.78, height: 0.55)
                    snow.radialSegmentCount = 12
                    snow.materials = [material(UIColor(red: 0.95, green: 0.98, blue: 1.0, alpha: 1), roughness: 0.7)]
                    let sn = SCNNode(geometry: snow)
                    sn.position = SCNVector3(x, th - 0.78 + Float(tier) * 0.9, z)
                    worldRoot.addChildNode(sn)
                }
            }
            for i in 0..<16 {
                let ang = Float(i) / 16.0 * Float.pi * 2 + 0.3
                let r = half * rng.float(0.55, 0.88)
                let x = cosf(ang) * r, z = sinf(ang) * r
                if abs(x) < 5 && abs(z - spawnZ) < 5 { continue }
                let h = rng.float(2.5, 7.0)
                let crystal = SCNCone(topRadius: 0.10, bottomRadius: 0.85, height: CGFloat(h))
                crystal.radialSegmentCount = 6
                let cm = material(UIColor(red: 0.66, green: 0.88, blue: 1.0, alpha: 1), roughness: 0.12, emissive: UIColor(red: 0.12, green: 0.24, blue: 0.38, alpha: 1))
                cm.transparency = 0.88
                crystal.materials = [cm]
                let cn = SCNNode(geometry: crystal)
                cn.position = SCNVector3(x, h / 2, z)
                cn.eulerAngles = SCNVector3(rng.float(-0.25, 0.25), rng.float(0, 6.28), rng.float(-0.25, 0.25))
                worldRoot.addChildNode(cn)
            }
        case .neon:
            for i in 0..<18 {
                let ang = Float(i) / 18.0 * Float.pi * 2 + rng.float(-0.1, 0.1)
                let r = half * rng.float(0.62, 0.95)
                let x = cosf(ang) * r, z = sinf(ang) * r
                if abs(x) < 6 && abs(z) < 6 { continue }
                if abs(x) < 4 && abs(z - spawnZ) < 5 { continue }
                let h = rng.float(3.0, 11.0)
                let col = map.palette[(i + 1) % map.palette.count]
                let pillar = SCNCylinder(radius: CGFloat(rng.float(0.28, 0.65)), height: CGFloat(h))
                pillar.radialSegmentCount = 16
                pillar.materials = [material(UIColor(red: 0.09, green: 0.08, blue: 0.16, alpha: 1), roughness: 0.4, emissive: col)]
                let pn = SCNNode(geometry: pillar)
                pn.position = SCNVector3(x, h / 2, z)
                worldRoot.addChildNode(pn)
                for k in 1...3 {
                    let ring = SCNTorus(ringRadius: CGFloat(rng.float(0.7, 1.5)), pipeRadius: 0.07)
                    ring.materials = [material(col, roughness: 0.25, emissive: col)]
                    let rn = SCNNode(geometry: ring)
                    rn.position = SCNVector3(x, h * Float(k) / 4.0, z)
                    rn.eulerAngles = SCNVector3(1.1, Float(i + k), 0.2)
                    rn.castsShadow = false
                    worldRoot.addChildNode(rn)
                }
            }
            for i in 0..<18 {
                let a = Float(i) * 1.7
                let r = half * rng.float(0.35, 0.8)
                let x = cosf(a) * r, z = sinf(a) * r
                let y = rng.float(4.5, 12.0)
                let s = rng.float(0.45, 1.0)
                let col = map.palette[i % map.palette.count]
                let cube = SCNBox(width: CGFloat(s), height: CGFloat(s), length: CGFloat(s), chamferRadius: 0.14)
                cube.materials = [material(col, roughness: 0.25, emissive: col)]
                let cn = SCNNode(geometry: cube)
                cn.position = SCNVector3(x, y, z)
                cn.eulerAngles = SCNVector3(a, a * 0.7, a * 0.3)
                cn.runAction(SCNAction.repeatForever(SCNAction.rotateBy(x: 0.4, y: 0.7, z: 0.2, duration: 5)))
                cn.castsShadow = false
                worldRoot.addChildNode(cn)
            }
            // Giant glowing arches
            for i in 0..<4 {
                let a = Float(i) / 4.0 * Float.pi * 2 + 0.4
                let r = half * 0.72
                let x = cosf(a) * r, z = sinf(a) * r
                let arch = SCNTorus(ringRadius: CGFloat(half * 0.36), pipeRadius: 0.22)
                arch.materials = [material(map.palette[i % map.palette.count], roughness: 0.25, emissive: map.palette[i % map.palette.count])]
                let an = SCNNode(geometry: arch)
                an.position = SCNVector3(x, 8.0, z)
                an.eulerAngles = SCNVector3(0.0, a + Float.pi / 2, 0.0)
                an.castsShadow = false
                worldRoot.addChildNode(an)
            }
        case .sky:
            for i in 0..<16 {
                let a = Float(i) / 16.0 * Float.pi * 2 + rng.float(-0.18, 0.18)
                let r = half * rng.float(0.72, 1.05)
                let x = cosf(a) * r, z = sinf(a) * r
                let y = rng.float(2.0, 14.0)
                let w = rng.float(2.2, 5.5)
                addBox(center: SCNVector3(x, y, z), size: SCNVector3(w, 0.8, w * 0.8),
                       color: map.ground.lighter(1.12), climbable: false, support: false)
                let cone = SCNCone(topRadius: CGFloat(w * 0.5), bottomRadius: 0.15, height: CGFloat(w * 1.6))
                cone.radialSegmentCount = 14
                cone.materials = [material(UIColor(red: 0.46, green: 0.42, blue: 0.46, alpha: 1), roughness: 0.95)]
                let cn = SCNNode(geometry: cone)
                cn.position = SCNVector3(x, y - 0.4 - Float(w) * 0.8, z)
                worldRoot.addChildNode(cn)
            }
            for _ in 0..<24 {
                let a = rng.float(0, Float.pi * 2)
                let r = half * rng.float(0.55, 1.15)
                let x = cosf(a) * r, z = sinf(a) * r
                let y = rng.float(8.0, 20.0)
                let w = rng.float(2.0, 4.0)
                let rock = SCNSphere(radius: CGFloat(w))
                rock.segmentCount = 14
                rock.materials = [material(UIColor(red: 0.50, green: 0.46, blue: 0.48, alpha: 1), roughness: 0.95)]
                let rn = SCNNode(geometry: rock)
                rn.position = SCNVector3(x, y, z)
                rn.scale = SCNVector3(1.2, 0.75, 1.0)
                worldRoot.addChildNode(rn)
            }
        }
    }

    private func buildLights(map: MapDefinition) {
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.color = UIColor(white: map.style == .neon ? 0.42 : 0.64, alpha: 1)
        ambient.intensity = map.style == .neon ? 560 : 760
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        worldRoot.addChildNode(ambientNode)

        let sun = SCNLight()
        sun.type = .directional
        switch map.style {
        case .neon: sun.color = UIColor(red: 0.78, green: 0.62, blue: 1.0, alpha: 1)
        case .frost: sun.color = UIColor(red: 0.92, green: 0.96, blue: 1.0, alpha: 1)
        case .canyon: sun.color = UIColor(red: 1.0, green: 0.82, blue: 0.62, alpha: 1)
        default: sun.color = UIColor(red: 1.0, green: 0.96, blue: 0.88, alpha: 1)
        }
        sun.intensity = map.style == .neon ? 880 : 1250
        sun.castsShadow = true
        sun.shadowMode = .deferred
        sun.shadowSampleCount = 8
        sun.shadowRadius = 5
        sun.shadowMapSize = CGSize(width: 2048, height: 2048)
        sun.automaticallyAdjustsShadowProjection = true
        sun.maximumShadowDistance = CGFloat(map.arenaHalf * 2.6)
        sun.shadowColor = UIColor(white: 0, alpha: 0.48)
        let sunNode = SCNNode()
        sunNode.light = sun
        sunNode.eulerAngles = SCNVector3(-Float.pi / 3, Float.pi / 5, 0)
        worldRoot.addChildNode(sunNode)

        // Rim fill light for depth
        let fill = SCNLight()
        fill.type = .directional
        fill.color = map.style == .neon ? UIColor(red: 0.20, green: 0.78, blue: 0.95, alpha: 1) : map.skyBottom
        fill.intensity = 380
        fill.castsShadow = false
        let fillNode = SCNNode()
        fillNode.light = fill
        fillNode.eulerAngles = SCNVector3(-0.25, -Float.pi * 0.75, 0)
        worldRoot.addChildNode(fillNode)
    }

    // MARK: - Gorilla models

    private func makeGorillaRig(color: UIColor) -> GorillaRig {
        let rig = GorillaRig()
        let fur = furMaterial(color)
        let furDark = furMaterial(color.withAlphaComponent(1).darker(0.62))
        let skin = material(UIColor(red: 0.76, green: 0.62, blue: 0.52, alpha: 1), roughness: 0.9)
        let skinDark = material(UIColor(red: 0.22, green: 0.16, blue: 0.14, alpha: 1), roughness: 0.85)
        let white = material(UIColor(white: 0.96, alpha: 1), roughness: 0.35)
        let iris = material(UIColor(red: 0.62, green: 0.36, blue: 0.12, alpha: 1), roughness: 0.35)
        let black = material(UIColor(red: 0.04, green: 0.04, blue: 0.04, alpha: 1), roughness: 0.3)

        // Torso: broad chest + narrower waist
        let chestGeo = SCNSphere(radius: 0.46)
        chestGeo.segmentCount = 18
        chestGeo.materials = [fur]
        rig.body.geometry = chestGeo
        rig.body.position = SCNVector3(0, 1.05, 0)
        rig.body.scale = SCNVector3(1.18, 0.98, 0.96)
        rig.root.addChildNode(rig.body)

        let bellyGeo = SCNSphere(radius: 0.30)
        bellyGeo.materials = [furDark]
        let belly = SCNNode(geometry: bellyGeo)
        belly.position = SCNVector3(0, 0.68, -0.07)
        belly.scale = SCNVector3(1.0, 1.05, 0.95)
        rig.root.addChildNode(belly)

        let chestPatchGeo = SCNSphere(radius: 0.26)
        chestPatchGeo.materials = [skin]
        let chestPatch = SCNNode(geometry: chestPatchGeo)
        chestPatch.position = SCNVector3(0, 1.02, -0.31)
        chestPatch.scale = SCNVector3(1.05, 1.18, 0.28)
        rig.root.addChildNode(chestPatch)

        // Head
        let headGeo = SCNSphere(radius: 0.32)
        headGeo.segmentCount = 20
        headGeo.materials = [fur]
        rig.head.geometry = headGeo
        rig.head.position = SCNVector3(0, 1.60, 0)
        rig.head.scale = SCNVector3(1.06, 1.0, 0.98)
        rig.root.addChildNode(rig.head)

        // Sagittal crest / tuft
        let crestGeo = SCNSphere(radius: 0.16)
        crestGeo.materials = [furDark]
        let crest = SCNNode(geometry: crestGeo)
        crest.position = SCNVector3(0, 0.26, 0.02)
        crest.scale = SCNVector3(0.75, 1.1, 1.3)
        rig.head.addChildNode(crest)

        // Brow ridge
        let browGeo = SCNBox(width: 0.52, height: 0.13, length: 0.24, chamferRadius: 0.06)
        browGeo.materials = [furDark]
        let brow = SCNNode(geometry: browGeo)
        brow.position = SCNVector3(0, 0.13, -0.20)
        brow.eulerAngles = SCNVector3(-0.15, 0, 0)
        rig.head.addChildNode(brow)

        // Muzzle
        let muzzleGeo = SCNSphere(radius: 0.22)
        muzzleGeo.segmentCount = 16
        muzzleGeo.materials = [skin]
        let muzzle = SCNNode(geometry: muzzleGeo)
        muzzle.position = SCNVector3(0, -0.10, -0.24)
        muzzle.scale = SCNVector3(1.25, 0.82, 0.72)
        rig.head.addChildNode(muzzle)

        // Nose / nostrils
        let noseGeo = SCNSphere(radius: 0.09)
        noseGeo.materials = [skinDark]
        let nose = SCNNode(geometry: noseGeo)
        nose.position = SCNVector3(0, -0.05, -0.40)
        nose.scale = SCNVector3(1.55, 0.72, 0.75)
        rig.head.addChildNode(nose)
        for side in [-1.0, 1.0] as [Float] {
            let nostril = SCNNode(geometry: SCNSphere(radius: 0.033))
            nostril.geometry?.materials = [black]
            nostril.position = SCNVector3(0.055 * side, -0.05, -0.455)
            nostril.scale = SCNVector3(1.0, 0.8, 0.5)
            rig.head.addChildNode(nostril)
        }

        // Mouth line
        let mouthGeo = SCNCapsule(capRadius: 0.022, height: 0.30)
        mouthGeo.materials = [skinDark]
        rig.mouth.geometry = mouthGeo
        rig.mouth.position = SCNVector3(0, -0.20, -0.40)
        rig.mouth.eulerAngles = SCNVector3(0, 0, Float.pi / 2)
        rig.mouth.scale = SCNVector3(1, 1, 0.65)
        rig.head.addChildNode(rig.mouth)

        // Eyes under the brow
        for side in [-1.0, 1.0] as [Float] {
            let eyeSocket = SCNNode(geometry: SCNSphere(radius: 0.105))
            eyeSocket.geometry?.materials = [furDark]
            eyeSocket.position = SCNVector3(0.13 * side, 0.06, -0.235)
            eyeSocket.scale = SCNVector3(1.0, 0.9, 0.7)
            rig.head.addChildNode(eyeSocket)

            let eyeWhite = SCNNode(geometry: SCNSphere(radius: 0.088))
            eyeWhite.geometry?.materials = [white]
            eyeWhite.position = SCNVector3(0.13 * side, 0.065, -0.275)
            eyeWhite.scale = SCNVector3(1.0, 0.84, 0.55)
            rig.head.addChildNode(eyeWhite)

            let irisNode = SCNNode(geometry: SCNSphere(radius: 0.053))
            irisNode.geometry?.materials = [iris]
            irisNode.position = SCNVector3(0.13 * side, 0.065, -0.315)
            irisNode.scale = SCNVector3(1.0, 0.9, 0.45)
            rig.head.addChildNode(irisNode)

            let pupilNode = SCNNode(geometry: SCNSphere(radius: 0.032))
            pupilNode.geometry?.materials = [black]
            pupilNode.position = SCNVector3(0.13 * side, 0.065, -0.335)
            pupilNode.scale = SCNVector3(1.0, 0.92, 0.4)
            rig.head.addChildNode(pupilNode)

            // Ears
            let ear = SCNNode(geometry: SCNSphere(radius: 0.105))
            ear.geometry?.materials = [fur]
            ear.position = SCNVector3(0.33 * side, 0.03, 0.0)
            ear.scale = SCNVector3(0.55, 1.0, 0.85)
            rig.head.addChildNode(ear)
            let earInner = SCNNode(geometry: SCNSphere(radius: 0.062))
            earInner.geometry?.materials = [skinDark]
            earInner.position = SCNVector3(0.37 * side, 0.03, -0.02)
            earInner.scale = SCNVector3(0.4, 0.9, 0.75)
            rig.head.addChildNode(earInner)
        }

        // Shoulders
        let shoulderGeo = SCNSphere(radius: 0.29)
        shoulderGeo.materials = [fur]
        for side in [-1.0, 1.0] as [Float] {
            let shoulder = SCNNode(geometry: shoulderGeo)
            shoulder.position = SCNVector3(0.50 * side, 1.30, 0)
            shoulder.scale = SCNVector3(1.0, 0.9, 0.95)
            rig.root.addChildNode(shoulder)
        }

        rig.root.addChildNode(rig.leftArm)
        rig.root.addChildNode(rig.rightArm)
        rig.root.addChildNode(rig.leftLeg)
        rig.root.addChildNode(rig.rightLeg)

        // Arms: long upper arm + forearm + big fist (pivot at shoulder)
        for side in [-1.0, 1.0] as [Float] {
            let armRoot = SCNNode()
            armRoot.position = SCNVector3(0.55 * side, 1.30, 0)

            let upperGeo = SCNCapsule(capRadius: 0.145, height: 0.68)
            upperGeo.materials = [fur]
            let upper = SCNNode(geometry: upperGeo)
            upper.position = SCNVector3(0.06 * side, -0.30, 0)
            armRoot.addChildNode(upper)

            let forearmGeo = SCNCapsule(capRadius: 0.155, height: 0.72)
            forearmGeo.materials = [fur]
            let forearm = SCNNode(geometry: forearmGeo)
            forearm.position = SCNVector3(0.12 * side, -0.86, -0.08)
            forearm.eulerAngles = SCNVector3(-0.22, 0, 0.06 * side)
            armRoot.addChildNode(forearm)

            let fistGeo = SCNSphere(radius: 0.215)
            fistGeo.segmentCount = 16
            fistGeo.materials = [furDark]
            let fist = SCNNode(geometry: fistGeo)
            fist.position = SCNVector3(0.16 * side, -1.26, -0.20)
            fist.scale = SCNVector3(1.0, 0.92, 1.15)
            armRoot.addChildNode(fist)

            // Knuckle bumps and thumb
            for k in -1...1 {
                let knuckle = SCNNode(geometry: SCNSphere(radius: 0.075))
                knuckle.geometry?.materials = [skinDark]
                knuckle.position = SCNVector3(0.16 * side + Float(k) * 0.095, -1.33, -0.36)
                knuckle.scale = SCNVector3(1.0, 0.75, 0.75)
                armRoot.addChildNode(knuckle)
            }
            let thumb = SCNNode(geometry: SCNSphere(radius: 0.095))
            thumb.geometry?.materials = [furDark]
            thumb.position = SCNVector3(0.16 * side - 0.17 * side, -1.17, -0.28)
            thumb.scale = SCNVector3(0.9, 1.25, 0.85)
            armRoot.addChildNode(thumb)

            if side < 0 { rig.leftArm.addChildNode(armRoot) } else { rig.rightArm.addChildNode(armRoot) }
        }

        // Short legs
        for side in [-1.0, 1.0] as [Float] {
            let legGeo = SCNCapsule(capRadius: 0.14, height: 0.52)
            legGeo.materials = [furDark]
            let leg = SCNNode(geometry: legGeo)
            leg.position = SCNVector3(0.21 * side, 0.30, 0.0)
            let footGeo = SCNBox(width: 0.28, height: 0.14, length: 0.38, chamferRadius: 0.06)
            footGeo.materials = [skinDark]
            let foot = SCNNode(geometry: footGeo)
            foot.position = SCNVector3(0.21 * side, 0.07, -0.08)
            let legRoot = (side < 0) ? rig.leftLeg : rig.rightLeg
            legRoot.addChildNode(leg)
            legRoot.addChildNode(foot)
        }

        // Fur tufts break up the silhouette (crest, shoulders, forearms)
        let tuftGeo = SCNCone(topRadius: 0.008, bottomRadius: 0.075, height: 0.24)
        tuftGeo.radialSegmentCount = 6
        tuftGeo.materials = [furDark]
        let crestTufts: [(Float, Float, Float, Float, Float)] = [
            (0.0, 0.30, 0.05, -0.35, 0.0), (-0.13, 0.27, 0.02, -0.30, -0.35),
            (0.13, 0.27, 0.02, -0.30, 0.35), (-0.07, 0.29, 0.17, 0.20, -0.15),
            (0.07, 0.29, 0.17, 0.20, 0.15)
        ]
        for (tx, ty, tz, rx, rz) in crestTufts {
            let t = SCNNode(geometry: tuftGeo)
            t.position = SCNVector3(tx, ty, tz)
            t.eulerAngles = SCNVector3(rx, 0, rz)
            rig.head.addChildNode(t)
        }
        for side in [-1.0, 1.0] as [Float] {
            let shoulderTuft = SCNNode(geometry: tuftGeo)
            shoulderTuft.position = SCNVector3(0.54 * side, 1.55, 0.08)
            shoulderTuft.eulerAngles = SCNVector3(-0.25, 0, 0.55 * side)
            shoulderTuft.scale = SCNVector3(1.15, 1.15, 1.15)
            rig.root.addChildNode(shoulderTuft)
            let armRoot = (side < 0) ? rig.leftArm : rig.rightArm
            let armTuft = SCNNode(geometry: tuftGeo)
            armTuft.position = SCNVector3(0.18 * side, -0.92, -0.14)
            armTuft.eulerAngles = SCNVector3(-0.7, 0, 0.25 * side)
            armTuft.scale = SCNVector3(1.1, 1.3, 1.1)
            armRoot.addChildNode(armTuft)
        }

        // IT marker: glowing red ring/cone above the head, hidden unless IT
        let markerRing = SCNTorus(ringRadius: 0.32, pipeRadius: 0.055)
        markerRing.materials = [material(UIColor(red: 1.0, green: 0.16, blue: 0.12, alpha: 1), roughness: 0.25, emissive: UIColor(red: 0.85, green: 0.08, blue: 0.04, alpha: 1))]
        rig.itMarker.geometry = markerRing
        rig.itMarker.position = SCNVector3(0, 2.35, 0)
        rig.itMarker.eulerAngles = SCNVector3(0.0, 0, 0)
        rig.itMarker.isHidden = true
        rig.itMarker.runAction(SCNAction.repeatForever(SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 2.2)))
        rig.root.addChildNode(rig.itMarker)

        rig.leftArm.position = SCNVector3(0, 0, 0)
        rig.rightArm.position = SCNVector3(0, 0, 0)
        rig.root.name = "gorilla"
        return rig
    }

    private func animateGorilla(_ rig: GorillaRig, moving: Bool, time: TimeInterval, phase: Float) {
        let t = Float(time)
        let swing: Float = moving ? 0.55 : 0.08
        rig.leftArm.eulerAngles.x = sinf(t * 8.5 + phase) * swing
        rig.rightArm.eulerAngles.x = -sinf(t * 8.5 + phase) * swing
        rig.leftArm.eulerAngles.z = 0.08 + sinf(t * 4.0 + phase) * 0.03
        rig.rightArm.eulerAngles.z = -0.08 - sinf(t * 4.0 + phase) * 0.03
        rig.body.position.y = 1.05 + (moving ? abs(sinf(t * 8.5 + phase)) * 0.045 : sinf(t * 1.8 + phase) * 0.015)
        rig.head.position.y = 1.60 + (moving ? abs(sinf(t * 8.5 + phase)) * 0.05 : sinf(t * 1.8 + phase) * 0.02)
        rig.head.eulerAngles.y = sinf(t * 0.9 + phase) * 0.10
    }

    // MARK: - Camera and first-person hands

    private func buildCameraAndHands() {
        let camera = SCNCamera()
        camera.fieldOfView = 96
        camera.zNear = 0.03
        camera.zFar = 160
        camera.wantsHDR = true
        camera.bloomIntensity = 0.12
        camera.bloomThreshold = 0.85
        camera.bloomBlurRadius = 10
        cameraNode.camera = camera
        cameraNode.position = playerPos
        scene.rootNode.addChildNode(cameraNode)

        handMaterial = furMaterial(furColor)
        armMaterial = furMaterial(furColor)

        handsNode.position = SCNVector3(0, 0, 0)
        cameraNode.addChildNode(handsNode)

        buildFirstPersonHand(root: leftHandRoot, side: -1)
        buildFirstPersonHand(root: rightHandRoot, side: 1)
        handsNode.addChildNode(leftHandRoot)
        handsNode.addChildNode(rightHandRoot)
        leftHandRoot.position = SCNVector3(-0.30, -0.26, -0.55)
        rightHandRoot.position = SCNVector3(0.30, -0.26, -0.55)
    }

    private func buildFirstPersonHand(root: SCNNode, side: Float) {
        let armGeo = SCNCapsule(capRadius: 0.105, height: 0.62)
        armGeo.materials = [armMaterial]
        let arm = SCNNode(geometry: armGeo)
        arm.position = SCNVector3(0.10 * side, -0.17, 0.30)
        arm.eulerAngles = SCNVector3(1.05, 0, 0.18 * side)
        root.addChildNode(arm)

        let wristGeo = SCNCapsule(capRadius: 0.12, height: 0.20)
        wristGeo.materials = [handMaterial]
        let wrist = SCNNode(geometry: wristGeo)
        wrist.position = SCNVector3(0.02 * side, -0.06, 0.10)
        wrist.eulerAngles = SCNVector3(1.15, 0, 0)
        root.addChildNode(wrist)

        let fistGeo = SCNSphere(radius: 0.155)
        fistGeo.segmentCount = 18
        fistGeo.materials = [handMaterial]
        let fist = SCNNode(geometry: fistGeo)
        fist.position = SCNVector3(-0.01 * side, 0.02, -0.04)
        fist.scale = SCNVector3(1.0, 0.92, 1.12)
        root.addChildNode(fist)

        let skin = material(UIColor(red: 0.26, green: 0.19, blue: 0.16, alpha: 1), roughness: 0.85)
        for i in 0..<4 {
            let fx = (-0.095 + Float(i) * 0.063) * (side < 0 ? -1 : 1)
            let finger = SCNCapsule(capRadius: 0.042, height: 0.16)
            finger.materials = [handMaterial]
            let fn = SCNNode(geometry: finger)
            fn.position = SCNVector3(fx, 0.085, -0.13)
            fn.eulerAngles = SCNVector3(0.9, 0, 0)
            root.addChildNode(fn)
            let knuckle = SCNNode(geometry: SCNSphere(radius: 0.048))
            knuckle.geometry?.materials = [skin]
            knuckle.position = SCNVector3(fx, 0.075, -0.065)
            root.addChildNode(knuckle)
        }
        let thumbGeo = SCNCapsule(capRadius: 0.052, height: 0.18)
        thumbGeo.materials = [handMaterial]
        let thumb = SCNNode(geometry: thumbGeo)
        thumb.position = SCNVector3(0.13 * side, -0.02, -0.05)
        thumb.eulerAngles = SCNVector3(0.55, 0, 0.8 * side)
        root.addChildNode(thumb)
    }

    // MARK: - Bots

    private func buildBots() {
        let botColors: [UIColor] = [
            UIColor(red: 0.50, green: 0.30, blue: 0.17, alpha: 1),
            UIColor(red: 0.22, green: 0.21, blue: 0.23, alpha: 1),
            UIColor(red: 0.68, green: 0.68, blue: 0.66, alpha: 1),
            UIColor(red: 0.38, green: 0.21, blue: 0.14, alpha: 1),
            UIColor(red: 0.56, green: 0.40, blue: 0.28, alpha: 1),
            UIColor(red: 0.30, green: 0.29, blue: 0.34, alpha: 1)
        ]
        let names = ["Bongo", "Mango", "Pebble", "Moss", "Coco", "Rocky"]
        for i in 0..<6 {
            let rig = makeGorillaRig(color: botColors[i])
            botsRoot.addChildNode(rig.root)
            bots.append(Bot(root: rig.root, rig: rig, pos: SCNVector3(0, 0, 0), isIt: false,
                            wanderTarget: SCNVector3(0, 0, 0), speed: 3.8, name: names[i], phase: Float(i) * 1.7))
        }
    }

    private func botSpawns() -> [SCNVector3] {
        let half = arenaHalf
        return [
            SCNVector3(-half * 0.36, 0, -half * 0.30),
            SCNVector3(half * 0.38, 0, -half * 0.34),
            SCNVector3(-half * 0.42, 0, half * 0.22),
            SCNVector3(half * 0.42, 0, half * 0.20),
            SCNVector3(-half * 0.16, 0, -half * 0.46),
            SCNVector3(half * 0.18, 0, -half * 0.48)
        ]
    }

    // MARK: - Round control

    func resetRound() {
        let half = arenaHalf
        let spawnZ = half - 4.5
        lock.lock()
        playerPos = SCNVector3(0, eyeHeight, spawnZ)
        vx = 0; vy = 0; vz = 0
        yaw = 0; pitch = 0
        grounded = true
        tags = 0
        gameTime = 90
        tagCooldown = 1.0
        gameOver = false
        message = multiplayerActive ? "Find the IT gorilla!" : "Tag the IT gorilla!"
        input = Input()
        playerIsIt = multiplayerActive ? multiplayerHost : false
        coyoteTimer = 0
        jumpBuffer = 0
        cameraRoll = 0
        cameraBob = 0
        currentFOV = 96
        ghostMessageCooldown = 0
        banTimer = 0
        banSource = ""
        wasBanned = false
        ghostTeleportTimer = 0
        ghostAltName = false
        lock.unlock()

        let starts = botSpawns()
        for i in bots.indices {
            bots[i].pos = starts[i % starts.count]
            bots[i].isIt = false
            bots[i].wanderTarget = starts[i % starts.count]
            bots[i].root.position = bots[i].pos
            bots[i].root.eulerAngles = SCNVector3(0, 0, 0)
            bots[i].rig.itMarker.isHidden = true
            bots[i].rig.root.isHidden = multiplayerActive
        }
        if !multiplayerActive {
            let itIndex = Int.random(in: 0..<bots.count)
            bots[itIndex].isIt = true
            bots[itIndex].rig.itMarker.isHidden = false
        }
        lock.lock()
        pendingPackets.removeAll()
        lock.unlock()
        clearRemotePlayers()
        resetGhostForRound()
        applyCamera()
        publishHUD(force: true, gripping: false)
    }

    func restart() {
        resetRound()
        start()
    }

    func start() {
        lock.lock()
        running = true
        lastTime = 0
        lock.unlock()
    }

    func stop() {
        lock.lock()
        running = false
        lock.unlock()
        activeGhostAudio = ""
        SoundSynth.shared.stop()
    }

    private func clearRemotePlayers() {
        for (_, rp) in remotePlayers { rp.root.removeFromParentNode() }
        remotePlayers.removeAll()
    }

    // MARK: - Multiplayer wiring

    func beginMultiplayer(manager: MultiplayerManager, isHost: Bool, code: String) {
        multiplayer = manager
        multiplayerActive = true
        multiplayerHost = isHost
        onlineCode = code
        manager.onPacket = { [weak self] packet in
            self?.enqueuePacket(packet)
        }
        manager.onPeerDisconnected = { [weak self] peerID in
            self?.enqueuePacket(["type": "leave", "id": peerID])
        }
        configureGhost(for: code)
        resetRound()
        if let ghost = activeGhost {
            message = "\(ghost.name) haunts \(ghost.area)..."
            publishHUD(force: true, gripping: false)
        }
    }

    func endMultiplayer() {
        multiplayer?.onPacket = nil
        multiplayer?.onPeerDisconnected = nil
        multiplayer = nil
        multiplayerActive = false
        multiplayerHost = false
        onlineCode = ""
        clearGhost()
        clearRemotePlayers()
        resetRound()
    }

    // MARK: - Ghost encounters

    private func clearGhost() {
        SoundSynth.shared.stop()
        activeGhostAudio = ""
        activeGhost = nil
        ghostRig = nil
        ghostVisible = false
        ghostWaypoints = []
        ghostIndex = 0
        ghostStareTime = 0
        ghostTeleportTimer = 0
        ghostAltName = false
        for child in ghostRoot.childNodes { child.removeFromParentNode() }
    }

    private func configureGhost(for code: String) {
        guard let encounter = GhostCatalog.encounter(for: code) else {
            clearGhost()
            return
        }
        if let idx = MapCatalog.maps.firstIndex(where: { $0.id == encounter.mapID }), idx != selectedMapIndex {
            selectedMapIndex = idx
            buildWorld(MapCatalog.maps[idx])
        }
        clearGhost()
        activeGhost = encounter
        let rig = makeGhostRig(kind: encounter.kind)
        ghostRig = rig
        ghostRoot.addChildNode(rig.root)
        let half = arenaHalf
        let bz = -half * 0.43
        let pts: [SCNVector3]
        switch encounter.kind {
        case .pbbv:
            pts = [
                SCNVector3(-10.2, 3.05, bz), SCNVector3(-5, 3.05, bz), SCNVector3(0, 3.05, bz),
                SCNVector3(5, 3.05, bz), SCNVector3(10.2, 3.05, bz),
                SCNVector3(5, 3.05, bz), SCNVector3(0, 3.05, bz), SCNVector3(-5, 3.05, bz)
            ]
        case .daisy09:
            pts = [
                SCNVector3(-half * 0.64, 0, -half * 0.28),
                SCNVector3(-half * 0.68, 0, 0),
                SCNVector3(-half * 0.62, 0, half * 0.26),
                SCNVector3(-half * 0.52, 0, half * 0.40)
            ]
        case .run:
            pts = [
                SCNVector3(-half * 0.3, 0, -half * 0.2), SCNVector3(half * 0.3, 0, -half * 0.15),
                SCNVector3(half * 0.25, 0, half * 0.3), SCNVector3(-half * 0.2, 0, half * 0.25)
            ]
        case .happymonkey:
            pts = [
                SCNVector3(-half * 0.55, 0, -half * 0.45), SCNVector3(half * 0.55, 0, -half * 0.42),
                SCNVector3(half * 0.6, 0, half * 0.35), SCNVector3(-half * 0.58, 0, half * 0.32)
            ]
        case .questionbot:
            pts = [SCNVector3(half * 0.20, 0.0, -half * 0.18)]
        case .seven77:
            pts = [
                SCNVector3(-half * 0.35, 0, -half * 0.3), SCNVector3(half * 0.35, 0, -half * 0.3),
                SCNVector3(half * 0.35, 0, half * 0.3), SCNVector3(-half * 0.35, 0, half * 0.3)
            ]
        case .one:
            pts = [
                SCNVector3(-half * 0.5, 0, half * 0.1), SCNVector3(half * 0.5, 0, -half * 0.1),
                SCNVector3(-half * 0.3, 0, -half * 0.55)
            ]
        case .bird:
            pts = [
                SCNVector3(-half * 0.72, 5.5, -half * 0.3), SCNVector3(-half * 0.78, 6.2, 0),
                SCNVector3(-half * 0.70, 5.6, half * 0.3), SCNVector3(half * 0.7, 6.0, -half * 0.2)
            ]
        case .unreal:
            pts = [
                SCNVector3(-half * 0.75, 0, -half * 0.6), SCNVector3(half * 0.75, 0, half * 0.6),
                SCNVector3(-half * 0.7, 0, half * 0.5), SCNVector3(half * 0.7, 0, -half * 0.5)
            ]
        }
        ghostWaypoints = pts
        ghostIndex = 0
        ghostPos = pts[0]
        ghostTarget = pts[0]
        ghostVisible = true
        ghostReappear = 0
        ghostStareTime = 0
        ghostTeleportTimer = 0
        ghostAltName = false
        rig.root.isHidden = false
        rig.root.position = SCNVector3(ghostPos.x, ghostPos.y + 0.12, ghostPos.z)
    }

    private func makeGhostRig(kind: GhostKind) -> GorillaRig {
        let base: UIColor
        let alphaVal: CGFloat
        let glow: UIColor
        var scale = SCNVector3(1.0, 1.0, 1.0)
        var eyeColor = UIColor.white
        switch kind {
        case .pbbv:
            base = UIColor(red: 0.95, green: 0.47, blue: 0.44, alpha: 1)
            alphaVal = 0.76
            glow = UIColor(red: 0.22, green: 0.04, blue: 0.05, alpha: 1)
            scale = SCNVector3(1.22, 1.28, 1.22)
            eyeColor = .white
        case .daisy09:
            base = UIColor(red: 1.0, green: 0.64, blue: 0.80, alpha: 1)
            alphaVal = 0.64
            glow = UIColor(red: 0.28, green: 0.10, blue: 0.20, alpha: 1)
            eyeColor = UIColor(red: 1.0, green: 0.92, blue: 0.96, alpha: 1)
        case .run:
            base = UIColor(red: 0.045, green: 0.045, blue: 0.055, alpha: 1)
            alphaVal = 0.82
            glow = UIColor(red: 0.32, green: 0.02, blue: 0.02, alpha: 1)
            scale = SCNVector3(1.16, 1.22, 1.16)
            eyeColor = UIColor(red: 1.0, green: 0.12, blue: 0.10, alpha: 1)
        case .happymonkey:
            base = UIColor(red: 0.34, green: 0.60, blue: 1.0, alpha: 1)
            alphaVal = 0.68
            glow = UIColor(red: 0.08, green: 0.16, blue: 0.34, alpha: 1)
            scale = SCNVector3(1.10, 1.14, 1.10)
            eyeColor = UIColor(red: 0.86, green: 0.94, blue: 1.0, alpha: 1)
        case .questionbot:
            base = UIColor(red: 0.24, green: 0.52, blue: 1.0, alpha: 1)
            alphaVal = 0.72
            glow = UIColor(red: 0.06, green: 0.18, blue: 0.40, alpha: 1)
            eyeColor = UIColor(red: 0.55, green: 0.98, blue: 1.0, alpha: 1)
        case .seven77:
            base = UIColor(red: 0.55, green: 0.06, blue: 0.07, alpha: 1)
            alphaVal = 0.78
            glow = UIColor(red: 0.28, green: 0.02, blue: 0.02, alpha: 1)
            scale = SCNVector3(1.08, 1.12, 1.08)
            eyeColor = UIColor(red: 1.0, green: 0.85, blue: 0.85, alpha: 1)
        case .one:
            base = UIColor(white: 0.95, alpha: 1)
            alphaVal = 0.72
            glow = UIColor(red: 0.34, green: 0.34, blue: 0.38, alpha: 1)
            eyeColor = .white
        case .bird:
            base = UIColor(red: 0.32, green: 0.62, blue: 1.0, alpha: 1)
            alphaVal = 0.55
            glow = UIColor(red: 0.06, green: 0.12, blue: 0.28, alpha: 1)
            scale = SCNVector3(0.74, 0.74, 0.74)
            eyeColor = UIColor(red: 1.0, green: 0.90, blue: 0.35, alpha: 1)
        case .unreal:
            base = UIColor(red: 0.86, green: 0.13, blue: 0.15, alpha: 1)
            alphaVal = 0.74
            glow = UIColor(red: 0.32, green: 0.02, blue: 0.02, alpha: 1)
            scale = SCNVector3(1.12, 1.16, 1.12)
            eyeColor = UIColor(red: 1.0, green: 0.24, blue: 0.20, alpha: 1)
        }

        let rig = makeGorillaRig(color: base)
        rig.root.enumerateChildNodes { node, _ in
            guard let geo = node.geometry else { return }
            geo.materials = geo.materials.map { old in
                let m = old.copy() as? SCNMaterial ?? old
                m.transparency = alphaVal
                m.emission.contents = glow
                return m
            }
        }
        rig.itMarker.isHidden = true
        rig.root.scale = scale
        let eyeMat = material(eyeColor, roughness: 0.1, emissive: eyeColor)
        for side in [-1.0, 1.0] as [Float] {
            let eye = SCNNode(geometry: SCNSphere(radius: kind == .pbbv || kind == .run ? 0.13 : 0.108))
            eye.geometry?.materials = [eyeMat]
            eye.position = SCNVector3(0.13 * side, 0.065, -0.335)
            eye.scale = SCNVector3(1.0, 0.92, 0.55)
            rig.head.addChildNode(eye)
        }

        switch kind {
        case .daisy09:
            for i in 0..<9 {
                let a = Float(i) / 9.0 * Float.pi * 2
                let petalCol = [UIColor(white: 0.98, alpha: 1), UIColor(red: 1.0, green: 0.72, blue: 0.82, alpha: 1), UIColor(red: 1.0, green: 0.88, blue: 0.42, alpha: 1)][i % 3]
                let petal = SCNNode(geometry: SCNSphere(radius: 0.072))
                petal.geometry?.materials = [material(petalCol, roughness: 0.7, emissive: petalCol)]
                petal.position = SCNVector3(cosf(a) * 0.25, 0.25 + sinf(a) * 0.04, sinf(a) * 0.25)
                petal.scale = SCNVector3(1.0, 0.55, 1.0)
                rig.head.addChildNode(petal)
                let center = SCNNode(geometry: SCNSphere(radius: 0.035))
                center.geometry?.materials = [material(UIColor(red: 1.0, green: 0.9, blue: 0.35, alpha: 1), emissive: UIColor(red: 0.8, green: 0.65, blue: 0.1, alpha: 1))]
                center.position = SCNVector3(cosf(a) * 0.25, 0.27, sinf(a) * 0.25)
                rig.head.addChildNode(center)
            }
            for i in 0..<5 {
                let ang = Float(i - 2) * 0.28
                let strand = SCNCapsule(capRadius: 0.035, height: 0.48)
                strand.materials = [material(base, roughness: 0.9, emissive: glow)]
                let sn = SCNNode(geometry: strand)
                sn.position = SCNVector3(sinf(ang) * 0.28, -0.16, 0.16 + cosf(ang) * 0.08)
                sn.eulerAngles = SCNVector3(-0.18, 0, ang * 0.5)
                rig.head.addChildNode(sn)
            }
        case .pbbv, .run, .seven77, .unreal:
            for i in 0..<6 {
                let a = Float(i) / 6.0 * Float.pi * 2
                let shard = SCNCone(topRadius: 0.005, bottomRadius: 0.09, height: 0.55)
                shard.radialSegmentCount = 4
                let dark = material(UIColor(red: 0.02, green: 0.02, blue: 0.04, alpha: 1), roughness: 0.4, emissive: glow)
                dark.transparency = 0.55
                shard.materials = [dark]
                let sn = SCNNode(geometry: shard)
                sn.position = SCNVector3(cosf(a) * 0.75, 1.2 + sinf(a * 2) * 0.4, sinf(a) * 0.75)
                sn.eulerAngles = SCNVector3(sinf(a), a, cosf(a) * 0.5)
                rig.root.addChildNode(sn)
            }
        case .questionbot:
            let halo = SCNTorus(ringRadius: 0.28, pipeRadius: 0.035)
            halo.materials = [material(eyeColor, roughness: 0.2, emissive: eyeColor)]
            let hn = SCNNode(geometry: halo)
            hn.position = SCNVector3(0, 2.22, 0)
            hn.eulerAngles = SCNVector3(0.15, 0, 0)
            hn.runAction(SCNAction.repeatForever(SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 2.5)))
            rig.root.addChildNode(hn)
        case .bird:
            for side in [-1.0, 1.0] as [Float] {
                let wing = SCNNode(geometry: SCNSphere(radius: 0.34))
                let wm = material(base, roughness: 0.85, emissive: glow)
                wm.transparency = 0.62
                wing.geometry?.materials = [wm]
                wing.position = SCNVector3(0.62 * side, 1.15, 0.12)
                wing.scale = SCNVector3(1.5, 0.25, 0.9)
                wing.eulerAngles = SCNVector3(0, 0, 0.35 * side)
                rig.root.addChildNode(wing)
            }
        case .happymonkey, .one:
            break
        }
        return rig
    }

    private func resetGhostForRound() {
        SoundSynth.shared.stop()
        activeGhostAudio = ""
        guard let ghost = activeGhost, let rig = ghostRig else { return }
        ghostIndex = 0
        if !ghostWaypoints.isEmpty {
            ghostPos = ghostWaypoints[0]
            ghostTarget = ghostWaypoints[0]
            rig.root.position = SCNVector3(ghostPos.x, ghostPos.y + 0.12, ghostPos.z)
        }
        ghostVisible = true
        ghostReappear = 0
        ghostStareTime = 0
        ghostTeleportTimer = 0
        ghostAltName = false
        rig.root.isHidden = false
        rig.root.opacity = 1
    }

    private func setGhostSound(_ key: String?, volume: Float) {
        if let key {
            if activeGhostAudio != key {
                activeGhostAudio = key
                SoundSynth.shared.play(key, volume: volume)
            }
        } else if !activeGhostAudio.isEmpty {
            activeGhostAudio = ""
            SoundSynth.shared.stop()
        }
    }

    private func banPlayer(by ghostName: String) {
        guard banTimer <= 0 else { return }
        banTimer = 2.6
        banSource = ghostName
        let spawnZ = arenaHalf - 4.5
        playerPos = SCNVector3(0, eyeHeight, spawnZ)
        vx = 0; vy = 0; vz = 0
        grounded = true
        message = "\(ghostName) banned you from the room!"
        activeGhostAudio = "ban"
        SoundSynth.shared.play("ban", volume: 0.8, force: true)
        publishHUD(force: true, gripping: false)
    }

    private func moveGhostTowardTarget(dt: Float, speed: Float) -> SCNVector3 {
        var delta = vSub(ghostTarget, ghostPos)
        var dist = vLenXZ(delta)
        if dist < 0.35 {
            ghostIndex = (ghostIndex + 1) % max(1, ghostWaypoints.count)
            if !ghostWaypoints.isEmpty { ghostTarget = ghostWaypoints[ghostIndex] }
            delta = vSub(ghostTarget, ghostPos)
            dist = vLenXZ(delta)
        }
        let dir = dist > 0.01 ? SCNVector3(delta.x / dist, 0, delta.z / dist) : SCNVector3Zero
        ghostPos.x += dir.x * speed * dt
        ghostPos.z += dir.z * speed * dt
        ghostPos.y += (ghostTarget.y - ghostPos.y) * min(1.0, dt * 3.0)
        let limit = arenaHalf - 1.2
        ghostPos.x = max(-limit, min(limit, ghostPos.x))
        ghostPos.z = max(-limit, min(limit, ghostPos.z))
        return dir
    }

    private func hideGhost(seconds: Double, message text: String) {
        ghostVisible = false
        ghostReappear = seconds
        ghostStareTime = 0
        ghostRig?.root.isHidden = true
        setGhostSound(nil, volume: 0)
        if ghostMessageCooldown <= 0 {
            message = text
            ghostMessageCooldown = 4.0
        }
    }

    private func showGhostAtNextWaypoint() {
        guard let ghost = activeGhost, let rig = ghostRig else { return }
        if !ghostWaypoints.isEmpty {
            ghostIndex = (ghostIndex + 1) % ghostWaypoints.count
            ghostPos = ghostWaypoints[ghostIndex]
            ghostTarget = ghostWaypoints[ghostIndex]
        }
        ghostVisible = true
        ghostStareTime = 0
        rig.root.isHidden = false
        rig.root.opacity = 1
        rig.root.position = SCNVector3(ghostPos.x, ghostPos.y + 0.12, ghostPos.z)
        if ghostMessageCooldown <= 0 {
            switch ghost.kind {
            case .pbbv: message = "PBBV is crossing the neon bridge..."
            case .daisy09: message = "Daisy09 is singing Daisy Bell somewhere in the trees..."
            case .run: message = "RUN is moving somewhere in the canyon..."
            case .happymonkey: message = "happymonkey appears on the ridge, humming softly..."
            case .questionbot: message = "QUESTIONBOT hovers nearby. Jump = YES, GRIP = NO."
            case .seven77: message = "777 flickers into view..."
            case .one: message = "1 appears to judge what is real..."
            case .bird: message = "A bird chirps from the canopy..."
            case .unreal: message = "UNREAL flickers at the edge of the canyon..."
            }
            ghostMessageCooldown = 4.0
        }
    }

    private func renderGhost(_ ghost: GhostEncounter, _ rig: GorillaRig, time: TimeInterval, direction: SCNVector3, bobAmp: Float, facePlayer: Bool = false) {
        let bob = 0.14 + sinf(Float(time) * 2.2) * bobAmp
        rig.root.position = SCNVector3(ghostPos.x, ghostPos.y + bob, ghostPos.z)
        var face = direction
        if facePlayer {
            face = vSub(SCNVector3(playerPos.x, ghostPos.y + 0.9, playerPos.z), ghostPos)
        }
        let fn = vLenXZ(face)
        if fn > 0.01 {
            rig.root.eulerAngles = SCNVector3(0, atan2f(-face.x / fn, -face.z / fn), 0)
        }
        var opacity: Float
        if ghost.kind == .unreal {
            opacity = sinf(Float(time) * 17.0) > 0 ? 0.32 : 0.92
        } else if ghost.kind == .bird {
            opacity = 0.58 + 0.20 * sinf(Float(time) * 4.0)
        } else {
            opacity = 0.86 + 0.12 * sinf(Float(time) * (ghost.kind == .pbbv || ghost.kind == .run ? 7.5 : 3.0))
        }
        rig.root.opacity = CGFloat(opacity)
        rig.root.isHidden = false
        animateGorilla(rig, moving: true, time: time * 0.8, phase: ghost.kind == .pbbv ? 1.3 : 3.1)
    }

    private func updateGhost(dt: Float, time: TimeInterval, lookDir: SCNVector3, jumpPressed: Bool, gripHeld: Bool) {
        guard let ghost = activeGhost, let rig = ghostRig else { return }
        let playerFeet = SCNVector3(playerPos.x, playerPos.y - eyeHeight, playerPos.z)
        let eyePos = playerPos
        let ghostCenter = SCNVector3(ghostPos.x, ghostPos.y + 0.9, ghostPos.z)
        let toGhost = vSub(ghostCenter, eyePos)
        let distance = sqrtf(toGhost.x * toGhost.x + toGhost.y * toGhost.y + toGhost.z * toGhost.z)
        let dxz = vDistXZ(playerFeet, ghostPos)
        let heightDiff = abs(playerFeet.y - ghostPos.y)

        var facing: Float = 0
        if distance > 0.01 {
            facing = (toGhost.x * lookDir.x + toGhost.y * lookDir.y + toGhost.z * lookDir.z) / distance
        }
        let staredAt = facing > (ghost.kind == .pbbv || ghost.kind == .run ? 0.90 : 0.82) && distance < 16
        let tooClose = dxz < (ghost.kind == .run ? 2.8 : 2.5) && heightDiff < 2.2

        // PBBV: patrols the bridge between two platforms, bans on touch, hijacks speakers.
        if ghost.kind == .pbbv {
            ghostVisible = true
            let dir = moveGhostTowardTarget(dt: dt, speed: 2.5)
            setGhostSound(distance < 24 ? "pbbv" : nil, volume: 0.50)
            if dxz < 1.75 && heightDiff < 2.3 && banTimer <= 0 {
                banPlayer(by: "PBBV")
            } else if ghostMessageCooldown <= 0 && distance < 16 {
                message = "PBBV crosses the bridge — he hijacks the speakers!"
                ghostMessageCooldown = 9.0
            }
            renderGhost(ghost, rig, time: time, direction: dir, bobAmp: 0.10)
            return
        }

        // RUN: chases the player relentlessly while playing Run Rabids.
        if ghost.kind == .run {
            ghostVisible = true
            var dir = SCNVector3Zero
            let aggro = dxz < 36.0 && heightDiff < 4.0
            if aggro {
                let d = vSub(playerFeet, ghostPos)
                let n = vLenXZ(d)
                if n > 0.05 {
                    dir = SCNVector3(d.x / n, 0, d.z / n)
                    ghostPos.x += dir.x * 4.8 * dt
                    ghostPos.z += dir.z * 4.8 * dt
                    let limit = arenaHalf - 1.2
                    ghostPos.x = max(-limit, min(limit, ghostPos.x))
                    ghostPos.z = max(-limit, min(limit, ghostPos.z))
                }
                setGhostSound("run", volume: 0.58)
                if dxz < 1.45 && heightDiff < 2.2 && banTimer <= 0 {
                    banPlayer(by: "RUN")
                } else if ghostMessageCooldown <= 0 && dxz < 22 {
                    message = "RUN is chasing you — Run Rabids gets louder!"
                    ghostMessageCooldown = 7.0
                }
            } else {
                dir = moveGhostTowardTarget(dt: dt, speed: 2.3)
                setGhostSound(nil, volume: 0)
            }
            renderGhost(ghost, rig, time: time, direction: dir, bobAmp: 0.08)
            return
        }

        // QUESTIONBOT: hovers in place and answers yes/no / scans for threats.
        if ghost.kind == .questionbot {
            ghostVisible = true
            questionCooldown = max(0, questionCooldown - Double(dt))
            if dxz < 10.0 && heightDiff < 4.0 {
                if jumpPressed && questionCooldown <= 0 {
                    SoundSynth.shared.play("bot", volume: 0.45, force: true)
                    activeGhostAudio = ""
                    message = "QUESTIONBOT: YES."
                    questionCooldown = 1.4
                    ghostMessageCooldown = 1.4
                } else if gripHeld && questionCooldown <= 0 {
                    SoundSynth.shared.play("bot", volume: 0.45, force: true)
                    activeGhostAudio = ""
                    message = "QUESTIONBOT: NO."
                    questionCooldown = 1.4
                    ghostMessageCooldown = 1.4
                } else if ghostMessageCooldown <= 0 {
                    let lines = [
                        "QUESTIONBOT: I detect no incoming ghosts right now.",
                        "QUESTIONBOT: Yes. Or maybe no. Ask with JUMP or GRIP.",
                        "QUESTIONBOT: Threat scan running...",
                        "QUESTIONBOT: Something is moving near the islands."
                    ]
                    message = lines[Int(time) % lines.count]
                    ghostMessageCooldown = 7.0
                }
            } else {
                setGhostSound(nil, volume: 0)
            }
            renderGhost(ghost, rig, time: time, direction: SCNVector3Zero, bobAmp: 0.06, facePlayer: true)
            return
        }

        // 777: teleports around and switches its name to Alternate.
        if ghost.kind == .seven77 {
            ghostVisible = true
            ghostTeleportTimer += Double(dt)
            let cycle = 3.2
            if ghostTeleportTimer >= cycle && !ghostWaypoints.isEmpty {
                ghostTeleportTimer = 0
                ghostIndex = (ghostIndex + 1) % ghostWaypoints.count
                ghostPos = ghostWaypoints[ghostIndex]
                ghostTarget = ghostPos
            }
            if dxz < 2.2 && heightDiff < 2.2 && ghostTeleportTimer > 0.5 {
                ghostTeleportTimer = 0
                ghostIndex = (ghostIndex + 1) % max(1, ghostWaypoints.count)
                if !ghostWaypoints.isEmpty { ghostPos = ghostWaypoints[ghostIndex] }
                ghostTarget = ghostPos
            }
            let wasAlt = ghostAltName
            ghostAltName = (Int(time) / 2) % 2 == 0
            if ghostAltName != wasAlt && ghostMessageCooldown <= 0 && distance < 22 {
                message = ghostAltName ? "777 temporarily changes its name to Alternate..." : "Alternate changes back to 777..."
                ghostMessageCooldown = 4.0
            }
            setGhostSound(distance < 20 ? "seven" : nil, volume: 0.45)
            renderGhost(ghost, rig, time: time, direction: SCNVector3Zero, bobAmp: 0.12, facePlayer: true)
            return
        }

        // UNREAL: glitch-teleports around the rim with no clear pattern.
        if ghost.kind == .unreal {
            ghostVisible = true
            ghostTeleportTimer += Double(dt)
            if ghostTeleportTimer >= 1.9 && !ghostWaypoints.isEmpty {
                ghostTeleportTimer = 0
                ghostIndex = Int.random(in: 0..<ghostWaypoints.count)
                ghostPos = ghostWaypoints[ghostIndex]
                ghostTarget = ghostPos
            }
            if dxz < 2.0 && heightDiff < 2.2 && ghostTeleportTimer > 0.4 {
                ghostTeleportTimer = 1.9
            }
            setGhostSound(distance < 20 ? "unreal" : nil, volume: 0.42)
            if ghostMessageCooldown <= 0 && distance < 15 {
                message = "UNREAL flickers at the edge of your vision..."
                ghostMessageCooldown = 8.0
            }
            renderGhost(ghost, rig, time: time, direction: SCNVector3Zero, bobAmp: 0.14, facePlayer: true)
            return
        }

        // Remaining ghosts can vanish and reappear.
        if !ghostVisible {
            ghostReappear -= Double(dt)
            setGhostSound(nil, volume: 0)
            if ghostReappear <= 0 {
                showGhostAtNextWaypoint()
            }
            return
        }

        var dir = SCNVector3Zero
        switch ghost.kind {
        case .daisy09:
            dir = moveGhostTowardTarget(dt: dt, speed: 1.7)
            setGhostSound(distance < 26 ? "daisy" : nil, volume: 0.46)
            if dxz < 1.25 && heightDiff < 2.0 && !staredAt && banTimer <= 0 {
                banPlayer(by: "Daisy09")
                return
            }
            if ghostMessageCooldown <= 0 && distance < 16 {
                message = "Daisy09 is singing Daisy Bell..."
                ghostMessageCooldown = 9.0
            }
        case .happymonkey:
            dir = moveGhostTowardTarget(dt: dt, speed: 1.5)
            setGhostSound(distance < 22 ? "happy" : nil, volume: 0.36)
            if ghostMessageCooldown <= 0 && distance < 16 {
                message = "happymonkey watches from the ridge, humming Daisy09's tune..."
                ghostMessageCooldown = 9.0
            }
        case .one:
            dir = moveGhostTowardTarget(dt: dt, speed: 1.1)
            setGhostSound(nil, volume: 0)
            if distance < 14 && ghostMessageCooldown <= 0 {
                let verdicts = ["1: This one is REAL.", "1: This ghost is FAKE.", "1: I can tell the difference."]
                message = verdicts[Int(time) % verdicts.count]
                ghostMessageCooldown = 4.0
            }
        case .bird:
            // Hops between high perches and chirps.
            ghostTeleportTimer += Double(dt)
            if ghostTeleportTimer > 9.0 || (dxz < 4.5 && heightDiff < 4.0) {
                ghostTeleportTimer = 0
                hideGhost(seconds: 5.0, message: "Bird chirps and flutters out of sight...")
                return
            }
            setGhostSound(distance < 30 ? "bird" : nil, volume: 0.40)
            if ghostMessageCooldown <= 0 && distance < 18 {
                message = "Bird chirps from the canopy..."
                ghostMessageCooldown = 7.0
            }
        default:
            break
        }

        // Shared shyness for Daisy09, happymonkey and 1.
        if ghost.kind == .daisy09 || ghost.kind == .happymonkey || ghost.kind == .one {
            let vanishStare = staredAt || tooClose
            if vanishStare {
                ghostStareTime += dt
            } else {
                ghostStareTime = max(0, ghostStareTime - dt * 0.7)
            }
            let threshold: Float = ghost.kind == .daisy09 ? 0.55 : 0.65
            if ghostStareTime >= threshold {
                switch ghost.kind {
                case .daisy09: hideGhost(seconds: 5.0, message: "Daisy09 fades into the leaves, still humming...")
                case .happymonkey: hideGhost(seconds: 5.5, message: "happymonkey slips behind the ridge...")
                default: hideGhost(seconds: 4.5, message: "1 vanishes before the verdict is clear...")
                }
                return
            }
        }

        let facePlayer: Bool = ghost.kind == .daisy09 || ghost.kind == .happymonkey || ghost.kind == .one
        renderGhost(ghost, rig, time: time, direction: dir, bobAmp: 0.12, facePlayer: facePlayer)
    }

    // MARK: - Input

    func setMove(_ point: CGPoint) {
        lock.lock()
        input.move = point
        lock.unlock()
    }

    func addLook(dx: CGFloat, dy: CGFloat) {
        lock.lock()
        input.lookDX += dx
        input.lookDY += dy
        lock.unlock()
    }

    func triggerJump() {
        lock.lock()
        input.jump = true
        lock.unlock()
    }

    func setGrip(_ on: Bool) {
        lock.lock()
        input.grip = on
        lock.unlock()
    }

    // MARK: - Physics helpers

    private func horizontalOverlap(x: Float, z: Float, radius: Float, box: PlatformBox) -> Bool {
        x + radius > box.minX && x - radius < box.maxX && z + radius > box.minZ && z - radius < box.maxZ
    }

    private func blocksHorizontal(feetY: Float, box: PlatformBox) -> Bool {
        // Walk under tall boxes and step over low ones.
        let top = box.top
        let bottom = box.bottom
        if top <= feetY + stepHeight { return false }
        if bottom >= feetY + playerHeight - 0.05 { return false }
        return true
    }

    private func resolveX(oldX: Float, newX: Float, z: Float, feetY: Float) -> Float {
        var candidate = newX
        for box in platforms {
            guard z + playerRadius > box.minZ && z - playerRadius < box.maxZ else { continue }
            guard blocksHorizontal(feetY: feetY, box: box) else { continue }
            if candidate + playerRadius > box.minX && candidate - playerRadius < box.maxX {
                candidate = newX > oldX ? box.minX - playerRadius : box.maxX + playerRadius
            }
        }
        return candidate
    }

    private func resolveZ(oldZ: Float, newZ: Float, x: Float, feetY: Float) -> Float {
        var candidate = newZ
        for box in platforms {
            guard x + playerRadius > box.minX && x - playerRadius < box.maxX else { continue }
            guard blocksHorizontal(feetY: feetY, box: box) else { continue }
            if candidate + playerRadius > box.minZ && candidate - playerRadius < box.maxZ {
                candidate = newZ > oldZ ? box.minZ - playerRadius : box.maxZ + playerRadius
            }
        }
        return candidate
    }

    private func rayBoxDistance(origin: SCNVector3, dir: SCNVector3, box: PlatformBox, maxDistance: Float) -> Float? {
        let minY = box.bottom, maxY = box.top
        var tmin: Float = 0
        var tmax: Float = maxDistance
        let axes: [(Float, Float, Float, Float)] = [
            (origin.x, dir.x, box.minX, box.maxX),
            (origin.y, dir.y, minY, maxY),
            (origin.z, dir.z, box.minZ, box.maxZ)
        ]
        for (o, d, lo, hi) in axes {
            if abs(d) < 0.00001 {
                if o < lo || o > hi { return nil }
            } else {
                var t1 = (lo - o) / d
                var t2 = (hi - o) / d
                if t1 > t2 { swap(&t1, &t2) }
                tmin = max(tmin, t1)
                tmax = min(tmax, t2)
                if tmin > tmax { return nil }
            }
        }
        return tmin
    }

    private func applyCamera() {
        cameraNode.position = SCNVector3(playerPos.x, playerPos.y + cameraBob, playerPos.z)
        cameraNode.eulerAngles = SCNVector3(pitch, yaw, cameraRoll)
    }

    // MARK: - Frame update

    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        lock.lock()
        let isRunning = running
        let rawDt = lastTime == 0 ? 1.0 / 60.0 : time - lastTime
        let dt: Float = Float(min(max(rawDt, 0.0), 0.05))
        let lookDX = input.lookDX
        let lookDY = input.lookDY
        var move = input.move
        var jump = input.jump
        var grip = input.grip
        input.lookDX = 0
        input.lookDY = 0
        input.jump = false
        if isRunning { lastTime = time }
        lock.unlock()

        guard isRunning else { return }

        // Ghost ban state: freeze controls, count down, then return to spawn.
        if banTimer > 0 {
            banTimer -= dt
            move = .zero
            jump = false
            grip = false
            if banTimer <= 0 {
                banTimer = 0
                message = "You're back in the room."
                activeGhostAudio = ""
            }
        }
        let jumpPressed = jump && banTimer <= 0
        let gripHeld = grip && banTimer <= 0

        // Camera look with smooth sensitivity
        yaw -= Float(lookDX) * 0.0060
        pitch -= Float(lookDY) * 0.0042
        pitch = max(-1.15, min(1.15, pitch))

        let cy = cosf(yaw), sy = sinf(yaw)
        let cp = cosf(pitch), sp = sinf(pitch)
        let forwardFlat = SCNVector3(-sy, 0, -cy)
        let rightFlat = SCNVector3(cy, 0, -sy)
        let lookDir = SCNVector3(-sy * cp, sp, -cy * cp)

        let mx = Float(move.x)
        let my = Float(move.y)
        let inputMag = min(1.0, sqrtf(mx * mx + my * my))
        let wish = SCNVector3(rightFlat.x * mx + forwardFlat.x * my, 0, rightFlat.z * mx + forwardFlat.z * my)

        // Jump buffering (allows pressing just before landing)
        if jump { jumpBuffer = 0.14 } else { jumpBuffer = max(0, jumpBuffer - dt) }

        // Two-hand style grip ray: check slightly below eye level and center
        var gripping = false
        if grip {
            var best: Float = 3.6
            let origins = [playerPos, SCNVector3(playerPos.x, playerPos.y - 0.35, playerPos.z)]
            for origin in origins {
                for box in climbBoxes where box.climbable {
                    if let d = rayBoxDistance(origin: origin, dir: lookDir, box: box, maxDistance: best) {
                        if d < best { best = d; gripping = true }
                    }
                }
            }
        }
        grippingFrame = gripping

        // Fixed-ish substeps stop fast movement from tunneling through thin ledges
        let steps = max(1, min(4, Int(ceil(dt / 0.0167))))
        let subDt = dt / Float(steps)

        for _ in 0..<steps {
            let feetY = playerPos.y - eyeHeight
            if gripping {
                jumpBuffer = max(0, jumpBuffer - subDt)
                coyoteTimer = 0
                let climbSpeed: Float = 4.8 * inputMag
                var nx = playerPos.x + rightFlat.x * mx * 4.8 * subDt
                var nz = playerPos.z + rightFlat.z * mx * 4.8 * subDt
                let limit = arenaHalf - 0.5
                nx = max(-limit, min(limit, nx))
                nz = max(-limit, min(limit, nz))
                nx = resolveX(oldX: playerPos.x, newX: nx, z: playerPos.z, feetY: feetY)
                nz = resolveZ(oldZ: playerPos.z, newZ: nz, x: nx, feetY: feetY)
                playerPos.x = nx
                playerPos.z = nz
                var nf = feetY + my * climbSpeed * subDt
                nf = max(0, min(18.0, nf))
                playerPos.y = nf + eyeHeight
                vx = 0; vy = 0; vz = 0
                grounded = false
            } else {
                let runSpeed: Float = 7.0
                let targetVX = wish.x * runSpeed
                let targetVZ = wish.z * runSpeed
                let hasInput = vLenXZ(wish) > 0.05
                let accel: Float = grounded ? 18.0 : (hasInput ? 8.0 : 0.8)
                let blend = min(1.0, subDt * accel)
                vx += (targetVX - vx) * blend
                vz += (targetVZ - vz) * blend
                // Clamp horizontal speed but keep momentum through turns
                let hSpeed = sqrtf(vx * vx + vz * vz)
                if hSpeed > runSpeed * 1.05 {
                    let sc = (runSpeed * 1.05) / hSpeed
                    vx *= sc; vz *= sc
                }

                if grounded { coyoteTimer = 0.12 } else { coyoteTimer = max(0, coyoteTimer - subDt) }
                if jumpBuffer > 0 && (grounded || coyoteTimer > 0) {
                    vy = 8.9
                    grounded = false
                    coyoteTimer = 0
                    jumpBuffer = 0
                }
                vy -= gravity * subDt
                if vy < -32 { vy = -32 }

                let oldFeet = playerPos.y - eyeHeight
                var nx = playerPos.x + vx * subDt
                var nz = playerPos.z + vz * subDt
                let limit = arenaHalf - 0.5
                nx = max(-limit, min(limit, nx))
                nz = max(-limit, min(limit, nz))
                nx = resolveX(oldX: playerPos.x, newX: nx, z: playerPos.z, feetY: oldFeet)
                nz = resolveZ(oldZ: playerPos.z, newZ: nz, x: nx, feetY: oldFeet)

                var newFeet = oldFeet + vy * subDt
                var support: Float = 0 // ground
                for box in platforms {
                    if horizontalOverlap(x: nx, z: nz, radius: playerRadius, box: box) {
                        if box.top <= oldFeet + stepHeight + 0.02 && box.top > support {
                            support = box.top
                        }
                    }
                }
                var landing = false
                if vy <= 0 {
                    if newFeet <= support + 0.001 && oldFeet >= support - 0.16 {
                        newFeet = support
                        vy = 0
                        landing = true
                    } else if grounded && support > oldFeet && support - oldFeet <= stepHeight {
                        newFeet = support
                        vy = 0
                        landing = true
                    } else if newFeet <= 0 {
                        newFeet = 0
                        vy = 0
                        landing = true
                    }
                    if newFeet < 0 { newFeet = 0 }
                } else {
                    for box in platforms {
                        if horizontalOverlap(x: nx, z: nz, radius: playerRadius, box: box) {
                            let headOld = oldFeet + playerHeight
                            let headNew = newFeet + playerHeight
                            if headOld <= box.bottom + 0.05 && headNew > box.bottom && oldFeet < box.bottom {
                                newFeet = box.bottom - playerHeight
                                vy = 0
                            }
                        }
                    }
                }
                grounded = landing
                // If we stepped off a ledge while grounded, gravity will take over next substep.
                if landing && abs(vy) < 0.001 && support > 0 {
                    // stay planted on platform; no bounce
                }
                playerPos = SCNVector3(nx, max(0, newFeet) + eyeHeight, nz)
            }
        }

        // Camera feel: FOV widens with speed, slight roll when strafing, bob while running
        let speedNow = vLenXZ(SCNVector3(vx, 0, vz))
        let targetFOV: CGFloat = gripping ? 98 : (speedNow > 5.2 ? 101 : 96)
        currentFOV += (targetFOV - currentFOV) * CGFloat(min(1.0, dt * 4.0))
        cameraNode.camera?.fieldOfView = currentFOV
        let targetRoll: Float = gripping ? 0 : -mx * 0.022
        cameraRoll += (targetRoll - cameraRoll) * min(1.0, dt * 8.0)
        let movingOnGround = grounded && speedNow > 1.0
        bobPhase += dt * (movingOnGround ? (6.5 + speedNow * 0.75) : 1.2)
        let targetBob: Float = movingOnGround ? sinf(bobPhase) * 0.032 : sinf(bobPhase) * 0.006
        cameraBob += (targetBob - cameraBob) * min(1.0, dt * 12.0)

        tagCooldown = max(0, tagCooldown - Double(dt))
        ghostMessageCooldown = max(0, ghostMessageCooldown - Double(dt))
        gameTime -= Double(dt)
        if gameTime <= 0 {
            gameTime = 0
            gameOver = true
            lock.lock()
            running = false
            lock.unlock()
            publishHUD(force: true, gripping: gripping)
            applyCamera()
            return
        }

        if multiplayerActive {
            updateMultiplayerGame(dt: dt, time: time)
        } else {
            updateBots(dt: dt, time: time)
            resolveTag()
        }
        if activeGhost != nil {
            updateGhost(dt: dt, time: time, lookDir: lookDir, jumpPressed: jumpPressed, gripHeld: gripHeld)
        }
        applyCamera()
        animateHands(dt: dt, moving: speedNow > 0.6 || gripping, gripping: gripping, time: time)
        hudAccumulator += Double(dt)
        if hudAccumulator >= 0.10 {
            hudAccumulator = 0
            publishHUD(force: false, gripping: gripping)
        }
    }

    private func botBlocked(x: Float, z: Float, feetY: Float, radius: Float = 0.42) -> Bool {
        for box in platforms {
            guard horizontalOverlap(x: x, z: z, radius: radius, box: box) else { continue }
            if box.top > feetY + stepHeight && box.bottom < feetY + 1.55 { return true }
        }
        return false
    }

    private func randomOpenGroundPoint(feetY: Float, awayFrom: SCNVector3? = nil) -> SCNVector3 {
        let lim = arenaHalf - 2.4
        for _ in 0..<24 {
            let x = Float.random(in: -lim...lim)
            let z = Float.random(in: -lim...lim)
            if botBlocked(x: x, z: z, feetY: feetY, radius: 0.6) { continue }
            if let p = awayFrom, vDistXZ(SCNVector3(x, 0, z), p) < 4.0 { continue }
            if abs(x) < 6.5 && abs(z) < 6.5 { continue }
            return SCNVector3(x, 0, z)
        }
        return SCNVector3(0, 0, arenaHalf * 0.55)
    }

    private func rotateXZ(_ v: SCNVector3, angle: Float) -> SCNVector3 {
        let c = cosf(angle), s = sinf(angle)
        return SCNVector3(v.x * c - v.z * s, 0, v.x * s + v.z * c)
    }

    private func updateBots(dt: Float, time: TimeInterval) {
        let playerFeet = SCNVector3(playerPos.x, playerPos.y - eyeHeight, playerPos.z)
        let itIndex = bots.firstIndex(where: { $0.isIt })

        for i in bots.indices {
            let pos = bots[i].pos
            let oldFeet = pos.y
            var wish = SCNVector3(0, 0, 0)
            var speed = bots[i].speed
            var chasing = false
            var fleeing = false

            if bots[i].isIt {
                var target = playerFeet
                if playerIsIt {
                    var bestDist = Float.greatestFiniteMagnitude
                    for j in bots.indices where j != i && !bots[j].isIt {
                        let d = vDistXZ(pos, bots[j].pos)
                        if d < bestDist { bestDist = d; target = bots[j].pos }
                    }
                }
                let delta = vSub(target, pos)
                let n = vLenXZ(delta)
                if n > 0.05 { wish = SCNVector3(delta.x / n, 0, delta.z / n) }
                speed = 4.55
                chasing = true
            } else if playerIsIt {
                let delta = vSub(pos, playerFeet)
                let n = vLenXZ(delta)
                if n > 0.05 { wish = SCNVector3(delta.x / n, 0, delta.z / n) }
                speed = 4.15
                fleeing = true
            } else if let itIndex = itIndex {
                let threat = bots[itIndex].pos
                let delta = vSub(pos, threat)
                let n = vLenXZ(delta)
                if n < 8.0 && n > 0.05 {
                    let side: Float = (i % 2 == 0) ? 0.32 : -0.32
                    wish = SCNVector3(delta.x / n - delta.z / n * side, 0, delta.z / n + delta.x / n * side)
                    let wn = max(0.001, vLenXZ(wish))
                    wish = SCNVector3(wish.x / wn, 0, wish.z / wn)
                    speed = 4.0
                    fleeing = true
                } else if vDistXZ(pos, bots[i].wanderTarget) < 1.0 {
                    bots[i].wanderTarget = randomOpenGroundPoint(feetY: oldFeet, awayFrom: pos)
                }
            }

            if !chasing && !fleeing {
                // Idle wandering; keep selecting open ground when target blocked/reached
                if vDistXZ(pos, bots[i].wanderTarget) < 1.0 || (Int(time * 0.35) % 13 == i && vDistXZ(pos, bots[i].wanderTarget) > 6.0 && vDistXZ(pos, bots[i].wanderTarget) > 0) {
                    if vDistXZ(pos, bots[i].wanderTarget) < 1.0 {
                        bots[i].wanderTarget = randomOpenGroundPoint(feetY: oldFeet, awayFrom: pos)
                    }
                }
                let delta = vSub(bots[i].wanderTarget, pos)
                let n = vLenXZ(delta)
                if n > 0.05 { wish = SCNVector3(delta.x / n, 0, delta.z / n) }
                speed = 2.15
            }

            // Separation from other bots
            var sep = SCNVector3Zero
            for j in bots.indices where j != i {
                let d = vSub(pos, bots[j].pos)
                let n = vLenXZ(d)
                if n > 0.01 && n < 1.5 {
                    sep.x += d.x / n * (1.5 - n) * 0.8
                    sep.z += d.z / n * (1.5 - n) * 0.8
                }
            }
            wish.x += sep.x
            wish.z += sep.z
            let wn = vLenXZ(wish)
            if wn > 0.01 { wish = SCNVector3(wish.x / wn, 0, wish.z / wn) }

            // Obstacle steering: test ahead and rotate wish around blockers
            let stepX = wish.x * speed * dt
            let stepZ = wish.z * speed * dt
            if botBlocked(x: pos.x + stepX, z: pos.z + stepZ, feetY: oldFeet) && wn > 0.01 {
                let angles: [Float] = i % 2 == 0 ? [0.65, -0.65, 1.25, -1.25, 1.9, -1.9] : [-0.65, 0.65, -1.25, 1.25, -1.9, 1.9]
                var found = false
                for ang in angles {
                    let cand = rotateXZ(wish, angle: ang)
                    if !botBlocked(x: pos.x + cand.x * speed * dt, z: pos.z + cand.z * speed * dt, feetY: oldFeet) {
                        wish = cand
                        found = true
                        break
                    }
                }
                if !found {
                    wish = SCNVector3Zero
                    if !chasing && !fleeing {
                        bots[i].wanderTarget = randomOpenGroundPoint(feetY: oldFeet, awayFrom: pos)
                    }
                }
            }

            // Small speed variation so the pack doesn't move as one blob
            let wobble: Float = 0.94 + 0.08 * sinf(Float(time) * 0.7 + bots[i].phase)
            var nx = pos.x + wish.x * speed * wobble * dt
            var nz = pos.z + wish.z * speed * wobble * dt
            let limit = arenaHalf - 1.0
            nx = max(-limit, min(limit, nx))
            nz = max(-limit, min(limit, nz))
            if botBlocked(x: nx, z: nz, feetY: oldFeet) {
                nx = pos.x
                nz = pos.z
            }
            var top: Float = 0
            for box in platforms {
                if horizontalOverlap(x: nx, z: nz, radius: 0.42, box: box) {
                    if box.top <= oldFeet + stepHeight + 0.02 && box.top > top { top = box.top }
                }
            }
            bots[i].pos = SCNVector3(nx, top, nz)
            bots[i].moving = vLenXZ(wish) > 0.05
            bots[i].root.position = SCNVector3(nx, top, nz)
            if vLenXZ(wish) > 0.05 {
                let targetYaw = atan2f(-wish.x, -wish.z)
                bots[i].root.eulerAngles = SCNVector3(0, targetYaw, 0)
            }
            animateGorilla(bots[i].rig, moving: bots[i].moving, time: time, phase: bots[i].phase)
        }
    }

    private func resolveTag() {
        let playerFeet = SCNVector3(playerPos.x, playerPos.y - eyeHeight, playerPos.z)
        if playerIsIt {
            guard tagCooldown <= 0 else { return }
            for i in bots.indices where !bots[i].isIt {
                if vDistXZ(playerFeet, bots[i].pos) < 1.5 {
                    bots[i].isIt = true
                    bots[i].rig.itMarker.isHidden = false
                    playerIsIt = false
                    tags += 1
                    tagCooldown = 1.4
                    message = "Tagged \(bots[i].name)! Run — they're IT now."
                    return
                }
            }
        } else if let itIndex = bots.firstIndex(where: { $0.isIt }) {
            if vDistXZ(playerFeet, bots[itIndex].pos) < 1.5 && tagCooldown <= 0 {
                playerIsIt = true
                bots[itIndex].isIt = false
                bots[itIndex].rig.itMarker.isHidden = true
                tagCooldown = 1.4
                message = "You're IT! Chase a gorilla."
                return
            }
            guard tagCooldown <= 0 else { return }
            for j in bots.indices where j != itIndex && !bots[j].isIt {
                if vDistXZ(bots[itIndex].pos, bots[j].pos) < 0.95 {
                    bots[itIndex].isIt = false
                    bots[itIndex].rig.itMarker.isHidden = true
                    bots[j].isIt = true
                    bots[j].rig.itMarker.isHidden = false
                    tagCooldown = 0.9
                    message = "\(bots[j].name) is IT!"
                    return
                }
            }
        }
    }

    private func animateHands(dt: Float, moving: Bool, gripping: Bool, time: TimeInterval) {
        let t = Float(time)
        let bob = moving && grounded ? sinf(t * 9.0) * 0.025 : sinf(t * 1.6) * 0.008
        handsNode.position.y = bob
        let targetZ: Float = gripping ? -0.40 : -0.55
        let targetY: Float = gripping ? -0.20 : -0.26
        let blend = min(1.0, dt * 14.0)
        leftHandRoot.position.z += (targetZ - leftHandRoot.position.z) * blend
        rightHandRoot.position.z += (targetZ - rightHandRoot.position.z) * blend
        leftHandRoot.position.y += (targetY - leftHandRoot.position.y) * blend
        rightHandRoot.position.y += (targetY - rightHandRoot.position.y) * blend
        let armSwing: Float = moving && grounded ? sinf(t * 9.0) * 0.08 : 0
        leftHandRoot.eulerAngles.x = armSwing + (gripping ? 0.25 : 0)
        rightHandRoot.eulerAngles.x = -armSwing + (gripping ? 0.25 : 0)
    }

    private func publishHUD(force: Bool, gripping: Bool) {
        let snapshot = GameHUD(
            isIt: playerIsIt,
            tags: tags,
            timeLeft: Int(ceil(gameTime)),
            message: message,
            gripping: gripping,
            grounded: grounded,
            gameOver: gameOver,
            banned: banTimer > 0,
            banTimeLeft: Int(ceil(banTimer)),
            banBy: banSource
        )
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            if force || self.hud != snapshot {
                self.hud = snapshot
            }
        }
    }
}

private extension UIColor {
    func darker(_ factor: CGFloat) -> UIColor {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        if getRed(&r, green: &g, blue: &b, alpha: &a) {
            return UIColor(red: max(0, r * factor), green: max(0, g * factor), blue: max(0, b * factor), alpha: a)
        }
        return self
    }
    func lighter(_ factor: CGFloat) -> UIColor {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        if getRed(&r, green: &g, blue: &b, alpha: &a) {
            return UIColor(red: min(1, r * factor), green: min(1, g * factor), blue: min(1, b * factor), alpha: a)
        }
        return self
    }
}
