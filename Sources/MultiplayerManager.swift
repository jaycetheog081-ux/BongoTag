import Foundation
import MultipeerConnectivity
import Combine

final class MultiplayerManager: NSObject, ObservableObject {
    @Published var status = "Offline"
    @Published var code = ""
    @Published var peers: [String] = []
    @Published var isHosting = false
    @Published var isBrowsing = false

    var onPacket: (([String: Any]) -> Void)?
    var onPeerDisconnected: ((String) -> Void)?

    let myName: String
    private let localPeer: MCPeerID
    private let serviceType = "bongotag"
    private var session: MCSession
    private var advertiser: MCNearbyServiceAdvertiser?
    private var browser: MCNearbyServiceBrowser?
    private var pendingCode = ""
    private var invited = false
    private var shuttingDown = false

    var connectedCount: Int { peers.count }

    override init() {
        let name = "Ape-\(Int.random(in: 100...999))"
        myName = name
        localPeer = MCPeerID(displayName: name)
        session = MCSession(peer: localPeer, securityIdentity: nil, encryptionPreference: .none)
        super.init()
        session.delegate = self
    }

    static func randomCode() -> String {
        let chars = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        return String((0..<5).map { _ in chars.randomElement() ?? "A" })
    }

    static func sanitize(_ raw: String) -> String {
        let allowed = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")
        return String(raw.uppercased().filter { allowed.contains($0) }.prefix(8))
    }

    private func setStatus(_ text: String) {
        DispatchQueue.main.async { [weak self] in
            self?.status = text
        }
    }

    private func setPeers(_ list: [String]) {
        DispatchQueue.main.async { [weak self] in
            self?.peers = list
        }
    }

    private func resetEngine() {
        shuttingDown = true
        advertiser?.stopAdvertisingPeer()
        advertiser?.delegate = nil
        advertiser = nil
        browser?.stopBrowsingForPeers()
        browser?.delegate = nil
        browser = nil
        session.disconnect()
        session.delegate = nil
        session = MCSession(peer: localPeer, securityIdentity: nil, encryptionPreference: .none)
        session.delegate = self
        invited = false
        DispatchQueue.main.async { [weak self] in
            self?.peers = []
            self?.isHosting = false
            self?.isBrowsing = false
        }
        shuttingDown = false
    }

    func host(code rawCode: String) {
        resetEngine()
        let c = Self.sanitize(rawCode)
        guard c.count >= 4 else {
            setStatus("Room code must be at least 4 letters/numbers")
            return
        }
        pendingCode = c
        DispatchQueue.main.async { [weak self] in
            self?.code = c
            self?.isHosting = true
            self?.isBrowsing = false
        }
        let adv = MCNearbyServiceAdvertiser(
            peer: localPeer,
            discoveryInfo: ["code": c, "name": myName],
            serviceType: serviceType
        )
        adv.delegate = self
        advertiser = adv
        adv.startAdvertisingPeer()
        setStatus("Room \(c) open — waiting for players")
    }

    func join(code rawCode: String) {
        let c = Self.sanitize(rawCode)
        guard c.count >= 4 else {
            setStatus("Enter a 4–8 character room code")
            return
        }
        resetEngine()
        pendingCode = c
        DispatchQueue.main.async { [weak self] in
            self?.code = c
            self?.isHosting = false
            self?.isBrowsing = true
        }
        let br = MCNearbyServiceBrowser(peer: localPeer, serviceType: serviceType)
        br.delegate = self
        browser = br
        br.startBrowsingForPeers()
        setStatus("Searching for room \(c)…")
    }

    func disconnect() {
        resetEngine()
        DispatchQueue.main.async { [weak self] in
            self?.code = ""
            self?.status = "Offline"
        }
    }

    func send(_ packet: [String: Any], reliable: Bool) {
        guard !session.connectedPeers.isEmpty else { return }
        guard let data = try? JSONSerialization.data(withJSONObject: packet) else { return }
        let mode: MCSessionSendDataMode = reliable ? .reliable : .unreliable
        try? session.send(data, toPeers: session.connectedPeers, with: mode)
    }
}

extension MultiplayerManager: MCNearbyServiceAdvertiserDelegate {
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        guard isHosting else {
            invitationHandler(false, nil)
            return
        }
        invitationHandler(true, session)
        setStatus("Room \(pendingCode) — \(peerID.displayName) joining…")
    }

    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didNotStartAdvertisingPeer error: Error) {
        setStatus("Host failed: \(error.localizedDescription)")
    }
}

extension MultiplayerManager: MCNearbyServiceBrowserDelegate {
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String: String]?) {
        guard isBrowsing, !isHosting, !invited else { return }
        let found = (info?["code"] ?? "").uppercased()
        guard found == pendingCode else { return }
        invited = true
        browser.stopBrowsingForPeers()
        setStatus("Found room \(pendingCode) — joining \(peerID.displayName)…")
        browser.invitePeer(peerID, to: session, withContext: nil, timeout: 20)
    }

    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {}

    func browser(_ browser: MCNearbyServiceBrowser, didNotStartBrowsingForPeers error: Error) {
        setStatus("Join failed: \(error.localizedDescription)")
    }
}

extension MultiplayerManager: MCSessionDelegate {
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        let names = session.connectedPeers.map { $0.displayName }
        setPeers(names)
        switch state {
        case .connected:
            if isHosting {
                setStatus("Room \(pendingCode) live — \(names.count) connected")
            } else {
                setStatus("Connected to room \(pendingCode)")
                DispatchQueue.main.async { [weak self] in self?.isBrowsing = false }
            }
        case .connecting:
            break
        case .notConnected:
            if !shuttingDown {
                onPeerDisconnected?(peerID.displayName)
                if !isHosting && names.isEmpty {
                    setStatus("Disconnected from room")
                } else {
                    setStatus("Player left — \(names.count) connected")
                }
            }
        @unknown default:
            break
        }
    }

    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        // Host relays between clients so every phone sees every gorilla.
        if isHosting {
            for peer in session.connectedPeers where peer != peerID {
                try? session.send(data, toPeers: [peer], with: .unreliable)
            }
        }
        if let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            onPacket?(obj)
        }
    }

    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
}
