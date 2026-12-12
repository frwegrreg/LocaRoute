# LocaRoute — setup notes

This is a source project. It is not a prebuilt IPA.

## Existing Locus users

LocaRoute uses a distinct bundle ID (`com.locaroute.app`) and URL scheme (`locaroute`), so it is intended to install as a separate app without replacing `com.chrismack.locus`. Pairing may need to be performed separately for the new app identity.

## Pairing and LocalDevVPN

Follow the upstream Locus pairing steps for your iOS version. Install LocalDevVPN from the App Store. When you tap Teleport without an active tunnel, LocaRoute opens LocalDevVPN using `localdevvpn://enable?scheme=locaroute`, remembers the selected coordinate in memory, and checks for the tunnel after you return. If the tunnel is detected within the short foreground retry window, it resumes that teleport automatically.

The upstream documented workflow is: start the first teleport on Wi-Fi, then continue the active session over cellular. Fresh cellular-only startup is **not implemented or verified** in this fork. The new handoff reduces manual app switching but does not remove any Wi-Fi requirement imposed by the current iOS/LocalDevVPN bootstrap. Do not assume that cellular data alone can establish the initial tunnel.

## Build

Building requires macOS and Xcode. Install XcodeGen and generate the project:

```sh
brew install xcodegen
xcodegen generate
open LocaRoute.xcodeproj
```

Select your Apple Personal Team in Xcode Signing & Capabilities. Then build to a physical iPhone. For a free Personal Team, provisioning is temporary and periodic re-signing/reinstallation is expected.

## Sideloadly

If you export a signed IPA, copy it to Windows and install it using Sideloadly. Sideloadly does not build Swift source; it installs/signs an IPA.

## Licence

See `LICENSE`. This project retains the upstream MIT licence and attribution.
