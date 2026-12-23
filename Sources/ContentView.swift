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

struct ContentView: View {
    @StateObject private var controller = GameController()
    @State private var showGame = false
    @State private var colorIndex = 0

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
                    Color(red: 0.10, green: 0.32, blue: 0.22),
                    Color(red: 0.18, green: 0.52, blue: 0.30),
                    Color(red: 0.95, green: 0.78, blue: 0.26)
                ],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 22) {
                    Spacer(minLength: 28)

                    VStack(spacing: 6) {
                        Text("BONGO")
                            .font(.system(size: 64, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.35), radius: 0, x: 0, y: 5)
                        Text("TAG")
                            .font(.system(size: 42, weight: .heavy, design: .rounded))
                            .foregroundStyle(Color(red: 1.0, green: 0.88, blue: 0.25))
                            .shadow(color: .black.opacity(0.30), radius: 0, x: 0, y: 3)
                        Text("iOS gorilla movement fan prototype")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.85))
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Fur color")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.9))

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

                        HStack(spacing: 10) {
                            Image(systemName: "gamecontroller.fill")
                            Text("Hold GRIP near a platform or wall, then push the joystick to climb.")
                        }
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.9))

                        HStack(spacing: 10) {
                            Image(systemName: "hand.tap.fill")
                            Text("One gorilla starts as IT. Tag a bot to become safe; if a bot tags you, run!")
                        }
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.9))
                    }
                    .padding(18)
                    .frame(maxWidth: 480, alignment: .leading)
                    .background(.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                    Button {
                        controller.setFurColor(furColors[colorIndex].color)
                        controller.restart()
                        showGame = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "play.fill")
                            Text("PLAY")
                                .font(.system(size: 24, weight: .black, design: .rounded))
                        }
                        .foregroundStyle(Color(red: 0.08, green: 0.20, blue: 0.12))
                        .frame(maxWidth: 320)
                        .padding(.vertical, 18)
                        .background(Color(red: 1.0, green: 0.86, blue: 0.22), in: Capsule())
                        .shadow(color: .black.opacity(0.25), radius: 12, x: 0, y: 6)
                    }
                    .buttonStyle(.plain)

                    Text("Original prototype. Not affiliated with Another Axiom or Gorilla Tag.")
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)

                    Spacer(minLength: 24)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
            }
        }
        .fullScreenCover(isPresented: $showGame) {
            GameScreen(controller: controller) {
                showGame = false
            }
        }
    }
}

struct GameScreen: View {
    @ObservedObject var controller: GameController
    let onExit: () -> Void

    var body: some View {
        GeometryReader { geo in
            ZStack {
                SceneKitGameView(controller: controller)
                    .ignoresSafeArea()

                // Look drag area: right ~62% of the screen, behind the controls.
                HStack {
                    Spacer(minLength: 0)
                    LookPad(controller: controller)
                        .frame(width: geo.size.width * 0.62)
                }
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    topHUD
                        .padding(.horizontal, 14)
                        .padding(.top, 8)
                    Spacer()
                    bottomControls
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                }
                .ignoresSafeArea(edges: .bottom)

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
        HStack(spacing: 10) {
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
                .font(.system(size: 17, weight: .heavy, design: .monospaced))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(.black.opacity(0.35), in: Capsule())

            Text(controller.hud.isIt ? "YOU ARE IT" : "SAFE")
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(
                    controller.hud.isIt
                        ? Color(red: 0.90, green: 0.18, blue: 0.16)
                        : Color(red: 0.12, green: 0.55, blue: 0.32),
                    in: Capsule()
                )

            Text("Tags \(controller.hud.tags)")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(.black.opacity(0.35), in: Capsule())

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
