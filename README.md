# Bongo Tag

An original iOS fan-style gorilla movement game built with SwiftUI + SceneKit.

This is **not** Gorilla Tag and contains no code, art, audio, or assets from
Another Axiom. It is a flat-screen, touch-control prototype of the genre:
first-person gorilla hands, momentum movement, gripping/climbing on surfaces,
and a 90-second tag game with AI gorillas.

## Controls

- **Left joystick** — move
- **Right side drag** — look
- **JUMP** — hop; land on the colored platforms
- **GRIP (hold)** — grab a nearby platform/wall and climb with the joystick
- **Back** — return to the menu

## Game rules

One gorilla is IT. When IT touches another gorilla they become IT. If you are
IT, tag a bot to score a point; if a bot is IT, run. Round length is 90 seconds.

## Build

CI builds an unsigned arm64 IPA on every push using XcodeGen + `xcodebuild`
on a GitHub macOS runner. Local build:

```bash
brew install xcodegen
xcodegen generate --spec project.yml
xcodebuild -project BongoTag.xcodeproj -scheme BongoTag -sdk iphoneos \
  -configuration Release -derivedDataPath build \
  ARCHS=arm64 ONLY_ACTIVE_ARCH=NO \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build
```

Package `build/Build/Products/Release-iphoneos/BongoTag.app` as
`Payload/BongoTag.app` and zip it to an `.ipa`, then sign with your own
certificate/profile before installing.


## Ghost rooms

Special room codes work without a host. Enter them in **Join Room** and tap **Enter Room Anyway**:

- `PBBV` — Neon Ruins, the neon bridge above the ruins. Salmon-colored ghost that walks back and forth across the bridge between two platforms. Touching him triggers a 2.6s **BANNED** lockout and respawn; getting close hijacks the audio with glitch static.
- `DAISY09` — Mossy Grove, west treeline. Pink ghost that drifts between trees while playing a synthesized "Daisy Bell" melody (public-domain tune). Like PBBV she can ban you if you get caught in her song; she vanishes when stared at or approached.
- `RUN` — Sunset Canyon. Black ghost that chases you while playing a fast "Run Rabids" style chase loop. If he catches you, he bans you.
- `HAPPYMONKEY` — Frost Peak ridge. Blue watcher ghost that softly hums Daisy09's melody and vanishes when approached.
- `QUESTIONBOT` — Sky Islands. Blue ghost with a halo. Jump = **YES**, hold GRIP = **NO**; scans for incoming threats on a timer.
- `777` — Neon Ruins. Dark-red ghost that teleports around and changes its identity to **Alternate** for a couple of seconds.
- `1` — Frost Peak. White ghost that appears to judge whether ghosts are real or fake.
- `BIRD` — Mossy Grove canopy. Small blue ghost that chirps from treetops and flickers in and out of view.
- `UNREAL` — Sunset Canyon rim. Red glitch ghost that teleports and flickers with no known pattern.

All ghost audio is generated at runtime with a tiny PCM synth — no audio files or assets from other games are included.
