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

private func vAdd(_ a: SCNVector3, _ b: SCNVector3) -> SCNVector3 {
    SCNVector3(a.x + b.x, a.y + b.y, a.z + b.z)
}

private func vSub(_ a: SCNVector3, _ b: SCNVector3) -> SCNVector3 {
    SCNVector3(a.x - b.x, a.y - b.y, a.z - b.z)
}

private func vScale(_ a: SCNVector3, _ s: Float) -> SCNVector3 {
    SCNVector3(a.x * s, a.y * s, a.z * s)
}

private func vLenXZ(_ a: SCNVector3) -> Float {
    sqrtf(a.x * a.x + a.z * a.z)
}

private func vDistXZ(_ a: SCNVector3, _ b: SCNVector3) -> Float {
    let dx = a.x - b.x
    let dz = a.z - b.z
    return sqrtf(dx * dx + dz * dz)
}

private struct PlatformBox {
    let center: SCNVector3
    let size: SCNVector3
    var top: Float { center.y + size.y * 0.5 }
    var halfX: Float { size.x * 0.5 }
    var halfZ: Float { size.z * 0.5 }
}

private struct Bot {
    let root: SCNNode
    var pos: SCNVector3              // feet position
    var isIt: Bool
    var cooldown: TimeInterval
    var wanderTarget: SCNVector3
    var speed: Float
    var name: String
}

final class GameController: NSObject, ObservableObject, SCNSceneRendererDelegate {
    let scene = SCNScene()
    let cameraNode = SCNNode()
    private let handsNode = SCNNode()
    private let leftHand = SCNNode()
    private let rightHand = SCNNode()
    private let leftArm = SCNNode()
    private let rightArm = SCNNode()

    @Published var hud = GameHUD()

    private var platforms: [PlatformBox] = []
    private var climbBoxes: [PlatformBox] = []
    private var bots: [Bot] = []

    private let arenaHalf: Float = 18
    private let eyeHeight: Float = 1.6

    private var playerPos = SCNVector3(0, 1.6, 14.5)
    private var vx: Float = 0
    private var vy: Float = 0
    private var vz: Float = 0
    private var yaw: Float = 0
    private var pitch: Float = 0
    private var grounded = true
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

    private struct Input {
        var move = CGPoint.zero       // x right, y forward
        var lookDX: CGFloat = 0
        var lookDY: CGFloat = 0
        var jump = false
        var grip = false
    }
    private var input = Input()
    private let lock = NSLock()

    override init() {
        super.init()
        scene.background.contents = UIColor(red: 0.55, green: 0.80, blue: 0.98, alpha: 1)
        buildArena()
        buildCameraAndHands()
        buildBots()
        resetRound()
    }

    // MARK: - Scene construction

    private func material(_ color: UIColor, roughness: CGFloat = 0.85) -> SCNMaterial {
        let m = SCNMaterial()
        m.diffuse.contents = color
        m.roughness.contents = NSNumber(value: Double(roughness))
        m.metalness.contents = NSNumber(value: 0.0)
        return m
    }

    private func addBox(center: SCNVector3, size: SCNVector3, color: UIColor, climbable: Bool, support: Bool) {
        let box = SCNBox(width: CGFloat(size.x), height: CGFloat(size.y), length: CGFloat(size.z), chamferRadius: 0.08)
        box.materials = [material(color)]
        let node = SCNNode(geometry: box)
        node.position = center
        node.name = "surface"
        scene.rootNode.addChildNode(node)
        let pb = PlatformBox(center: center, size: size)
        if support { platforms.append(pb) }
        if climbable { climbBoxes.append(pb) }
    }

