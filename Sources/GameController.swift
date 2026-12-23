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

enum SceneryStyle {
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

    // Multiplayer
    private var multiplayer: MultiplayerManager?
    private var multiplayerActive = false
    private var multiplayerHost = false
    private var pendingPackets: [[String: Any]] = []
    private let packetLock = NSLock()
    private var sendAccumulator: TimeInterval = 0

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

    private func addBox(center: SCNVector3, size: SCNVector3, color: UIColor, climbable: Bool, support: Bool, emissive: UIColor? = nil, parent: SCNNode? = nil) {
        let box = SCNBox(width: CGFloat(size.x), height: CGFloat(size.y), length: CGFloat(size.z), chamferRadius: 0.08)
        box.materials = [material(color, emissive: emissive)]
        let node = SCNNode(geometry: box)
        node.position = center
        node.name = "surface"
        (parent ?? worldRoot).addChildNode(node)
        let pb = PlatformBox(center: center, size: size, climbable: climbable)
        if support { platforms.append(pb) }
        if climbable { climbBoxes.append(pb) }
    }

    private func addWall(center: SCNVector3, size: SCNVector3, color: UIColor) {
        addBox(center: center, size: size, color: color, climbable: true, support: false)
        walls.append(PlatformBox(center: center, size: size, climbable: true))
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
        scene.fogEndDistance = CGFloat(map.arenaHalf * 2.6)
        scene.fogDensityExponent = 1.6

        let half = map.arenaHalf
        let groundNode = SCNBox(width: CGFloat(half * 2 + 2), height: 0.4, length: CGFloat(half * 2 + 2), chamferRadius: 0.0)
        groundNode.materials = [material(map.ground, roughness: 0.95)]
        let ground = SCNNode(geometry: groundNode)
        ground.position = SCNVector3(0, -0.2, 0)
        ground.castsShadow = false
        worldRoot.addChildNode(ground)

        // Ground texture stripes (thin decorative slabs)
        for i in -3...3 {
            let stripe = SCNBox(width: CGFloat(half * 2), height: 0.012, length: 0.35, chamferRadius: 0)
            stripe.materials = [material(map.ground.withAlphaComponent(1).lighter(1.12), roughness: 0.95)]
            let sn = SCNNode(geometry: stripe)
            sn.position = SCNVector3(0, 0.008, Float(i) * half * 0.28)
            sn.castsShadow = false
            worldRoot.addChildNode(sn)
        }

        // Boundary walls (climbable, high enough to stop falling out)
        let wallHeight: Float = 6.0
        addWall(center: SCNVector3(half + 0.4, wallHeight / 2, 0), size: SCNVector3(0.8, wallHeight, half * 2 + 1.6), color: map.wall)
        addWall(center: SCNVector3(-half - 0.4, wallHeight / 2, 0), size: SCNVector3(0.8, wallHeight, half * 2 + 1.6), color: map.wall)
        addWall(center: SCNVector3(0, wallHeight / 2, half + 0.4), size: SCNVector3(half * 2 + 1.6, wallHeight, 0.8), color: map.wall)
        addWall(center: SCNVector3(0, wallHeight / 2, -half - 0.4), size: SCNVector3(half * 2 + 1.6, wallHeight, 0.8), color: map.wall)

        var rng = SeededRNG(seed: map.seed)
        let palette = map.palette
        let spawnZ = half - 4.5

        // Central tiered structure
        addBox(center: SCNVector3(0, 0.4, 0), size: SCNVector3(11, 0.8, 11), color: palette[0], climbable: true, support: true)
        addBox(center: SCNVector3(0, 2.5, 0), size: SCNVector3(5.5, 4.2, 5.5), color: palette[1], climbable: true, support: true)
        addBox(center: SCNVector3(0, 5.2, 0), size: SCNVector3(6.6, 1.3, 6.6), color: palette[2], climbable: true, support: true)
        addBox(center: SCNVector3(0, 6.4, 0), size: SCNVector3(2.2, 1.1, 2.2), color: palette[3], climbable: true, support: true)
        addBox(center: SCNVector3(0, 7.4, 0), size: SCNVector3(0.6, 1.0, 0.6), color: palette[4], climbable: true, support: true)
        // Spawn-side entry steps to the central tier
        addBox(center: SCNVector3(0, 0.2, 6.8), size: SCNVector3(3.0, 0.4, 1.4), color: palette[3], climbable: true, support: true)
        addBox(center: SCNVector3(0, 0.4, 6.1), size: SCNVector3(2.8, 0.8, 1.2), color: palette[4], climbable: true, support: true)

        // Spiral steps up the central tower side
        for i in 0..<7 {
            let top = 0.8 + Float(i + 1) * 0.58
            let ang = Float(i) * 0.85
            let cx = cosf(ang) * 4.4
            let cz = sinf(ang) * 4.4
            addBox(center: SCNVector3(cx, top / 2, cz), size: SCNVector3(2.2, top, 1.5), color: palette[(i + 1) % palette.count], climbable: true, support: true)
        }

        // Ring of big platforms + mid stepping islands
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
            if abs(x) < 4.0 && abs(z - spawnZ) < 4.5 { continue }
            addBox(center: SCNVector3(x, h / 2, z), size: SCNVector3(w, h, d), color: palette[i % palette.count], climbable: true, support: true)
            // Some upper ledges on top of ring platforms
            if i % 2 == 0 {
                let tw = w * 0.55
                addBox(center: SCNVector3(x + rng.float(-0.8, 0.8), h + 0.55, z + rng.float(-0.8, 0.8)),
                       size: SCNVector3(tw, 1.1, tw), color: palette[(i + 2) % palette.count], climbable: true, support: true)
            }
            // Bridge/stepping stones from center toward ring platform
            let steps = 3
            for s in 1...steps {
                let t = Float(s) / Float(steps + 1)
                let bx = x * t
                let bz = z * t
                let bh = Float(s) * (h / Float(steps + 1))
                let bw = rng.float(2.4, 3.2)
                if abs(bx) < 3.0 && abs(bz) < 3.0 { continue }
                addBox(center: SCNVector3(bx, bh / 2, bz), size: SCNVector3(bw, max(0.4, bh), 2.2),
                       color: palette[(i + s) % palette.count], climbable: true, support: true)
            }
        }

