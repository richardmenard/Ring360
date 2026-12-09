import CoreBluetooth
import Foundation

/// Discovery only. No proprietary Oura commands, pairing changes, reset, or firmware writes occur here.
@MainActor
final class RingManager: NSObject, ObservableObject {
    enum State: Equatable { case idle, unavailable, scanning, discovered(String), connected(String), error(String) }
    @Published private(set) var state: State = .idle
    @Published private(set) var batteryPercent: Int?
    @Published private(set) var firmwareVersion: String?
    @Published private(set) var discoveredNames: [String] = []

    private var central: CBCentralManager?
    private var scanRequested = false

    func scan() {
        guard let central else {
            scanRequested = true
            self.central = CBCentralManager(delegate: self, queue: .main, options: [CBCentralManagerOptionShowPowerAlertKey: true])
            return
        }
        guard central.state == .poweredOn else { state = .unavailable; return }
        discoveredNames = []
        state = .scanning
        central.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
    }

    func stopScanning() { scanRequested = false; central?.stopScan(); state = .idle }

    // Intentionally not auto-connecting. A user must choose a discovered accessory once protocol compatibility is verified.
}

extension RingManager: CBCentralManagerDelegate {
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        let poweredOn = central.state == .poweredOn
        let isSettled = central.state != .unknown && central.state != .resetting
        Task { @MainActor in
            if poweredOn {
                if self.scanRequested { self.scanRequested = false; self.scan() }
                else if self.state == .unavailable { self.state = .idle }
            } else if isSettled {
                self.scanRequested = false
                self.state = .unavailable
            }
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber) {
        let name = peripheral.name ?? (advertisementData[CBAdvertisementDataLocalNameKey] as? String) ?? "Unnamed accessory"
        Task { @MainActor in
            guard !self.discoveredNames.contains(name) else { return }
            self.discoveredNames.append(name)
        }
    }
}