    private func buildArena() {
        // Ground
        addBox(center: SCNVector3(0, -0.2, 0), size: SCNVector3(arenaHalf * 2 + 2, 0.4, arenaHalf * 2 + 2),
               color: UIColor(red: 0.32, green: 0.62, blue: 0.36, alpha: 1), climbable: false, support: false)

        // Boundary walls (climbable but outside the movement clamp)
        let wallColor = UIColor(red: 0.18, green: 0.48, blue: 0.32, alpha: 1)
        addBox(center: SCNVector3(arenaHalf + 0.3, 2.0, 0), size: SCNVector3(0.6, 4.0, arenaHalf * 2), color: wallColor, climbable: true, support: false)
        addBox(center: SCNVector3(-arenaHalf - 0.3, 2.0, 0), size: SCNVector3(0.6, 4.0, arenaHalf * 2), color: wallColor, climbable: true, support: false)
        addBox(center: SCNVector3(0, 2.0, arenaHalf + 0.3), size: SCNVector3(arenaHalf * 2, 4.0, 0.6), color: wallColor, climbable: true, support: false)
        addBox(center: SCNVector3(0, 2.0, -arenaHalf - 0.3), size: SCNVector3(arenaHalf * 2, 4.0, 0.6), color: wallColor, climbable: true, support: false)

        let colors: [UIColor] = [
            UIColor(red: 0.95, green: 0.55, blue: 0.30, alpha: 1),
            UIColor(red: 0.38, green: 0.62, blue: 0.95, alpha: 1),
            UIColor(red: 0.88, green: 0.36, blue: 0.58, alpha: 1),
            UIColor(red: 0.96, green: 0.82, blue: 0.28, alpha: 1),
            UIColor(red: 0.62, green: 0.45, blue: 0.90, alpha: 1),
            UIColor(red: 0.30, green: 0.78, blue: 0.76, alpha: 1)
        ]

        // Main platforms: center, left, right, back
        addBox(center: SCNVector3(0, 0.3, 0), size: SCNVector3(6.5, 0.6, 6.5), color: colors[0], climbable: true, support: true)
        addBox(center: SCNVector3(-7.5, 0.8, -4.5), size: SCNVector3(4.5, 1.6, 4.5), color: colors[1], climbable: true, support: true)
        addBox(center: SCNVector3(7.8, 1.2, -6.0), size: SCNVector3(4.5, 2.4, 4.5), color: colors[2], climbable: true, support: true)
        addBox(center: SCNVector3(0, 1.6, -11.5), size: SCNVector3(9.0, 3.2, 3.0), color: colors[3], climbable: true, support: true)
        addBox(center: SCNVector3(-10.0, 1.2, 6.5), size: SCNVector3(5.0, 2.4, 4.2), color: colors[4], climbable: true, support: true)
        addBox(center: SCNVector3(9.5, 0.9, 6.5), size: SCNVector3(5.0, 1.8, 4.2), color: colors[5], climbable: true, support: true)
        addBox(center: SCNVector3(-13.5, 2.0, -12.5), size: SCNVector3(3.2, 4.0, 3.2), color: colors[2], climbable: true, support: true)
        addBox(center: SCNVector3(13.5, 2.0, 12.5), size: SCNVector3(3.2, 4.0, 3.2), color: colors[1], climbable: true, support: true)
        addBox(center: SCNVector3(0, 0.45, 12.0), size: SCNVector3(5.0, 0.9, 3.5), color: colors[0], climbable: true, support: true)

        // Trees and scenery
        let treeSpots: [(Float, Float)] = [
            (-14, 1), (-14.5, 12), (14, -2), (14.5, 10), (-4, 15.5),
            (4, -15.5), (-13, -6), (12.5, 13.5)
        ]
        for (tx, tz) in treeSpots {
            let trunk = SCNCylinder(radius: 0.22, height: 3.4)
            trunk.materials = [material(UIColor(red: 0.42, green: 0.27, blue: 0.15, alpha: 1))]
            let trunkNode = SCNNode(geometry: trunk)
            trunkNode.position = SCNVector3(tx, 1.7, tz)
            scene.rootNode.addChildNode(trunkNode)

            let leaves = SCNSphere(radius: 1.35)
            leaves.segmentCount = 12
            leaves.materials = [material(UIColor(red: 0.18, green: 0.55, blue: 0.22, alpha: 1))]
            let leavesNode = SCNNode(geometry: leaves)
            leavesNode.position = SCNVector3(tx, 4.1, tz)
            leavesNode.scale = SCNVector3(1.0, 1.25, 1.0)
            scene.rootNode.addChildNode(leavesNode)
        }

        // Floating bananas (decorative)
        let bananaSpots: [(Float, Float, Float)] = [
            (0, 2.4, 0), (-7.5, 2.6, -4.5), (7.8, 3.4, -6), (0, 4.2, -11.5)
        ]
        for (bx, by, bz) in bananaSpots {
            let torus = SCNTorus(ringRadius: 0.38, pipeRadius: 0.12)
            torus.materials = [material(UIColor(red: 0.98, green: 0.86, blue: 0.22, alpha: 1))]
            let node = SCNNode(geometry: torus)
            node.position = SCNVector3(bx, by, bz)
            node.eulerAngles = SCNVector3(1.1, 0.4, 0.2)
            let spin = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 8)
            node.runAction(SCNAction.repeatForever(spin))
            scene.rootNode.addChildNode(node)
        }

