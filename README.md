# RenderRoll

SwiftUI prototype for an iPhone app that behaves like a real film camera: choose a finite roll, shoot only the allowed number of frames, and block instant review until development is complete.

## Included

- 2-tab SwiftUI app: film roll grid and settings.
- iOS 26 deployment target with native SwiftUI glass effects.
- 4-column roll grid with film-stock style cards.
- Roll templates:
  - Forest 400
  - Sunny Gold 200
  - Portrait 160
  - Mono 400
  - Night 800
- SwiftData models for rolls, photo metadata, capture time, and development times.
- FileManager image persistence under the app Documents folder.
- Local notification scheduling for "film developed" completion.
- Camera screen with X100VI-inspired chrome, frame counter, shutter, and simulator fallback image generation.
- Captured frames are rendered through roll-specific film looks before saving, tuned from Fuji X Weekly-style recipe settings: Superia-inspired forest negative, warm gold chrome, soft portrait chrome, HP5-style mono grain, and 800T halation.
- Developed-roll viewing as carousel or iPhone Photos-style grid.
- Progressive developing visual updates in five-minute steps: strong blur/mosaic at 0.0, clearer at 0.3/0.7, sharp at 1.0.
- Free mode policy: up to two local rolls.

## Open

Open `RenderRoll.xcodeproj` in Xcode 16 or newer, select an iPhone simulator or device, and run the `RenderRoll` target. The installed app name is `RenderRoll`.

For real camera capture, run on a physical iPhone. The simulator uses generated placeholder frames so the full app flow can still be tested.

## Next integration steps

- Add iCloud entitlements and a CloudKit container before enabling real SwiftData CloudKit sync.
- Decide whether FileManager images sync through CloudKit assets or iCloud Drive.
