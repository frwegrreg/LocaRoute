# LocaRoute development status

## Completed in this baseline
- Created a separate app target identity (`LocaRoute`).
- Changed bundle identifier to `com.locaroute.app`.
- Changed app display name and user-facing setup branding.
- Changed LocalDevVPN callback scheme from `locus` to `locaroute`.
- Changed pairing-file UTI to `com.locaroute.app.rppairing`.
- Preserved the upstream engine, vendor code, and MIT license.

## Not completed / not verified
- No LiveLoc-style visual redesign has been implemented yet.
- No fresh cellular-only tunnel startup fix has been implemented.
- No automatic VPN activation from the background is claimed; iOS may require a user action.
- The project has not been compiled with Xcode or tested on a physical iPhone in this environment.

## Critical next test
On a physical iPhone, install this app as a separate bundle, pair it, then verify LocalDevVPN's callback opens `locaroute://` and returns to LocaRoute. Separately test whether the existing upstream tunnel can establish a first session over cellular. Record exact iOS version, LocalDevVPN version, and network state for each attempt.


## Iteration 2 — connection handoff improvements
- Teleport now checks tunnel status before attempting the location engine.
- If LocalDevVPN is installed but disconnected, the selected coordinate is held in memory and the app opens LocalDevVPN using the existing `locaroute` callback URL.
- When LocaRoute returns to the foreground, it checks for the tunnel for up to 15 seconds and resumes the queued teleport if connected.
- If the tunnel does not become ready, the pending request is cleared and a useful error is shown.
- Joystick and route playback now refuse to start when the tunnel is not detected.
- Updated tunnel errors and setup copy to avoid claiming Wi-Fi is intrinsically required by every iOS setup; the current upstream workflow may require it for first startup.
- Removed the stale `Locus.xcodeproj`, which still carried the upstream `com.chrismack.locus` bundle ID and could overwrite the user's existing Locus installation. `project.yml` is the authoritative XcodeGen project definition.

### Not verified
- No Xcode build or physical-device test is possible in this Linux environment.
- LocalDevVPN URL handoff and callback behavior must be verified on the user's iPhone.
- Fresh cellular-only tunnel bootstrap remains unresolved.