        // Lights
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.color = UIColor(white: 0.62, alpha: 1)
        ambient.intensity = 700
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)

        let sun = SCNLight()
        sun.type = .directional
        sun.color = UIColor(white: 1.0, alpha: 1)
        sun.intensity = 1100
        sun.castsShadow = false
        let sunNode = SCNNode()
        sunNode.light = sun
        sunNode.eulerAngles = SCNVector3(-Float.pi / 3, Float.pi / 5, 0)
        scene.rootNode.addChildNode(sunNode)
    }

    private func makeHandNode(color: UIColor, radius: CGFloat) -> SCNNode {
        let sphere = SCNSphere(radius: radius)
        sphere.segmentCount = 16
        sphere.materials = [material(color, roughness: 0.95)]
        let node = SCNNode(geometry: sphere)
        return node
    }

    private func buildCameraAndHands() {
        let camera = SCNCamera()
        camera.fieldOfView = 96
        camera.zNear = 0.03
        camera.zFar = 140
        cameraNode.camera = camera
        cameraNode.position = playerPos
        scene.rootNode.addChildNode(cameraNode)

        handsNode.position = SCNVector3(0, 0, 0)
        cameraNode.addChildNode(handsNode)

        leftHand.geometry = SCNSphere(radius: 0.14)
        leftHand.geometry?.materials = [material(furColor, roughness: 0.95)]
        leftHand.position = SCNVector3(-0.30, -0.27, -0.55)
        leftHand.scale = SCNVector3(1.0, 0.92, 1.08)
        handsNode.addChildNode(leftHand)

        rightHand.geometry = SCNSphere(radius: 0.14)
        rightHand.geometry?.materials = [material(furColor, roughness: 0.95)]
        rightHand.position = SCNVector3(0.30, -0.27, -0.55)
        rightHand.scale = SCNVector3(1.0, 0.92, 1.08)
        handsNode.addChildNode(rightHand)

        let leftArmGeo = SCNCapsule(capRadius: 0.085, height: 0.62)
        leftArmGeo.materials = [material(furColor, roughness: 0.95)]
        leftArm.geometry = leftArmGeo
        leftArm.position = SCNVector3(-0.34, -0.17, -0.28)
        leftArm.eulerAngles = SCNVector3(-0.75, 0, 0.25)
        handsNode.addChildNode(leftArm)

        let rightArmGeo = SCNCapsule(capRadius: 0.085, height: 0.62)
        rightArmGeo.materials = [material(furColor, roughness: 0.95)]
        rightArm.geometry = rightArmGeo
        rightArm.position = SCNVector3(0.34, -0.17, -0.28)
        rightArm.eulerAngles = SCNVector3(-0.75, 0, -0.25)
        handsNode.addChildNode(rightArm)
    }

    func setFurColor(_ color: UIColor) {
        furColor = color
        let m = material(color, roughness: 0.95)
        leftHand.geometry?.materials = [m]
        rightHand.geometry?.materials = [m]
        leftArm.geometry?.materials = [m]
        rightArm.geometry?.materials = [m]
    }

    private func makeGorillaNode(color: UIColor) -> SCNNode {
        let root = SCNNode()
        let fur = material(color, roughness: 0.95)
        let dark = material(color.withAlphaComponent(1).darker(0.65), roughness: 0.95)
        let face = material(UIColor(red: 0.82, green: 0.70, blue: 0.58, alpha: 1), roughness: 0.9)
        let eyeMat = material(UIColor(red: 0.08, green: 0.08, blue: 0.08, alpha: 1), roughness: 0.4)
        let white = material(UIColor(red: 0.97, green: 0.97, blue: 0.95, alpha: 1), roughness: 0.5)

        let bodyGeo = SCNCapsule(capRadius: 0.30, height: 0.95)
        bodyGeo.materials = [fur]
        let body = SCNNode(geometry: bodyGeo)
        body.position = SCNVector3(0, 0.72, 0)
        root.addChildNode(body)

        let headGeo = SCNSphere(radius: 0.27)
        headGeo.segmentCount = 16
        headGeo.materials = [fur]
        let head = SCNNode(geometry: headGeo)
        head.position = SCNVector3(0, 1.33, 0)
        root.addChildNode(head)

        let faceGeo = SCNSphere(radius: 0.17)
        faceGeo.materials = [face]
        let faceNode = SCNNode(geometry: faceGeo)
        faceNode.position = SCNVector3(0, 1.28, -0.19)
        faceNode.scale = SCNVector3(1.15, 0.9, 0.55)
        root.addChildNode(faceNode)

        for side in [-1.0, 1.0] as [Float] {
            let eye = SCNNode(geometry: SCNSphere(radius: 0.045))
            eye.geometry?.materials = [white]
            eye.position = SCNVector3(0.085 * side, 1.39, -0.24)
            root.addChildNode(eye)
            let pupil = SCNNode(geometry: SCNSphere(radius: 0.026))
            pupil.geometry?.materials = [eyeMat]
            pupil.position = SCNVector3(0.085 * side, 1.39, -0.275)
            root.addChildNode(pupil)

            let armGeo = SCNCapsule(capRadius: 0.095, height: 0.82)
            armGeo.materials = [fur]
            let arm = SCNNode(geometry: armGeo)
            arm.position = SCNVector3(0.40 * side, 0.74, 0)
            arm.eulerAngles = SCNVector3(0, 0, 0.38 * side)
            root.addChildNode(arm)

            let legGeo = SCNCapsule(capRadius: 0.115, height: 0.54)
            legGeo.materials = [dark]
            let leg = SCNNode(geometry: legGeo)
            leg.position = SCNVector3(0.16 * side, 0.27, 0)
            root.addChildNode(leg)
        }
        return root
    }

    private func buildBots() {
        let botColors: [UIColor] = [
            UIColor(red: 0.55, green: 0.34, blue: 0.20, alpha: 1),
            UIColor(red: 0.20, green: 0.20, blue: 0.22, alpha: 1),
            UIColor(red: 0.72, green: 0.72, blue: 0.70, alpha: 1),
            UIColor(red: 0.40, green: 0.23, blue: 0.15, alpha: 1)
        ]
        let names = ["Bongo", "Mango", "Pebble", "Moss"]
        let starts: [SCNVector3] = [
            SCNVector3(-8, 0, -4), SCNVector3(8, 0, -8),
            SCNVector3(-9, 0, 7), SCNVector3(9, 0, 7)
        ]
        for i in 0..<4 {
            let root = makeGorillaNode(color: botColors[i])
            root.position = starts[i]
            scene.rootNode.addChildNode(root)
            bots.append(Bot(root: root, pos: starts[i], isIt: false, cooldown: 0,
                            wanderTarget: starts[i], speed: 3.8, name: names[i]))
        }
    }

    // MARK: - Round control

    func resetRound() {
        lock.lock()
        playerPos = SCNVector3(0, 1.6, 14.5)
        vx = 0; vy = 0; vz = 0
        yaw = 0; pitch = 0
        grounded = true
        playerIsIt = false
        tags = 0
        gameTime = 90
        tagCooldown = 1.0
        gameOver = false
        message = "Tag the IT gorilla!"
        input = Input()
        lock.unlock()

        let starts: [SCNVector3] = [
            SCNVector3(-8, 0, -4), SCNVector3(8, 0, -8),
            SCNVector3(-9, 0, 7), SCNVector3(9, 0, 7)
        ]
        for i in bots.indices {
            bots[i].pos = starts[i]
            bots[i].isIt = false
            bots[i].cooldown = 0
            bots[i].wanderTarget = starts[i]
            bots[i].root.position = starts[i]
            bots[i].root.eulerAngles = SCNVector3(0, 0, 0)
        }
        let itIndex = Int.random(in: 0..<bots.count)
        bots[itIndex].isIt = true
        applyCamera()
        publishHUD(force: true)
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

    // MARK: - Geometry helpers

    private func supportTop(x: Float, z: Float, feetY: Float) -> Float {
        var top: Float = 0
        for p in platforms {
            if abs(x - p.center.x) <= p.halfX + 0.30 && abs(z - p.center.z) <= p.halfZ + 0.30 {
                if p.top <= feetY + 0.55 && p.top > top {
                    top = p.top
                }
            }
        }
        return top
    }

    private func rayBoxDistance(origin: SCNVector3, dir: SCNVector3, box: PlatformBox, maxDistance: Float) -> Float? {
        let minX = box.center.x - box.halfX, maxX = box.center.x + box.halfX
        let minY = box.center.y - box.size.y * 0.5, maxY = box.center.y + box.size.y * 0.5
        let minZ = box.center.z - box.halfZ, maxZ = box.center.z + box.halfZ
        var tmin: Float = 0
        var tmax: Float = maxDistance
        let axes: [(Float, Float, Float, Float)] = [
            (origin.x, dir.x, minX, maxX),
            (origin.y, dir.y, minY, maxY),
            (origin.z, dir.z, minZ, maxZ)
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
        let dt: Float = lastTime == 0 ? 1.0 / 60.0 : Float(min(max(time - lastTime, 0.0), 0.05))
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

        // Look
        yaw -= Float(lookDX) * 0.0065
        pitch -= Float(lookDY) * 0.0045
        pitch = max(-1.15, min(1.15, pitch))

        // Basis vectors
        let cy = cosf(yaw), sy = sinf(yaw)
        let cp = cosf(pitch), sp = sinf(pitch)
        let forwardFlat = SCNVector3(-sy, 0, -cy)
        let rightFlat = SCNVector3(cy, 0, -sy)
        let lookDir = SCNVector3(-sy * cp, sp, -cy * cp)

        let mx = Float(move.x)
        let my = Float(move.y)
        let wish = SCNVector3(
            rightFlat.x * mx + forwardFlat.x * my,
            0,
            rightFlat.z * mx + forwardFlat.z * my
        )

        // Grip / climb: raycast against climbable boxes
        var gripping = false
        if grip {
            var best: Float = 3.2
            for box in climbBoxes {
                if let d = rayBoxDistance(origin: playerPos, dir: lookDir, box: box, maxDistance: best) {
                    if d < best { best = d; gripping = true }
                }
            }
        }

        if gripping {
            let climbSpeed: Float = 4.2
            playerPos.x += (rightFlat.x * mx) * climbSpeed * dt
            playerPos.z += (rightFlat.z * mx) * climbSpeed * dt
            playerPos.y += my * climbSpeed * dt
            playerPos.y = max(eyeHeight, min(eyeHeight + 12.0, playerPos.y))
            vx = 0; vy = 0; vz = 0
            grounded = false
        } else {
            let runSpeed: Float = 6.4
            let targetVX = wish.x * runSpeed
            let targetVZ = wish.z * runSpeed
            let blend = min(1.0, dt * 12.0)
            vx += (targetVX - vx) * blend
            vz += (targetVZ - vz) * blend
            if jump && grounded {
                vy = 7.8
                grounded = false
            }
            vy -= 20.0 * dt
            playerPos.x += vx * dt
            playerPos.z += vz * dt
            let limit = arenaHalf - 0.45
            playerPos.x = max(-limit, min(limit, playerPos.x))
            playerPos.z = max(-limit, min(limit, playerPos.z))
            playerPos.y += vy * dt

            let feetY = playerPos.y - eyeHeight
            let support = supportTop(x: playerPos.x, z: playerPos.z, feetY: feetY)
            if feetY <= support + 0.001 && vy <= 0 {
                playerPos.y = support + eyeHeight
                vy = 0
                grounded = true
            } else {
                if feetY < 0 {
                    playerPos.y = eyeHeight
                    vy = 0
                    grounded = true
                } else {
                    grounded = false
                }
            }
        }

        // Timers
        tagCooldown = max(0, tagCooldown - Double(dt))
        gameTime -= Double(dt)
        if gameTime <= 0 {
            gameTime = 0
            gameOver = true
            lock.lock()
            running = false
            lock.unlock()
            publishHUD(force: true)
            applyCamera()
            return
        }

        updateBots(dt: dt, time: time)
        resolveTag()
        applyCamera()
        animateHands(dt: dt, moving: vLenXZ(SCNVector3(vx, 0, vz)) > 0.5, gripping: gripping)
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
            bots[i].cooldown = max(0, bots[i].cooldown - Double(dt))
            let pos = bots[i].pos
            var wish = SCNVector3(0, 0, 0)
            var speed = bots[i].speed

            if bots[i].isIt {
                var target = playerFeet
                if playerIsIt {
                    // Player is also not a valid target; chase a bot instead.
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
                if n < 6.0 && n > 0.05 {
                    // Flee, with a slight sideways bias so bots separate.
                    let side: Float = (i % 2 == 0) ? 0.35 : -0.35
                    wish = SCNVector3(delta.x / n - delta.z / n * side, 0, delta.z / n + delta.x / n * side)
                    let wn = max(0.001, vLenXZ(wish))
                    wish = SCNVector3(wish.x / wn, 0, wish.z / wn)
                    speed = 4.0
                } else {
                    if vDistXZ(pos, bots[i].wanderTarget) < 0.8 {
                        bots[i].wanderTarget = SCNVector3(
                            Float.random(in: -arenaHalf + 2...arenaHalf - 2),
                            0,
                            Float.random(in: -arenaHalf + 2...arenaHalf - 2)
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
            let top = supportTop(x: nx, z: nz, feetY: pos.y)
            bots[i].pos = SCNVector3(nx, top, nz)

            let bob: Float = 0
            bots[i].root.position = SCNVector3(nx, top + bob + abs(sinf(Float(time) * 6 + Float(i))) * 0.045, nz)
            if vLenXZ(wish) > 0.05 {
                let targetYaw = atan2f(-wish.x, -wish.z)
                bots[i].root.eulerAngles = SCNVector3(0, targetYaw, 0)
            }
        }
    }

    private func resolveTag() {
        guard tagCooldown <= 0 else { return }
        let playerFeet = SCNVector3(playerPos.x, playerPos.y - eyeHeight, playerPos.z)

        if playerIsIt {
            for i in bots.indices where !bots[i].isIt {
                if vDistXZ(playerFeet, bots[i].pos) < 1.45 {
                    bots[i].isIt = true
                    playerIsIt = false
                    tags += 1
                    tagCooldown = 1.4
                    message = "Tagged \(bots[i].name)! Run — they're IT now."
                    return
                }
            }
        } else if let itIndex = bots.firstIndex(where: { $0.isIt }) {
            if vDistXZ(playerFeet, bots[itIndex].pos) < 1.45 {
                playerIsIt = true
                bots[itIndex].isIt = false
                tagCooldown = 1.4
                message = "You're IT! Chase a gorilla."
                return
            }
            // IT bot can tag another bot.
            for j in bots.indices where j != itIndex && !bots[j].isIt {
                if vDistXZ(bots[itIndex].pos, bots[j].pos) < 0.95 {
                    bots[itIndex].isIt = false
                    bots[j].isIt = true
                    tagCooldown = 0.9
                    message = "\(bots[j].name) is IT!"
                    return
                }
            }
        }
    }

    private func animateHands(dt: Float, moving: Bool, gripping: Bool) {
        handsNode.position.y = moving && grounded ? sinf(Float(CACurrentMediaTime()) * 9.0) * 0.025 : 0
        let targetZ: Float = gripping ? -0.42 : -0.55
        let targetY: Float = gripping ? -0.20 : -0.27
        let blend = min(1.0, dt * 14.0)
        leftHand.position.z += (targetZ - leftHand.position.z) * blend
        rightHand.position.z += (targetZ - rightHand.position.z) * blend
        leftHand.position.y += (targetY - leftHand.position.y) * blend
        rightHand.position.y += (targetY - rightHand.position.y) * blend
    }

    private func publishHUD(force: Bool, gripping: Bool = false) {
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
}
