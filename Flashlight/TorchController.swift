import AVFoundation
import Combine

@MainActor
final class TorchController: ObservableObject {
    @Published private(set) var isOn = false
    @Published private(set) var errorMessage: String?
    @Published var brightness: Float = 1 {
        didSet {
            if isOn { turnOn() }
        }
    }

    let isAvailable: Bool

    private let device: AVCaptureDevice?
    private var observation: NSKeyValueObservation?

    init() {
        let device = AVCaptureDevice.default(for: .video)
        self.device = device
        isAvailable = device?.hasTorch ?? false

        // The system can switch the torch off itself (Control Center, overheating, backgrounding).
        observation = device?.observe(\.isTorchActive) { [weak self] _, _ in
            Task { @MainActor in self?.refresh() }
        }
        refresh()
    }

    func toggle() {
        if isOn { turnOff() } else { turnOn() }
    }

    func refresh() {
        isOn = device?.isTorchActive ?? false
    }

    private func turnOn() {
        configure { device in
            try device.setTorchModeOn(level: brightness)
            isOn = true
        }
    }

    private func turnOff() {
        configure { device in
            device.torchMode = .off
            isOn = false
        }
    }

    private func configure(_ change: (AVCaptureDevice) throws -> Void) {
        guard let device, device.hasTorch, device.isTorchAvailable else {
            isOn = false
            errorMessage = "闪光灯暂时不可用，请稍后再试"
            return
        }
        do {
            try device.lockForConfiguration()
            defer { device.unlockForConfiguration() }
            try change(device)
            errorMessage = nil
        } catch {
            refresh()
            errorMessage = "无法控制闪光灯，请稍后再试"
        }
    }
}