        // Mid ring islands between center and outer ring
        let midCount = 8
        let midRadius = half * 0.36
        for i in 0..<midCount {
            let ang = Float(i) / Float(midCount) * Float.pi * 2 + 0.35
            let x = cosf(ang) * midRadius + rng.float(-1.4, 1.4)
            let z = sinf(ang) * midRadius + rng.float(-1.4, 1.4)
            if abs(x) < 4.3 && abs(z) < 6.2 { continue }
            let h = rng.float(1.0, 2.8)
            let w = rng.float(2.4, 3.8)
            addBox(center: SCNVector3(x, h / 2, z), size: SCNVector3(w, h, w), color: palette[(i + 3) % palette.count], climbable: true, support: true)
        }

        // Tall climbable spires around the rim with rest ledges
        let spireCount = map.style == .sky ? 4 : 5
        for i in 0..<spireCount {
            let ang = Float(i) / Float(spireCount) * Float.pi * 2 + 0.5
            let r = half * rng.float(0.70, 0.84)
            let x = cosf(ang) * r
            let z = sinf(ang) * r
            if abs(x) < 5 && abs(z - spawnZ) < 5 { continue }
            let h = rng.float(7.0, 11.5)
            let w = rng.float(2.6, 3.6)
            addBox(center: SCNVector3(x, h / 2, z), size: SCNVector3(w, h, w), color: palette[(i + 2) % palette.count], climbable: true, support: true)
            for ledge in 1...3 {
                let ly = h * Float(ledge) / 4.0
                let la = Float(ledge) * 1.3 + Float(i)
                addBox(center: SCNVector3(x + cosf(la) * (w * 0.65), ly, z + sinf(la) * (w * 0.65)),
                       size: SCNVector3(1.8, 0.24, 1.8), color: palette[(i + ledge) % palette.count], climbable: true, support: true)
            }
        }

        // Outer small platforms near the wall
        let outerCount = 12
        for i in 0..<outerCount {
            let ang = Float(i) / Float(outerCount) * Float.pi * 2 + rng.float(-0.15, 0.15)
            let r = half - rng.float(3.2, 6.5)
            let x = cosf(ang) * r
            let z = sinf(ang) * r
            if abs(x) < 4.5 && abs(z - spawnZ) < 4.8 { continue }
            let w = rng.float(2.4, 4.2)
            let h = rng.float(0.8, 2.2)
            addBox(center: SCNVector3(x, h / 2, z), size: SCNVector3(w, h, w), color: palette[(i + 4) % palette.count], climbable: true, support: true)
        }

        // Deterministic extra challenge towers for larger maps
        if half > 34 {
            let extra = map.style == .sky ? 5 : 4
            for i in 0..<extra {
                let ang = Float(i) / Float(extra) * Float.pi * 2 + 0.9
                let r = half * 0.48
                let x = cosf(ang) * r
                let z = sinf(ang) * r
                if abs(x) < 5 && abs(z - spawnZ) < 5 { continue }
                let h = rng.float(5.0, 8.5)
                addBox(center: SCNVector3(x, h / 2, z), size: SCNVector3(2.4, h, 2.4), color: palette[(i + 1) % palette.count], climbable: true, support: true)
                addBox(center: SCNVector3(x, h + 0.4, z), size: SCNVector3(3.6, 0.8, 3.6), color: palette[(i + 5) % palette.count], climbable: true, support: true)
            }
        }

