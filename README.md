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

Two special room codes also work without a host. Enter them in **Join Room** and tap **Enter Room Anyway**:

- `PBBV` — Neon Ruins, central ruin ring. A tall shadow gorilla with glowing eyes stalks you when you are not looking and flickers away when stared at.
- `DAISY09` — Mossy Grove, west treeline. A pale flower-crowned ghost drifts between the trees and vanishes when approached or watched.

These are original fan-made ghost encounters, not assets from any other game.
