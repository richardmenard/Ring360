# Ring 4 interoperability research — 2026-12-09

## Decision

Ring360 must not claim a direct Oura Ring 4 connection yet. It is technically plausible, but a ring already connected to the official Oura app appears to reject another app's key. The available Ring 4 projects indicate that taking ownership requires re-enrollment and may require a factory reset. That is outside the authorization given for this project.

## Sources reviewed

| Project | What it is | Ring 4 applicability | License / integration decision |
|---|---|---|---|
| [Mellow](https://github.com/ManiForoughi2/mellow) | Native SwiftUI app with Rust transport/decoder core | Its repository says it can read Ring 4 measurements, but live end-to-end streaming has only been verified on its author's ring; it says existing official-app enrollment rejects its own key. | GPL-3.0. Do not copy or link its code into a prospective proprietary/App Store Ring360 build. It can be used only as a research reference unless Ring360 is relicensed compatibly. |
| [open_oura](https://github.com/Th0rgal/open_oura) | Rust toolkit describing Gen 3/4/5 BLE, decoders, local storage and algorithms | Repository metadata describes Gen 3/4/5 support. Ring360 needs an independent test of the current Ring 4 firmware and iOS transport. | MIT according to its repository metadata. Confirm the actual `LICENSE` at the pinned commit before importing any code or notices. |
| [Open Ring](https://github.com/stawiski/open-ring) | An open hardware/firmware smart-ring project | Not an Oura driver or protocol implementation. | Parts use different licenses. It is not a dependency for Oura support. |
| [stanica/open-oura](https://github.com/stanica/open-oura) | A clean-room Gen 3 reverse-engineering guide | Gen 3 focused, not evidence of Ring 4 support. | Research instructions only; it describes extracting/decompiling official binaries, which is not part of Ring360's plan. |

## Practical constraints

- Ring 4 does not expose the standard BLE Heart Rate Service for its health data; authenticated proprietary GATT communication is required.
- Mellow reports raw movement, inter-beat intervals and temperature instead of sleep stages and steps. Therefore Ring360 will keep sleep stages, steps, readiness, recovery, and resilience as independently calculated results—not as ring-measured fields.
- No reset, re-enrollment, key installation, pairing change, GATT write, or firmware action may be initiated without specific user approval.
- A firmware update can change the protocol. Compatibility must be recorded against the observed firmware version during a physical iPhone test.
- Battery and firmware must be read from the ring rather than estimated. [Ring 4 protocol notes](https://github.com/Defying/oura-ring4-ble/blob/main/docs/protocol-notes.md) describe a proprietary battery request; availability and authentication on the user's firmware remain unverified. [open_oura](https://github.com/Th0rgal/open_oura) reports device information and battery support but has not established compatibility with this particular Ring 4. Ring360 does not yet send these commands. Firmware detection is separate from firmware updates, which are out of scope without explicit permission.

## Next safe physical test

1. Install the current Ring360 baseline on the user's iPhone.
2. Run the scanner while the official Oura connection remains untouched.
3. Save only device discovery metadata and user-visible advertised name/RSSI; do not connect.
4. Decide, with explicit permission, whether an authenticated protocol experiment is acceptable. If not, keep Ring360 HealthKit-first.

## Attribution notes

The source summary above reflects the project documentation on the linked repositories, checked on 2026-12-09. It is not a legal opinion. Review licenses and Oura's current terms before distribution.
