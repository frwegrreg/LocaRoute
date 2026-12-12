# LocaRoute

LocaRoute is an independent, MIT-licensed derivative of [Locus by ChrisMack32](https://github.com/ChrisMack32/Locus). It retains the upstream location engine and adds a separate app identity so it can be installed alongside the original app.

## Current baseline

This LocaRoute fork is an **early working-source iteration**, not a completed LiveLoc-style redesign. It retains the upstream map, joystick, route planner, GPX import/export, pairing, and LocalDevVPN integration.

- Separate bundle identifier: `com.locaroute.app`
- App display name: `LocaRoute`
- LocalDevVPN return scheme: `locaroute://`
- Original location engine and `Vendor/idevice` code retained
- One-tap teleport now opens LocalDevVPN when needed and queues the selected point
- On return to LocaRoute, the app checks the tunnel briefly and resumes the queued teleport if it is ready
- Joystick and route playback now check tunnel availability before starting
- Original MIT license retained; see `LICENSE`

## Important cellular limitation

The upstream setup instructions require the first teleport to be started on Wi-Fi. A session may then continue over cellular. This fork does **not** claim to solve fresh cellular-only startup. The new handoff only automates opening LocalDevVPN and resuming a queued teleport after the tunnel is detected; it does not bypass the upstream first-connection network limitation. The app cannot silently enable another app's VPN or toggle Airplane Mode; iOS controls those actions. The LocalDevVPN URL handoff can open the VPN app after a user action, but iOS may require the user to confirm or activate the tunnel.

The next engineering task is to investigate the upstream tunnel bootstrap and pairing path on the target iOS release, then implement and test a LiveLoc-inspired interface. Any cellular-only startup change must be tested on a physical device and must not be described as working until verified.

## Build requirements

A native iOS build requires macOS and Xcode. Windows alone cannot compile or sign this SwiftUI iOS app. From macOS, install XcodeGen, then run:

```sh
brew install xcodegen
xcodegen generate
open LocaRoute.xcodeproj
```

In Xcode, choose your Apple Personal Team under Signing & Capabilities. Use your own unique bundle identifier if `com.locaroute.app` is already taken in your signing setup.

## Install with Sideloadly

After building/exporting a signed IPA on macOS, transfer the IPA to Windows and install it with Sideloadly. A free Personal Team provisioning profile expires after a limited period and requires reinstalling/re-signing. This ZIP is source code; it is not a ready-to-install IPA.

## Upstream and attribution

LocaRoute is based on the source project by ChrisMack32. The `Vendor/idevice` component is separately MIT-licensed. This derivative is not affiliated with or endorsed by the upstream author, Apple, or LocalDevVPN. Preserve the copyright and license notices when redistributing.