        buildScenery(map: map, half: half, spawnZ: spawnZ, rng: &rng)
        buildLights(map: map)
    }

    private func buildScenery(map: MapDefinition, half: Float, spawnZ: Float, rng: inout SeededRNG) {
        switch map.style {
        case .grove:
            let treeCount = 22
            for i in 0..<treeCount {
                let ang = Float(i) / Float(treeCount) * Float.pi * 2 + rng.float(-0.2, 0.2)
                let r = half * rng.float(0.72, 0.94)
                let x = cosf(ang) * r, z = sinf(ang) * r
                if abs(x) < 5 && abs(z - spawnZ) < 5 { continue }
                let th = rng.float(3.4, 6.2)
                let trunk = SCNCylinder(radius: CGFloat(rng.float(0.22, 0.40)), height: CGFloat(th))
                trunk.materials = [material(UIColor(red: 0.40, green: 0.25, blue: 0.14, alpha: 1))]
                let tn = SCNNode(geometry: trunk)
                tn.position = SCNVector3(x, th / 2, z)
                worldRoot.addChildNode(tn)
                let leaves = SCNSphere(radius: CGFloat(rng.float(1.5, 2.4)))
                leaves.segmentCount = 14
                leaves.materials = [material(UIColor(red: 0.14, green: 0.48 + CGFloat(rng.float(0, 0.14)), blue: 0.20, alpha: 1))]
                let ln = SCNNode(geometry: leaves)
                ln.position = SCNVector3(x, th + 0.6, z)
                ln.scale = SCNVector3(1.0, 1.2, 1.0)
                worldRoot.addChildNode(ln)
                let leaves2 = SCNSphere(radius: CGFloat(rng.float(1.0, 1.6)))
                leaves2.materials = [material(UIColor(red: 0.20, green: 0.60, blue: 0.26, alpha: 1))]
                let l2 = SCNNode(geometry: leaves2)
                l2.position = SCNVector3(x + rng.float(-0.8, 0.8), th + 1.8, z + rng.float(-0.8, 0.8))
                worldRoot.addChildNode(l2)
            }
            for _ in 0..<18 {
                let x = rng.float(-half * 0.92, half * 0.92)
                let z = rng.float(-half * 0.92, half * 0.92)
                if abs(x) < 7 && abs(z) < 7 { continue }
                if abs(x) < 4 && abs(z - spawnZ) < 4 { continue }
                let r = CGFloat(rng.float(0.35, 0.95))
                let bush = SCNSphere(radius: r)
                bush.materials = [material(UIColor(red: 0.16, green: 0.50, blue: 0.22, alpha: 1))]
                let bn = SCNNode(geometry: bush)
                bn.position = SCNVector3(x, Float(r) * 0.6, z)
                bn.scale = SCNVector3(1.2, 0.7, 1.2)
                worldRoot.addChildNode(bn)
            }
        case .canyon:
            for i in 0..<9 {
                let ang = Float(i) / 9.0 * Float.pi * 2 + rng.float(-0.18, 0.18)
                let r = half * rng.float(0.76, 0.94)
                let x = cosf(ang) * r, z = sinf(ang) * r
                if abs(x) < 6 && abs(z - spawnZ) < 6 { continue }
                let h = rng.float(4.0, 9.5)
                let w = rng.float(3.5, 7.0)
                addBox(center: SCNVector3(x, h / 2, z), size: SCNVector3(w, h, w * 0.8),
                       color: UIColor(red: 0.62, green: 0.28, blue: 0.18, alpha: 1), climbable: true, support: true)
                addBox(center: SCNVector3(x, h + 0.4, z), size: SCNVector3(w * 0.75, 0.8, w * 0.6),
                       color: map.palette[2], climbable: true, support: true)
            }
            for _ in 0..<14 {
                let x = rng.float(-half * 0.9, half * 0.9)
                let z = rng.float(-half * 0.9, half * 0.9)
                if abs(x) < 8 && abs(z) < 8 { continue }
                let h = rng.float(1.4, 3.2)
                let cactus = SCNCapsule(capRadius: 0.26, height: CGFloat(h))
                cactus.materials = [material(UIColor(red: 0.20, green: 0.48, blue: 0.26, alpha: 1))]
                let cn = SCNNode(geometry: cactus)
                cn.position = SCNVector3(x, h / 2, z)
                worldRoot.addChildNode(cn)
            }
            for _ in 0..<16 {
                let x = rng.float(-half * 0.92, half * 0.92)
                let z = rng.float(-half * 0.92, half * 0.92)
                if abs(x) < 6 && abs(z) < 6 { continue }
                let r = CGFloat(rng.float(0.4, 1.1))
                let rock = SCNSphere(radius: r)
                rock.materials = [material(UIColor(red: 0.48, green: 0.28, blue: 0.22, alpha: 1))]
                let rn = SCNNode(geometry: rock)
                rn.position = SCNVector3(x, Float(r) * 0.55, z)
                rn.scale = SCNVector3(1.3, 0.75, 1.1)
                worldRoot.addChildNode(rn)
            }
        case .frost:
            for i in 0..<20 {
                let ang = Float(i) / 20.0 * Float.pi * 2 + rng.float(-0.2, 0.2)
                let r = half * rng.float(0.72, 0.94)
                let x = cosf(ang) * r, z = sinf(ang) * r
                if abs(x) < 5 && abs(z - spawnZ) < 5 { continue }
                let th = rng.float(3.2, 5.4)
                let trunk = SCNCylinder(radius: 0.18, height: CGFloat(th))
                trunk.materials = [material(UIColor(red: 0.42, green: 0.27, blue: 0.18, alpha: 1))]
                let tn = SCNNode(geometry: trunk)
                tn.position = SCNVector3(x, th / 2, z)
                worldRoot.addChildNode(tn)
                for tier in 0..<3 {
                    let cone = SCNCone(topRadius: 0.05, bottomRadius: CGFloat(1.5 - Float(tier) * 0.35), height: CGFloat(1.6))
                    cone.materials = [material(UIColor(red: 0.12, green: 0.40, blue: 0.28, alpha: 1))]
                    let cn = SCNNode(geometry: cone)
                    cn.position = SCNVector3(x, th - 1.1 + Float(tier) * 0.95, z)
                    worldRoot.addChildNode(cn)
                }
            }
            for i in 0..<12 {
                let ang = Float(i) / 12.0 * Float.pi * 2 + 0.3
                let r = half * rng.float(0.55, 0.88)
                let x = cosf(ang) * r, z = sinf(ang) * r
                if abs(x) < 5 && abs(z - spawnZ) < 5 { continue }
                let h = rng.float(2.5, 6.5)
                let crystal = SCNCone(topRadius: 0.08, bottomRadius: 0.8, height: CGFloat(h))
                crystal.materials = [material(UIColor(red: 0.66, green: 0.88, blue: 1.0, alpha: 1), roughness: 0.15, emissive: UIColor(red: 0.10, green: 0.20, blue: 0.32, alpha: 1))]
                let cn = SCNNode(geometry: crystal)
                cn.position = SCNVector3(x, h / 2, z)
                cn.eulerAngles = SCNVector3(rng.float(-0.2, 0.2), rng.float(0, 6.28), rng.float(-0.2, 0.2))
                worldRoot.addChildNode(cn)
            }
        case .neon:
            for i in 0..<16 {
                let ang = Float(i) / 16.0 * Float.pi * 2 + rng.float(-0.1, 0.1)
                let r = half * rng.float(0.62, 0.95)
                let x = cosf(ang) * r, z = sinf(ang) * r
                if abs(x) < 6 && abs(z) < 6 { continue }
                if abs(x) < 4 && abs(z - spawnZ) < 5 { continue }
                let h = rng.float(3.0, 10.0)
                let col = map.palette[(i + 1) % map.palette.count]
                let pillar = SCNCylinder(radius: CGFloat(rng.float(0.25, 0.6)), height: CGFloat(h))
                pillar.materials = [material(UIColor(red: 0.10, green: 0.10, blue: 0.16, alpha: 1), emissive: col)]
                let pn = SCNNode(geometry: pillar)
                pn.position = SCNVector3(x, h / 2, z)
                worldRoot.addChildNode(pn)
                let ring = SCNTorus(ringRadius: CGFloat(rng.float(0.9, 1.8)), pipeRadius: 0.07)
                ring.materials = [material(col, emissive: col)]
                let rn = SCNNode(geometry: ring)
                rn.position = SCNVector3(x, h + 0.7, z)
                rn.eulerAngles = SCNVector3(1.1, Float(i), 0.2)
                rn.runAction(SCNAction.repeatForever(SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 6)))
                worldRoot.addChildNode(rn)
            }
            // Floating glowing cubes
            for i in 0..<14 {
                let a = Float(i) * 1.7
                let r = half * rng.float(0.35, 0.8)
                let x = cosf(a) * r, z = sinf(a) * r
                let y = rng.float(4.5, 11.0)
                let s = rng.float(0.45, 0.95)
                let col = map.palette[i % map.palette.count]
                let cube = SCNBox(width: CGFloat(s), height: CGFloat(s), length: CGFloat(s), chamferRadius: 0.05)
                cube.materials = [material(col, roughness: 0.3, emissive: col)]
                let cn = SCNNode(geometry: cube)
                cn.position = SCNVector3(x, y, z)
                cn.eulerAngles = SCNVector3(a, a * 0.7, a * 0.3)
                cn.runAction(SCNAction.repeatForever(SCNAction.rotateBy(x: 0.4, y: 0.7, z: 0.2, duration: 5)))
                worldRoot.addChildNode(cn)
            }
        case .sky:
            // Distant cloud clusters
            for i in 0..<18 {
                let a = Float(i) / 18.0 * Float.pi * 2 + rng.float(-0.15, 0.15)
                let r = half * rng.float(0.85, 1.25)
                let x = cosf(a) * r, z = sinf(a) * r
                let y = rng.float(7.0, 15.0)
                let puff = SCNSphere(radius: CGFloat(rng.float(1.2, 2.6)))
                puff.segmentCount = 10
                puff.materials = [material(UIColor(white: 1.0, alpha: 0.88))]
                let pn = SCNNode(geometry: puff)
                pn.position = SCNVector3(x, y, z)
                pn.scale = SCNVector3(1.6, 0.7, 1.2)
                pn.castsShadow = false
                worldRoot.addChildNode(pn)
            }
            // Floating decorative rocks below the rim
            for i in 0..<12 {
                let a = Float(i) / 12.0 * Float.pi * 2 + 0.2
                let r = half * rng.float(0.4, 0.9)
                let x = cosf(a) * r, z = sinf(a) * r
                let y = rng.float(-5.0, -1.5)
                let rock = SCNSphere(radius: CGFloat(rng.float(0.8, 2.2)))
                rock.materials = [material(UIColor(red: 0.44, green: 0.42, blue: 0.46, alpha: 1))]
                let rn = SCNNode(geometry: rock)
                rn.position = SCNVector3(x, y, z)
                rn.scale = SCNVector3(1.3, 0.9, 1.2)
                worldRoot.addChildNode(rn)
            }
        }
    }

    private func buildLights(map: MapDefinition) {
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.color = UIColor(white: map.style == .neon ? 0.45 : 0.66, alpha: 1)
        ambient.intensity = map.style == .neon ? 520 : 760
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        worldRoot.addChildNode(ambientNode)

        let sun = SCNLight()
        sun.type = .directional
        sun.color = map.style == .neon ? UIColor(red: 0.78, green: 0.64, blue: 1.0, alpha: 1) : UIColor(red: 1.0, green: 0.96, blue: 0.88, alpha: 1)
        sun.intensity = map.style == .neon ? 850 : 1200
        sun.castsShadow = true
        sun.shadowMode = .deferred
        sun.shadowSampleCount = 8
        sun.shadowRadius = 4
        sun.shadowMapSize = CGSize(width: 2048, height: 2048)
        sun.automaticallyAdjustsShadowProjection = true
        sun.maximumShadowDistance = CGFloat(map.arenaHalf * 2.4)
        let sunNode = SCNNode()
        sunNode.light = sun
        sunNode.eulerAngles = SCNVector3(-Float.pi / 3, Float.pi / 5, 0)
        worldRoot.addChildNode(sunNode)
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
        crest.position = SCNVector3(0, 1.86, 0.02)
        crest.scale = SCNVector3(0.75, 1.1, 1.3)
        rig.head.addChildNode(crest)

        // Brow ridge
        let browGeo = SCNBox(width: 0.52, height: 0.13, length: 0.24, chamferRadius: 0.06)
        browGeo.materials = [furDark]
        let brow = SCNNode(geometry: browGeo)
        brow.position = SCNVector3(0, 1.73, -0.20)
        brow.eulerAngles = SCNVector3(-0.15, 0, 0)
        rig.head.addChildNode(brow)

        // Muzzle
        let muzzleGeo = SCNSphere(radius: 0.22)
        muzzleGeo.segmentCount = 16
        muzzleGeo.materials = [skin]
        let muzzle = SCNNode(geometry: muzzleGeo)
        muzzle.position = SCNVector3(0, 1.50, -0.24)
        muzzle.scale = SCNVector3(1.25, 0.82, 0.72)
        rig.head.addChildNode(muzzle)

        // Nose / nostrils
        let noseGeo = SCNSphere(radius: 0.09)
        noseGeo.materials = [skinDark]
        let nose = SCNNode(geometry: noseGeo)
        nose.position = SCNVector3(0, 1.55, -0.40)
        nose.scale = SCNVector3(1.55, 0.72, 0.75)
        rig.head.addChildNode(nose)
        for side in [-1.0, 1.0] as [Float] {
            let nostril = SCNNode(geometry: SCNSphere(radius: 0.033))
            nostril.geometry?.materials = [black]
            nostril.position = SCNVector3(0.055 * side, 1.55, -0.455)
            nostril.scale = SCNVector3(1.0, 0.8, 0.5)
            rig.head.addChildNode(nostril)
        }

        // Mouth line
        let mouthGeo = SCNCapsule(capRadius: 0.022, height: 0.30)
        mouthGeo.materials = [skinDark]
        rig.mouth.geometry = mouthGeo
        rig.mouth.position = SCNVector3(0, 1.40, -0.40)
        rig.mouth.eulerAngles = SCNVector3(0, 0, Float.pi / 2)
        rig.mouth.scale = SCNVector3(1, 1, 0.65)
        rig.head.addChildNode(rig.mouth)

        // Eyes under the brow
        for side in [-1.0, 1.0] as [Float] {
            let eyeSocket = SCNNode(geometry: SCNSphere(radius: 0.105))
            eyeSocket.geometry?.materials = [furDark]
            eyeSocket.position = SCNVector3(0.13 * side, 1.66, -0.235)
            eyeSocket.scale = SCNVector3(1.0, 0.9, 0.7)
            rig.head.addChildNode(eyeSocket)

            let eyeWhite = SCNNode(geometry: SCNSphere(radius: 0.078))
            eyeWhite.geometry?.materials = [white]
            eyeWhite.position = SCNVector3(0.13 * side, 1.665, -0.275)
            eyeWhite.scale = SCNVector3(1.0, 0.84, 0.55)
            rig.head.addChildNode(eyeWhite)

            let irisNode = SCNNode(geometry: SCNSphere(radius: 0.047))
            irisNode.geometry?.materials = [iris]
            irisNode.position = SCNVector3(0.13 * side, 1.665, -0.315)
            irisNode.scale = SCNVector3(1.0, 0.9, 0.45)
            rig.head.addChildNode(irisNode)

            let pupilNode = SCNNode(geometry: SCNSphere(radius: 0.028))
            pupilNode.geometry?.materials = [black]
            pupilNode.position = SCNVector3(0.13 * side, 1.665, -0.335)
            pupilNode.scale = SCNVector3(1.0, 0.92, 0.4)
            rig.head.addChildNode(pupilNode)

            // Ears
            let ear = SCNNode(geometry: SCNSphere(radius: 0.105))
            ear.geometry?.materials = [fur]
            ear.position = SCNVector3(0.33 * side, 1.63, 0.0)
            ear.scale = SCNVector3(0.55, 1.0, 0.85)
            rig.head.addChildNode(ear)
            let earInner = SCNNode(geometry: SCNSphere(radius: 0.062))
            earInner.geometry?.materials = [skinDark]
            earInner.position = SCNVector3(0.37 * side, 1.63, -0.02)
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
        resetRound()
    }

    func endMultiplayer() {
        multiplayer?.onPacket = nil
        multiplayer?.onPeerDisconnected = nil
        multiplayer = nil
        multiplayerActive = false
        multiplayerHost = false
        onlineCode = ""
        clearRemotePlayers()
        resetRound()
    }

    private func enqueuePacket(_ packet: [String: Any]) {
        lock.lock()
        pendingPackets.append(packet)
        lock.unlock()
    }

    private func removeRemotePlayer(id: String) {
        lock.lock()
        if let rp = remotePlayers.removeValue(forKey: id) {
            rp.root.removeFromParentNode()
        }
        lock.unlock()
    }

    private func consumePackets(time: TimeInterval) {
        lock.lock()
        let packets = pendingPackets
        pendingPackets.removeAll()
        lock.unlock()
        guard !packets.isEmpty else { return }
        let myID = multiplayer?.myName ?? ""
        for pkt in packets {
            let type = (pkt["type"] as? String) ?? "state"
            if type == "state" {
                guard let id = pkt["id"] as? String, id != myID else { continue }
                let name = (pkt["name"] as? String) ?? id
                let x = (pkt["x"] as? NSNumber)?.floatValue ?? 0
                let y = (pkt["y"] as? NSNumber)?.floatValue ?? 0
                let z = (pkt["z"] as? NSNumber)?.floatValue ?? 0
                let ry = (pkt["yaw"] as? NSNumber)?.floatValue ?? 0
                let isIt = (pkt["isIt"] as? Bool) ?? ((pkt["isIt"] as? NSNumber)?.boolValue ?? false)
                let target = SCNVector3(x, y, z)
                if var rp = remotePlayers[id] {
                    rp.targetPos = target
                    rp.targetYaw = ry
                    rp.isIt = isIt
                    rp.lastSeen = time
                    remotePlayers[id] = rp
                } else {
                    let rig = makeGorillaRig(color: UIColor(red: 0.42, green: 0.30, blue: 0.22, alpha: 1))
                    rig.root.position = target
                    remoteRoot.addChildNode(rig.root)
                    remotePlayers[id] = RemotePlayer(id: id, name: name, root: rig.root, rig: rig,
                                                     pos: target, targetPos: target, yaw: ry, targetYaw: ry,
                                                     isIt: isIt, lastSeen: time)
                }
            } else if type == "leave" {
                guard let id = pkt["id"] as? String, let rp = remotePlayers.removeValue(forKey: id) else { continue }
                rp.root.removeFromParentNode()
            } else if type == "tag" {
                guard let targetID = pkt["target"] as? String else { continue }
                let senderID = (pkt["id"] as? String) ?? ""
                tagCooldown = 1.2
                if targetID == myID {
                    playerIsIt = true
                    message = "You're IT! Tag someone."
                    if var sender = remotePlayers[senderID] {
                        sender.isIt = false
                        remotePlayers[senderID] = sender
                    }
                } else if var target = remotePlayers[targetID] {
                    target.isIt = true
                    remotePlayers[targetID] = target
                    if senderID == myID {
                        playerIsIt = false
                    }
                }
            }
        }
        for (_, rp) in remotePlayers {
            rp.rig.itMarker.isHidden = !rp.isIt
        }
    }

    private func sendLocalState() {
        guard let mp = multiplayer, multiplayerActive else { return }
        let packet: [String: Any] = [
            "type": "state",
            "id": mp.myName,
            "name": mp.myName,
            "x": playerPos.x,
            "y": playerPos.y - eyeHeight,
            "z": playerPos.z,
            "yaw": yaw,
            "isIt": playerIsIt
        ]
        mp.send(packet, reliable: false)
    }

    private func updateMultiplayerGame(dt: Float, time: TimeInterval) {
        consumePackets(time: time)
        let lerp = min(1.0, dt * 12.0)
        for key in Array(remotePlayers.keys) {
            guard var rp = remotePlayers[key] else { continue }
            rp.pos.x += (rp.targetPos.x - rp.pos.x) * lerp
            rp.pos.y += (rp.targetPos.y - rp.pos.y) * lerp
            rp.pos.z += (rp.targetPos.z - rp.pos.z) * lerp
            var dyaw = rp.targetYaw - rp.yaw
            while dyaw > Float.pi { dyaw -= Float.pi * 2 }
            while dyaw < -Float.pi { dyaw += Float.pi * 2 }
            rp.yaw += dyaw * lerp
            rp.root.position = rp.pos
            rp.root.eulerAngles = SCNVector3(0, rp.yaw, 0)
            let moving = vDistXZ(rp.pos, rp.targetPos) > 0.15
            animateGorilla(rp.rig, moving: moving, time: time, phase: 0.7)
            rp.rig.itMarker.isHidden = !rp.isIt
            remotePlayers[key] = rp
        }

        // Local tag against remote players
        if tagCooldown <= 0 {
            let playerFeet = SCNVector3(playerPos.x, playerPos.y - eyeHeight, playerPos.z)
            if playerIsIt {
                for (id, rp) in remotePlayers where !rp.isIt {
                    if vDistXZ(playerFeet, rp.targetPos) < 1.55 {
                        let packet: [String: Any] = ["type": "tag", "id": multiplayer?.myName ?? "", "target": id]
                        multiplayer?.send(packet, reliable: true)
                        playerIsIt = false
                        tags += 1
                        tagCooldown = 1.3
                        message = "Tagged \(rp.name)! Run!"
                        break
                    }
                }
            }
        }

        sendAccumulator += Double(dt)
        if sendAccumulator >= 0.05 {
            sendAccumulator = 0
            sendLocalState()
        }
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
        cameraNode.position = playerPos
        cameraNode.eulerAngles = SCNVector3(pitch, yaw, 0)
    }

    // MARK: - Frame update

    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        lock.lock()
        let isRunning = running
        let rawDt = lastTime == 0 ? 1.0 / 60.0 : time - lastTime
        let dt: Float = Float(min(max(rawDt, 0.0), 0.05))
        let lookDX = input.lookDX
        let lookDY = input.lookDY
        let move = input.move
        let jump = input.jump
        let grip = input.grip
        input.lookDX = 0
        input.lookDY = 0
        input.jump = false
        if isRunning { lastTime = time }
        lock.unlock()

        guard isRunning else { return }

        yaw -= Float(lookDX) * 0.0065
        pitch -= Float(lookDY) * 0.0045
        pitch = max(-1.15, min(1.15, pitch))

        let cy = cosf(yaw), sy = sinf(yaw)
        let cp = cosf(pitch), sp = sinf(pitch)
        let forwardFlat = SCNVector3(-sy, 0, -cy)
        let rightFlat = SCNVector3(cy, 0, -sy)
        let lookDir = SCNVector3(-sy * cp, sp, -cy * cp)

        let mx = Float(move.x)
        let my = Float(move.y)
        let wish = SCNVector3(rightFlat.x * mx + forwardFlat.x * my, 0, rightFlat.z * mx + forwardFlat.z * my)

        // Grip raycast
        var gripping = false
        if grip {
            var best: Float = 3.4
            for box in climbBoxes where box.climbable {
                if let d = rayBoxDistance(origin: playerPos, dir: lookDir, box: box, maxDistance: best) {
                    if d < best { best = d; gripping = true }
                }
            }
        }
        grippingFrame = gripping

        var feetY = playerPos.y - eyeHeight

        if gripping {
            let climbSpeed: Float = 4.4
            var nx = playerPos.x + rightFlat.x * mx * climbSpeed * dt
            var nz = playerPos.z + rightFlat.z * mx * climbSpeed * dt
            nx = max(-(arenaHalf - 0.5), min(arenaHalf - 0.5, nx))
            nz = max(-(arenaHalf - 0.5), min(arenaHalf - 0.5, nz))
            nx = resolveX(oldX: playerPos.x, newX: nx, z: playerPos.z, feetY: feetY)
            nz = resolveZ(oldZ: playerPos.z, newZ: nz, x: nx, feetY: feetY)
            playerPos.x = nx
            playerPos.z = nz
            feetY += my * climbSpeed * dt
            feetY = max(0, min(16.0, feetY))
            playerPos.y = feetY + eyeHeight
            vx = 0; vy = 0; vz = 0
            grounded = false
        } else {
            let runSpeed: Float = 6.6
            let targetVX = wish.x * runSpeed
            let targetVZ = wish.z * runSpeed
            let accel: Float = grounded ? 14.0 : 5.0
            let blend = min(1.0, dt * accel)
            vx += (targetVX - vx) * blend
            vz += (targetVZ - vz) * blend
            if jump && grounded {
                vy = 8.1
                grounded = false
            }
            vy -= gravity * dt
            if vy < -30 { vy = -30 }

            let oldFeet = feetY
            // X
            var nx = playerPos.x + vx * dt
            nx = max(-(arenaHalf - 0.5), min(arenaHalf - 0.5, nx))
            nx = resolveX(oldX: playerPos.x, newX: nx, z: playerPos.z, feetY: oldFeet)
            // Z
            var nz = playerPos.z + vz * dt
            nz = max(-(arenaHalf - 0.5), min(arenaHalf - 0.5, nz))
            nz = resolveZ(oldZ: playerPos.z, newZ: nz, x: nx, feetY: oldFeet)

            // Y / support / ceiling
            var newFeet = oldFeet + vy * dt
            var support: Float = 0 // ground
            for box in platforms {
                if horizontalOverlap(x: nx, z: nz, radius: playerRadius, box: box) {
                    if box.top <= oldFeet + stepHeight + 0.02 && box.top > support {
                        support = box.top
                    }
                }
            }
            var landing = false
            var finalFeet = newFeet
            if vy <= 0 {
                if newFeet <= support + 0.001 && oldFeet >= support - 0.18 {
                    finalFeet = support
                    vy = 0
                    landing = true
                } else if grounded && support > oldFeet && support - oldFeet <= stepHeight {
                    finalFeet = support
                    vy = 0
                    landing = true
                } else if newFeet <= 0 {
                    finalFeet = 0
                    vy = 0
                    landing = true
                }
                if finalFeet < 0 { finalFeet = 0 }
            } else {
                for box in platforms {
                    if horizontalOverlap(x: nx, z: nz, radius: playerRadius, box: box) {
                        let headOld = oldFeet + playerHeight
                        let headNew = finalFeet + playerHeight
                        if headOld <= box.bottom + 0.05 && headNew > box.bottom && oldFeet < box.bottom {
                            finalFeet = box.bottom - playerHeight
                            vy = 0
                        }
                    }
                }
            }
            newFeet = finalFeet
            if landing {
                grounded = true
            } else {
                grounded = false
            }
            playerPos = SCNVector3(nx, max(0, newFeet) + eyeHeight, nz)
            feetY = max(0, newFeet)
        }

        tagCooldown = max(0, tagCooldown - Double(dt))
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
        applyCamera()
        animateHands(dt: dt, moving: vLenXZ(SCNVector3(vx, 0, vz)) > 0.5, gripping: gripping, time: time)
        hudAccumulator += Double(dt)
        if hudAccumulator >= 0.10 {
            hudAccumulator = 0
            publishHUD(force: false, gripping: gripping)
        }
    }

    private func updateBots(dt: Float, time: TimeInterval) {
        let playerFeet = SCNVector3(playerPos.x, playerPos.y - eyeHeight, playerPos.z)
        let itIndex = bots.firstIndex(where: { $0.isIt })

        for i in bots.indices {
            let pos = bots[i].pos
            var wish = SCNVector3(0, 0, 0)
            var speed = bots[i].speed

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
                speed = 4.3
            } else if playerIsIt {
                let delta = vSub(pos, playerFeet)
                let n = vLenXZ(delta)
                if n > 0.05 { wish = SCNVector3(delta.x / n, 0, delta.z / n) }
                speed = 3.9
            } else if let itIndex = itIndex {
                let threat = bots[itIndex].pos
                let delta = vSub(pos, threat)
                let n = vLenXZ(delta)
                if n < 7.0 && n > 0.05 {
                    let side: Float = (i % 2 == 0) ? 0.38 : -0.38
                    wish = SCNVector3(delta.x / n - delta.z / n * side, 0, delta.z / n + delta.x / n * side)
                    let wn = max(0.001, vLenXZ(wish))
                    wish = SCNVector3(wish.x / wn, 0, wish.z / wn)
                    speed = 4.0
                } else {
                    if vDistXZ(pos, bots[i].wanderTarget) < 0.9 {
                        bots[i].wanderTarget = SCNVector3(
                            Float.random(in: (-arenaHalf + 2)...(arenaHalf - 2)),
                            0,
                            Float.random(in: (-arenaHalf + 2)...(arenaHalf - 2))
                        )
                    }
                    let delta = vSub(bots[i].wanderTarget, pos)
                    let n = vLenXZ(delta)
                    if n > 0.05 { wish = SCNVector3(delta.x / n, 0, delta.z / n) }
                    speed = 2.0
                }
            }

            var nx = pos.x + wish.x * speed * dt
            var nz = pos.z + wish.z * speed * dt
            let limit = arenaHalf - 1.0
            nx = max(-limit, min(limit, nx))
            nz = max(-limit, min(limit, nz))
            // Horizontal collision for bots: if blocked, try sliding or stop.
            let oldFeet = pos.y
            var blocked = false
            for box in platforms {
                if !horizontalOverlap(x: nx, z: nz, radius: 0.42, box: box) { continue }
                if box.top > oldFeet + stepHeight && box.bottom < oldFeet + 1.55 {
                    blocked = true
                    break
                }
            }
            if blocked {
                // try sliding along X or Z
                var slideX = pos.x + wish.x * speed * dt
                var slideZ = pos.z + wish.z * speed * dt
                slideX = max(-limit, min(limit, slideX))
                slideZ = max(-limit, min(limit, slideZ))
                var xBlocked = false, zBlocked = false
                for box in platforms where box.top > oldFeet + stepHeight && box.bottom < oldFeet + 1.55 {
                    if horizontalOverlap(x: slideX, z: pos.z, radius: 0.42, box: box) { xBlocked = true }
                    if horizontalOverlap(x: pos.x, z: slideZ, radius: 0.42, box: box) { zBlocked = true }
                }
                if !xBlocked { nx = slideX; nz = pos.z }
                else if !zBlocked { nx = pos.x; nz = slideZ }
                else { nx = pos.x; nz = pos.z }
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
            gameOver: gameOver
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
