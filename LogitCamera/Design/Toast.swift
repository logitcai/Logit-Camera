import SwiftUI

struct ToastAction {
    let title: String
    let run: () -> Void
}

/// 单行细线提示。错误类使用 warning 色；接管提示可带「恢复 AI」。
struct Toast: View {
    let text: String
    let isWarning: Bool
    var action: ToastAction?

    var body: some View {
        HStack(spacing: 10) {
            if isWarning {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(.caption2, weight: .semibold))
                    .foregroundStyle(Theme.Palette.warning)
                    .accessibilityHidden(true)
            }
            Text(text)
                .font(Theme.Typeface.body)
                .foregroundStyle(isWarning ? Theme.Palette.warning : Theme.Palette.ink)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            if let action {
                Rectangle().fill(Theme.Palette.hairline).frame(width: 1, height: 14)
                    .accessibilityHidden(true)
                Button(action.title, action: action.run)
                    .font(Theme.Typeface.body.weight(.semibold))
                    .foregroundStyle(Theme.Palette.accent)
                    .frame(minHeight: Theme.Metric.minTapTarget)
                    .accessibilityIdentifier("toast.action")
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 38)
        .background(Color.black.opacity(0.78), in: Capsule())
        .overlay(Capsule().stroke(isWarning ? Theme.Palette.warning.opacity(0.6) : Theme.Palette.hairline,
                                  lineWidth: 1))
        .hudTypeSize()
        .accessibilityElement(children: .combine)
        .accessibilityHint(action.map { "轻点两下以\($0.title)" } ?? "")
        .accessibilityAddTraits(.updatesFrequently)
        .accessibilityIdentifier("camera.notice")
        .onAppear { AccessibilityNotification.Announcement(text).post() }
        .onChange(of: text) { _, value in AccessibilityNotification.Announcement(value).post() }
    }
}

#Preview {
    VStack(spacing: 12) {
        Toast(text: "你接管了光圈 · AI 已停止", isWarning: false, action: ToastAction(title: "恢复 AI") {})
        Toast(text: "AI 密钥无效或额度不足", isWarning: true)
    }
    .padding()
    .background(.black)
}
