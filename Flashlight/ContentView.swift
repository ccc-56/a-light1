import SwiftUI

struct ContentView: View {
    @StateObject private var torch = TorchController()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        VStack(spacing: 48) {
            Spacer()
            powerButton
            Text(statusText)
                .font(.headline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
            brightnessSlider
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .onChange(of: scenePhase) { phase in
            if phase == .active { torch.refresh() }
        }
        .onChange(of: torch.isOn) { isOn in
            UIApplication.shared.isIdleTimerDisabled = isOn
        }
    }

    private var statusText: String {
        if !torch.isAvailable { return "此设备没有闪光灯" }
        return torch.errorMessage ?? (torch.isOn ? "已开启" : "已关闭")
    }

    private var powerButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            torch.toggle()
        } label: {
            Image(systemName: "power")
                .font(.system(size: 80, weight: .medium))
                .foregroundStyle(torch.isOn ? Color.black : Color.white)
                .frame(width: 220, height: 220)
                .background(buttonBackground)
                .clipShape(Circle())
                .contentShape(Circle())
                .shadow(color: torch.isOn ? .yellow.opacity(0.6) : .clear, radius: 40)
        }
        .buttonStyle(.plain)
        .disabled(!torch.isAvailable)
        .animation(.easeOut(duration: 0.15), value: torch.isOn)
        .accessibilityLabel("手电筒")
        .accessibilityValue(torch.isOn ? "已开启" : "已关闭")
    }

    @ViewBuilder
    private var buttonBackground: some View {
        if torch.isOn {
            Color.yellow
        } else {
            Image("OffButton")
                .resizable()
                .scaledToFill()
                .overlay(Color.black.opacity(0.2))
        }
    }

    private var brightnessSlider: some View {
        HStack(spacing: 16) {
            Image(systemName: "sun.min")
            Slider(value: $torch.brightness, in: 0.1...1)
                .tint(.yellow)
                .accessibilityLabel("亮度")
            Image(systemName: "sun.max")
        }
        .foregroundStyle(.secondary)
        .disabled(!torch.isAvailable)
    }
}
