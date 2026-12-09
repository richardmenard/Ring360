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

    private var central: CBCentralManager!
    private var ring: CBPeripheral?

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main, options: [CBCentralManagerOptionShowPowerAlertKey: true])
    }

    func scan() {
        guard central.state == .poweredOn else { state = .unavailable; return }
        discoveredNames = []
        state = .scanning
        central.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
    }

    func stopScanning() { central.stopScan(); state = .idle }

    // Intentionally not auto-connecting. A user must choose a discovered accessory once protocol compatibility is verified.
}

extension RingManager: CBCentralManagerDelegate {
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        Task { @MainActor in
            if central.state != .poweredOn { self.state = .unavailable }
        }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber) {
        let name = peripheral.name ?? (advertisementData[CBAdvertisementDataLocalNameKey] as? String) ?? "Unnamed accessory"
        Task { @MainActor in
            guard !self.discoveredNames.contains(name) else { return }
            self.discoveredNames.append(name)
            self.state = .discovered(name)
        }
    }
}
