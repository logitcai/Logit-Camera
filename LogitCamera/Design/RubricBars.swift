import CameraCore
import SwiftUI

/// 七项量表点评：分数条 + 证据（只用于展示，不参与是否拍摄的判断）。
struct RubricBars: View {
    let result: RubricResult
    let weights: [RubricCriterion: Double]
    let genreName: String

    private let anchors = (try? Knowledge.rubricAnchors()) ?? [:]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(String(format: "加权 %.1f / 4", result.weighted(weights)))
                    .font(.system(.subheadline, design: .monospaced, weight: .semibold))
                Spacer()
                Text("导演点评").font(.caption).foregroundStyle(.secondary)
            }
            ForEach(result.scores, id: \.criterion) { score in
                let criterionName = name(score.criterion)
                let unweighted = (weights[score.criterion] ?? 0) == 0
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(criterionName).font(.caption.weight(.semibold))
                        if unweighted {
                            Text("不计分").font(.caption2).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(score.score)").font(.system(.caption, design: .monospaced, weight: .semibold))
                    }
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.Palette.hairline)
                            Capsule().fill(score.score <= 1 ? Theme.Palette.warning : Theme.Palette.accent)
                                .frame(width: geometry.size.width * CGFloat(score.score) / 4)
                        }
                    }
                    .frame(height: 4)
                    .accessibilityHidden(true)
                    Text(score.evidence).font(.caption2).foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(unweighted ? "\(criterionName)（不计分）" : criterionName)
                .accessibilityValue("\(score.score) 分，满分 4 分。\(score.evidence)")
            }
        }
        .accessibilityIdentifier("camera.rubric")
    }

    private func name(_ criterion: RubricCriterion) -> String {
        criterion == .genre ? genreName : (anchors[criterion]?.name ?? criterion.rawValue)
    }

}
