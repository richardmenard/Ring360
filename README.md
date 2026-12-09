# Ring360

An offline-first SwiftUI research app for personal health data. It has safe Bluetooth discovery, local snapshots, transparent estimate labels, and an initial HealthKit import. It does **not** currently connect to or synchronize an Oura Ring.

## Install on an iPhone

1. Install the full Xcode app from the Mac App Store, then select it: `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`.
2. Open `Ring360.xcodeproj` in Xcode 16 or newer.
3. Set the target's Signing Team and replace `com.ring360.app` with a bundle identifier you own.
4. Connect an iPhone running iOS 17+, select it as the run destination, and Run.
5. On first use, grant Bluetooth and Health permissions as appropriate.

## Safety and present scope

- The scanner only discovers nearby BLE accessories. It does not connect, pair, write characteristics, reset the ring, or touch firmware.
- Battery, firmware, direct ring synchronization, background ring retrieval, fasting, metabolic tracking, and sensor decoding are not implemented yet and must remain labeled unavailable until physical testing validates them. A basic resting-heart-rate snapshot chart is present.
- Snapshots are stored in an iOS file-protected local file excluded from backup. Existing UserDefaults snapshots are migrated after a successful write. Storage and migration still need testing on a physical device; pairing secrets must use Keychain.
- Background Bluetooth synchronization is not enabled; it requires a tested connected peripheral workflow.

## Before implementing direct Oura support

Confirm the protocol, pairing behavior, compatibility with Oura Ring 4, and each project's license. Do not disconnect the official Oura app, reset the ring, or write any BLE characteristics without explicit permission.
