import SwiftUI
import SceneKit
import UIKit

@main
struct BongoTagApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct SceneKitGameView: UIViewRepresentable {
    let controller: GameController

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = controller.scene
        view.delegate = controller
        view.isPlaying = true
        view.rendersContinuously = true
        view.preferredFramesPerSecond = 60
        view.antialiasingMode = .multisampling4X
        view.autoenablesDefaultLighting = false
        view.allowsCameraControl = false
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}
}

enum RoomMode: Equatable {
    case none
    case host
    case join
}

struct ContentView: View {
    @StateObject private var controller = GameController()
    @StateObject private var multiplayer = MultiplayerManager()
    @State private var showGame = false
    @State private var colorIndex = 0
    @State private var mapIndex = 0
    @State private var joinCode = ""
    @State private var hostCode = ""
    @State private var roomMode: RoomMode = .none
    @State private var copiedCode = false

    private let furColors: [(name: String, color: UIColor)] = [
        ("Coal", UIColor(red: 0.24, green: 0.20, blue: 0.18, alpha: 1)),
        ("Ash", UIColor(red: 0.56, green: 0.56, blue: 0.58, alpha: 1)),
        ("Mint", UIColor(red: 0.28, green: 0.72, blue: 0.52, alpha: 1)),
        ("Sunny", UIColor(red: 0.98, green: 0.72, blue: 0.16, alpha: 1)),
        ("Berry", UIColor(red: 0.72, green: 0.30, blue: 0.62, alpha: 1))
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.28, blue: 0.18),
                    Color(red: 0.16, green: 0.48, blue: 0.28),
                    Color(red: 0.96, green: 0.76, blue: 0.24)
                ],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    Spacer(minLength: 22)

                    VStack(spacing: 6) {
                        Text("BONGO")
                            .font(.system(size: 62, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.35), radius: 0, x: 0, y: 5)
                        Text("TAG")
                            .font(.system(size: 40, weight: .heavy, design: .rounded))
                            .foregroundStyle(Color(red: 1.0, green: 0.88, blue: 0.25))
                            .shadow(color: .black.opacity(0.30), radius: 0, x: 0, y: 3)
                        Text("iOS gorilla movement fan prototype")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.85))
                    }

                    mapSection
                    furSection
                    playSection
                    roomSection
                    helpSection

                    Text("Original prototype. No code, art or audio from Another Axiom / Gorilla Tag.")
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 20)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 18)
            }
        }
        .fullScreenCover(isPresented: $showGame, onDismiss: {
            controller.endMultiplayer()
            multiplayer.disconnect()
            roomMode = .none
        }) {
            GameScreen(controller: controller, multiplayer: multiplayer) {
                controller.stop()
                controller.endMultiplayer()
                multiplayer.disconnect()
                roomMode = .none
                showGame = false
            }
        }
        .onAppear {
            controller.setFurColor(furColors[colorIndex].color)
            controller.selectMap(mapIndex)
        }
    }

    private var mapSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Maps")
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundStyle(.white.opacity(0.92))
                .padding(.leading, 4)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(controller.maps.indices, id: \.self) { idx in
                        let map = controller.maps[idx]
                        Button {
                            mapIndex = idx
                            controller.selectMap(idx)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Circle().fill(Color(map.palette[0])).frame(width: 14, height: 14)
                                    Circle().fill(Color(map.palette[1])).frame(width: 14, height: 14)
                                    Circle().fill(Color(map.palette[2])).frame(width: 14, height: 14)
                                    Spacer()
                                    Text("\(Int(map.arenaHalf * 2))m")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundStyle(.white.opacity(0.75))
                                }
                                Text(map.name)
                                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                                    .foregroundStyle(.white)
                                Text(map.tagline)
                                    .font(.system(size: 11, weight: .medium, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.8))
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(14)
                            .frame(width: 210, height: 118, alignment: .topLeading)
                            .background(
                                LinearGradient(colors: [Color(map.skyTop), Color(map.skyBottom).opacity(0.75)],
                                               startPoint: .top, endPoint: .bottom),
                                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(mapIndex == idx ? Color(red: 1.0, green: 0.88, blue: 0.25) : Color.white.opacity(0.18),
                                            lineWidth: mapIndex == idx ? 3 : 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 2)
                .padding(.vertical, 4)
            }
        }
    }

    private var furSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Fur color")
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundStyle(.white.opacity(0.92))
            HStack(spacing: 14) {
                ForEach(0..<furColors.count, id: \.self) { index in
                    Button {
                        colorIndex = index
                        controller.setFurColor(furColors[index].color)
                    } label: {
                        Circle()
                            .fill(Color(furColors[index].color))
                            .frame(width: 42, height: 42)
                            .overlay(
                                Circle()
                                    .stroke(colorIndex == index ? Color.white : Color.white.opacity(0.25),
                                            lineWidth: colorIndex == index ? 4 : 2)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(furColors[index].name)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: 520, alignment: .leading)
        .background(.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var playSection: some View {
        VStack(spacing: 12) {
            Button {
                startSolo()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "play.fill")
                    Text("PLAY SOLO")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                }
                .foregroundStyle(Color(red: 0.08, green: 0.20, blue: 0.12))
                .frame(maxWidth: 420)
                .padding(.vertical, 16)
                .background(Color(red: 1.0, green: 0.86, blue: 0.22), in: Capsule())
                .shadow(color: .black.opacity(0.25), radius: 12, x: 0, y: 6)
            }
            .buttonStyle(.plain)

            HStack(spacing: 12) {
                Button {
                    makeHostRoom()
                } label: {
                    Label("Host Room", systemImage: "antenna.radiowaves.left.and.right")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(.black.opacity(0.30), in: Capsule())
                        .overlay(Capsule().stroke(.white.opacity(0.2), lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button {
                    roomMode = .join
                    joinCode = ""
                } label: {
                    Label("Join Room", systemImage: "person.badge.plus")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(.black.opacity(0.30), in: Capsule())
                        .overlay(Capsule().stroke(.white.opacity(0.2), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: 420)
        }
    }

    @ViewBuilder
    private var roomSection: some View {
        if roomMode == .host {
            VStack(spacing: 12) {
                Text("ROOM CODE")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                Text(hostCode)
                    .font(.system(size: 40, weight: .black, design: .monospaced))
                    .foregroundStyle(Color(red: 1.0, green: 0.88, blue: 0.25))
                    .textSelection(.enabled)
                HStack(spacing: 10) {
                    Button {
                        UIPasteboard.general.string = hostCode
                        copiedCode = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copiedCode = false }
                    } label: {
                        Label(copiedCode ? "Copied" : "Copy code", systemImage: "doc.on.doc")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(.white.opacity(0.16), in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Button {
                        let fresh = MultiplayerManager.randomCode()
                        hostCode = fresh
                        multiplayer.host(code: fresh)
                    } label: {
                        Label("New code", systemImage: "arrow.clockwise")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(.white.opacity(0.16), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                Text(multiplayer.status)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                Text("Players on the same Wi-Fi or nearby can enter this code. Play starts when you tap below; friends can join while you are already in the arena.")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.65))
                    .multilineTextAlignment(.center)
                Button {
                    startMultiplayer(isHost: true, code: hostCode)
                } label: {
                    Label("START HOSTED GAME", systemImage: "flag.checkered")
                        .font(.system(size: 17, weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                        .frame(maxWidth: 360)
                        .padding(.vertical, 14)
                        .background(Color(red: 1.0, green: 0.86, blue: 0.22), in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(18)
            .frame(maxWidth: 480)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        } else if roomMode == .join {
            VStack(spacing: 12) {
                Text("JOIN WITH CODE")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                TextField("CODE", text: $joinCode)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .font(.system(size: 30, weight: .black, design: .monospaced))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 18)
                    .frame(maxWidth: 280)
                    .background(.black.opacity(0.30), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(.white.opacity(0.25), lineWidth: 1))
                Button {
                    multiplayer.join(code: joinCode)
                } label: {
                    Label("SEARCH ROOM", systemImage: "magnifyingglass")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: 280)
                        .padding(.vertical, 12)
                        .background(.black.opacity(0.35), in: Capsule())
                }
                .buttonStyle(.plain)
                Text(multiplayer.status)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                if let ghost = GhostCatalog.encounter(for: joinCode) {
                    Text("Rumor: \(ghost.name) is said to haunt \(ghost.area)...")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color(red: 1.0, green: 0.80, blue: 0.88))
                        .multilineTextAlignment(.center)
                } else {
                    Text("You can enter any 1–12 character code, even if nobody is hosting yet. The room stays open while it searches for a host.")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.65))
                        .multilineTextAlignment(.center)
                }
                Button {
                    startMultiplayer(isHost: false, code: joinCode)
                } label: {
                    Label(multiplayer.connectedCount > 0 ? "ENTER ROOM (\(multiplayer.connectedCount) connected)" : "ENTER ROOM ANYWAY",
                          systemImage: "door.left.hand.open")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundStyle(.black)
                        .frame(maxWidth: 360)
                        .padding(.vertical, 14)
                        .background(Color(red: 1.0, green: 0.86, blue: 0.22), in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(MultiplayerManager.sanitize(joinCode).count < 1)
            }
            .padding(18)
            .frame(maxWidth: 480)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }

    private var helpSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "gamecontroller.fill")
                Text("Left joystick moves. Drag the right half to look. JUMP hops; hold GRIP near a platform or wall and push the joystick up/down to climb.")
            }
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .foregroundStyle(.white.opacity(0.9))
            HStack(spacing: 10) {
                Image(systemName: "hand.tap.fill")
                Text("One gorilla is IT. If you are IT, tag someone to score and pass IT on. Bots (solo) or real players (rooms) chase and flee.")
            }
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .foregroundStyle(.white.opacity(0.9))
        }
        .padding(16)
        .frame(maxWidth: 520, alignment: .leading)
        .background(.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func startSolo() {
        multiplayer.disconnect()
        roomMode = .none
        controller.endMultiplayer()
        controller.setFurColor(furColors[colorIndex].color)
        controller.selectMap(mapIndex)
        controller.restart()
        showGame = true
    }

    private func makeHostRoom() {
        let code = MultiplayerManager.randomCode()
        hostCode = code
        roomMode = .host
        multiplayer.host(code: code)
    }

    private func startMultiplayer(isHost: Bool, code: String) {
        controller.endMultiplayer()
        controller.setFurColor(furColors[colorIndex].color)
        controller.selectMap(mapIndex)
        controller.beginMultiplayer(manager: multiplayer, isHost: isHost, code: MultiplayerManager.sanitize(code))
        showGame = true
    }
}

struct GameScreen: View {
    @ObservedObject var controller: GameController
    @ObservedObject var multiplayer: MultiplayerManager
    let onExit: () -> Void

    var body: some View {
        GeometryReader { geo in
            ZStack {
                SceneKitGameView(controller: controller)
                    .ignoresSafeArea()

                HStack {
                    Spacer(minLength: 0)
                    LookPad(controller: controller)
                        .frame(width: geo.size.width * 0.62)
                }
                .ignoresSafeArea()

                VStack(spacing: 6) {
                    topHUD
                        .padding(.horizontal, 14)
                        .padding(.top, 8)
                    if !controller.hud.message.isEmpty {
                        Text(controller.hud.message)
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.black.opacity(0.38), in: Capsule())
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                    bottomControls
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                }
                .ignoresSafeArea(edges: .bottom)

                if controller.hud.banned {
                    banOverlay
                }
                if controller.hud.gameOver {
                    roundOverCard
                }
            }
        }
        .background(Color.black)
        .onAppear { controller.start() }
        .onDisappear { controller.stop() }
        .statusBarHidden(true)
    }

    private var topHUD: some View {
        HStack(spacing: 8) {
            Button {
                controller.stop()
                onExit()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(.black.opacity(0.35), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back to menu")

            Text("\(controller.hud.timeLeft)s")
                .font(.system(size: 16, weight: .heavy, design: .monospaced))
                .foregroundStyle(.white)
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(.black.opacity(0.35), in: Capsule())

            Text(controller.hud.isIt ? "YOU ARE IT" : "SAFE")
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(
                    controller.hud.isIt
                        ? Color(red: 0.90, green: 0.18, blue: 0.16)
                        : Color(red: 0.12, green: 0.55, blue: 0.32),
                    in: Capsule()
                )

            Text("Tags \(controller.hud.tags)")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(.black.opacity(0.35), in: Capsule())

            if !controller.onlineCode.isEmpty {
                Text("ROOM \(controller.onlineCode) · \(multiplayer.connectedCount + 1)")
                    .font(.system(size: 12, weight: .heavy, design: .monospaced))
                    .foregroundStyle(Color(red: 1.0, green: 0.88, blue: 0.25))
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .background(.black.opacity(0.42), in: Capsule())
            }

            Spacer(minLength: 0)

            if controller.hud.gripping {
                Label("GRIPPING", systemImage: "hand.raised.fill")
                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                    .foregroundStyle(.yellow)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(.black.opacity(0.42), in: Capsule())
            }
        }
    }

    private var bottomControls: some View {
        HStack(alignment: .bottom) {
            VStack(spacing: 6) {
                JoystickView(controller: controller)
                Text("MOVE")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white.opacity(0.75))
            }

            Spacer()

            VStack(spacing: 14) {
                HStack(spacing: 14) {
                    HoldButton(title: "GRIP", color: Color(red: 0.25, green: 0.56, blue: 0.95)) { down in
                        controller.setGrip(down)
                    }
                    Button {
                        controller.triggerJump()
                    } label: {
                        Text("JUMP")
                            .font(.system(size: 15, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(width: 78, height: 78)
                            .background(Circle().fill(Color(red: 0.92, green: 0.52, blue: 0.18).opacity(0.82)))
                            .overlay(Circle().stroke(.white.opacity(0.75), lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Jump")
                }
                Text("Hold GRIP to climb")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
    }

    private var banOverlay: some View {
        ZStack {
            Color.red.opacity(0.22).ignoresSafeArea()
            VStack(spacing: 10) {
                Text("BANNED")
                    .font(.system(size: 44, weight: .black, design: .monospaced))
                    .foregroundStyle(.white)
                    .shadow(color: .red, radius: 12)
                Text("by \(controller.hud.banBy)")
                    .font(.system(size: 18, weight: .heavy, design: .monospaced))
                    .foregroundStyle(Color(red: 1.0, green: 0.82, blue: 0.84))
                Text("Returning in \(controller.hud.banTimeLeft)s")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.85))
            }
            .padding(28)
            .background(.black.opacity(0.62), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(.red.opacity(0.7), lineWidth: 2))
        }
        .allowsHitTesting(false)
    }

    private var roundOverCard: some View {
        VStack(spacing: 14) {
            Text("ROUND OVER")
                .font(.system(size: 30, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text("You tagged \(controller.hud.tags) gorilla\(controller.hud.tags == 1 ? "" : "s").")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.85))
            HStack(spacing: 12) {
                Button {
                    controller.restart()
                } label: {
                    Label("Play again", systemImage: "arrow.clockwise")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(Color(red: 1.0, green: 0.86, blue: 0.22), in: Capsule())
                }
                .buttonStyle(.plain)

                Button {
                    controller.stop()
                    onExit()
                } label: {
                    Text("Menu")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.16), in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(26)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.2), lineWidth: 1))
    }
}

struct LookPad: View {
    let controller: GameController
    @State private var last: CGSize = .zero

    var body: some View {
        Color.clear
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let dx = value.translation.width - last.width
                        let dy = value.translation.height - last.height
                        last = value.translation
                        controller.addLook(dx: dx, dy: dy)
                    }
                    .onEnded { _ in
                        last = .zero
                    }
            )
    }
}

struct JoystickView: View {
    let controller: GameController
    @State private var offset: CGSize = .zero
    private let radius: CGFloat = 48

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.black.opacity(0.30))
                .overlay(Circle().stroke(Color.white.opacity(0.45), lineWidth: 2))
            Circle()
                .fill(Color.white.opacity(0.82))
                .frame(width: 50, height: 50)
                .overlay(Circle().stroke(Color.black.opacity(0.2), lineWidth: 1))
                .offset(offset)
        }
        .frame(width: 132, height: 132)
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let t = value.translation
                    let len = hypot(t.width, t.height)
                    let scale = len > radius ? radius / len : 1
                    offset = CGSize(width: t.width * scale, height: t.height * scale)
                    controller.setMove(CGPoint(x: offset.width / radius, y: -offset.height / radius))
                }
                .onEnded { _ in
                    offset = .zero
                    controller.setMove(.zero)
                }
        )
    }
}

struct HoldButton: View {
    let title: String
    let color: Color
    let action: (Bool) -> Void
    @State private var held = false

    var body: some View {
        Text(title)
            .font(.system(size: 15, weight: .black, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: 78, height: 78)
            .background(Circle().fill(color.opacity(held ? 0.96 : 0.78)))
            .overlay(Circle().stroke(Color.white.opacity(held ? 0.95 : 0.70), lineWidth: 2))
            .scaleEffect(held ? 0.94 : 1.0)
            .contentShape(Circle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !held {
                            held = true
                            action(true)
                        }
                    }
                    .onEnded { _ in
                        held = false
                        action(false)
                    }
            )
            .accessibilityLabel(title)
    }
}
