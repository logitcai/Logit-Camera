import CameraCore
import SwiftUI

/// 顶部一行：画幅 ｜ 实时硬件读数 ｜ 手动拨盘与设置。
/// 读数颜色说明谁设定了它：AI 青色、用户白色、系统自动灰色。
struct HUDReadoutBar: View {
    let model: CameraModel
    @Binding var dialOpen: Bool

    private var state: CameraState { model.state }

    var body: some View {
        HStack(spacing: 6) {
            ratioMenu
            Spacer(minLength: 2)
            readout
                .contentShape(Rectangle())
                .onTapGesture { toggleDial() }
                .accessibilityAction(named: dialOpen ? "收起手动拨盘" : "展开手动拨盘") { toggleDial() }
            Spacer(minLength: 2)
            HStack(spacing: 2) {
                iconButton("camera.filters", label: "滤镜",
                           hint: model.showsLookStrip ? "收起滤镜条" : "展开实时滤镜条",
                           selected: model.showsLookStrip, action: toggleLooks)
                    .accessibilityIdentifier("camera.looks")
                iconButton("dial.low", label: "手动光圈与曝光",
                           hint: dialOpen ? "收起手动拨盘" : "展开手动光圈与曝光拨盘",
                           selected: dialOpen, action: toggleDial)
                    .accessibilityIdentifier("camera.controls")
                iconButton("gearshape", label: "设置", hint: "打开相机与 AI 设置",
                           selected: false) { model.showsSettings = true }
                    .accessibilityIdentifier("camera.aiSettings")
            }
        }
        .padding(.horizontal, 10)
        .frame(height: Theme.Metric.hudHeight)
        .hudTypeSize()
    }

    private func toggleDial() {
        withAnimation(.snappy(duration: 0.25)) {
            dialOpen.toggle()
            if dialOpen { model.showsLookStrip = false }
        }
    }

    private func toggleLooks() {
        withAnimation(.snappy(duration: 0.25)) {
            model.showsLookStrip.toggle()
            if model.showsLookStrip { dialOpen = false }
        }
    }

    private var readout: some View {
        HStack(spacing: 10) {
            Text(CameraText.aperture(state.aperture))
                .foregroundStyle(Theme.color(for: model.origin(isManual: state.selectedAperture != nil)))
                .accessibilityLabel(CameraText.aperture(state.aperture))
                .accessibilityHint("实际光圈，\(originText(model.origin(isManual: state.selectedAperture != nil)))")
                .accessibilityIdentifier("camera.aperture")
            value("ISO", state.iso.map { String(Int($0.rounded())) } ?? "—",
                  accessibilityName: "ISO",
                  origin: model.origin(isManual: state.selectedISO != nil))
            value(nil, CameraText.shutter(state.exposureSeconds),
                  accessibilityName: "快门",
                  origin: model.origin(isManual: state.selectedShutter != nil))
            value("EV", CameraText.bias(state.exposureBias),
                  accessibilityName: "曝光补偿",
                  origin: model.origin(isManual: abs(state.exposureBias) >= 0.05))
        }
        .font(Theme.Typeface.readout)
        .contentTransition(.numericText())
        .animation(.snappy(duration: 0.2), value: state.aperture)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .accessibilityElement(children: .contain)
    }

    private func value(_ label: String?, _ text: String, accessibilityName: String, origin: ValueOrigin) -> some View {
        HStack(spacing: 3) {
            if let label {
                Text(label).font(Theme.Typeface.label).foregroundStyle(Theme.Palette.inkTertiary)
            }
            Text(text).foregroundStyle(Theme.color(for: origin))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(accessibilityName) \(text)")
        .accessibilityValue(originText(origin))
    }

    private func originText(_ origin: ValueOrigin) -> String {
        switch origin {
        case .automatic: "系统自动"
        case .user: "手动设定"
        case .ai: "AI 设定"
        }
    }

    private var ratioMenu: some View {
        Menu {
            Section(model.agent.isEnabled ? "AI 正在选择画幅 · 手动选择将停止 AI" : "照片画幅") {
                ForEach(FrameRatio.allCases) { ratio in
                    Button {
                        model.setRatio(ratio)
                    } label: {
                        if state.ratio == ratio {
                            Label(ratio.rawValue, systemImage: "checkmark")
                        } else {
                            Text(ratio.rawValue)
                        }
                    }
                    .accessibilityIdentifier("ratio.\(ratio.rawValue)")
                }
            }
        } label: {
            HStack(spacing: 4) {
                Text(state.ratio.rawValue).font(Theme.Typeface.readoutLarge)
                Image(systemName: "chevron.down").font(.system(size: 8, weight: .bold))
                    .foregroundStyle(Theme.Palette.inkTertiary)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(Theme.color(for: model.origin(isManual: state.ratio != .standard)))
            .padding(.horizontal, 10)
            .frame(minWidth: Theme.Metric.minTapTarget, minHeight: Theme.Metric.minTapTarget)
            .overlay(Capsule().stroke(Theme.Palette.hairline, lineWidth: 1).padding(.vertical, 6))
        }
        .accessibilityLabel("照片画幅")
        .accessibilityValue(state.ratio.rawValue)
        .accessibilityHint("选择照片纵横比")
        .accessibilityIdentifier("camera.ratio")
    }

    private func iconButton(_ symbol: String, label: String, hint: String, selected: Bool,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: selected ? .semibold : .regular))
                .foregroundStyle(selected ? Theme.Palette.ink : Theme.Palette.inkSecondary)
                .frame(width: 34, height: 34)
                .background(selected ? Color.white.opacity(0.14) : .clear, in: Circle())
                .frame(width: Theme.Metric.minTapTarget, height: Theme.Metric.minTapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityHint(hint)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
