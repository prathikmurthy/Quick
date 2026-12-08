import QuicklyCore
import SwiftUI

final class RadialMenuViewModel: ObservableObject {
    @Published var selectedSlot: Int?
    @Published var appearanceProgress: CGFloat = 0
}

struct RadialMenuView: View {
    @ObservedObject var viewModel: RadialMenuViewModel
    var slots: [RadialSlot]
    var centerCaption: String = "Cancel"

    private let size = RadialGeometry.panelSize
    private let defaultHighlight = Color(red: 0.93, green: 0.36, blue: 0.44)
    private let ringStroke = Color.white.opacity(0.14)

    private var selectedSlotModel: RadialSlot? {
        guard let slot = viewModel.selectedSlot, slots.indices.contains(slot) else { return nil }
        return slots[slot]
    }

    private var selectedSnippet: Snippet? {
        selectedSlotModel?.snippet
    }

    private var selectedTitle: String? {
        selectedSlotModel?.ringTitle
    }

    var body: some View {
        ZStack {
            dimmingField
            menuBody
                .scaleEffect(0.88 + 0.12 * viewModel.appearanceProgress)
                .opacity(Double(viewModel.appearanceProgress))
                .animation(.spring(response: 0.34, dampingFraction: 0.84), value: viewModel.appearanceProgress)
        }
        .frame(width: size, height: size)
    }

    private var dimmingField: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color.black.opacity(0.2), Color.black.opacity(0.04), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: size / 2
                )
            )
            .frame(width: size, height: size)
    }

    private var menuBody: some View {
        ZStack {
            wedgeCanvas
            slotIcons
            centerHub
        }
        .frame(width: size, height: size)
        .background {
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: outerDiameter, height: outerDiameter)
                .shadow(color: .black.opacity(0.35), radius: 28, y: 10)
        }
        .overlay {
            Circle()
                .strokeBorder(ringStroke, lineWidth: 1)
                .frame(width: outerDiameter, height: outerDiameter)
        }
    }

    private var outerDiameter: CGFloat { RadialGeometry.outerRadius * 2 + 8 }

    private var wedgeCanvas: some View {
        Canvas { context, canvasSize in
            let center = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
            let inner = RadialGeometry.innerRadius
            let outer = RadialGeometry.outerRadius

            for slot in slots {
                let start = RadialGeometry.wedgeStartAngleRadians(slot.id)
                let end = RadialGeometry.wedgeEndAngleRadians(slot.id)
                let wedge = wedgePath(
                    center: center,
                    innerRadius: inner,
                    outerRadius: outer,
                    start: start,
                    end: end
                )

                let isSelected = viewModel.selectedSlot == slot.id
                if isSelected {
                    let accent = slot.accentColor ?? defaultHighlight
                    context.fill(
                        wedge,
                        with: .color(accent.opacity(slot.isEmpty ? 0.22 : 0.42))
                    )
                } else if !slot.isEmpty {
                    context.fill(wedge, with: .color(Color.white.opacity(0.04)))
                }

                context.stroke(wedge, with: .color(ringStroke), lineWidth: 0.75)

                var divider = Path()
                divider.move(to: CGPoint(
                    x: center.x + inner * cos(start),
                    y: center.y + inner * sin(start)
                ))
                divider.addLine(to: CGPoint(
                    x: center.x + outer * cos(start),
                    y: center.y + outer * sin(start)
                ))
                context.stroke(divider, with: .color(ringStroke), lineWidth: 0.75)
            }
        }
        .frame(width: size, height: size)
        .animation(.easeOut(duration: 0.1), value: viewModel.selectedSlot)
    }

    private var slotIcons: some View {
        ForEach(slots) { slot in
            let center = RadialGeometry.iconCenter(for: slot.id, in: size)
            let selected = viewModel.selectedSlot == slot.id
            Group {
                if let snippet = slot.snippet {
                    iconBadge(snippet: snippet, title: slot.ringTitle, selected: selected)
                } else if let title = slot.ringTitle {
                    titledEmptyMarker(title: title, selected: selected)
                } else {
                    emptySlotMarker(selected: selected)
                }
            }
            .position(center)
        }
    }

    private func iconBadge(snippet: Snippet, title: String?, selected: Bool) -> some View {
        VStack(spacing: 4) {
            SiteIconView(snippet: snippet, diameter: 40, iconPadding: 6)
                .overlay {
                    Circle()
                        .stroke(Color.white.opacity(selected ? 0.65 : 0.22), lineWidth: selected ? 2 : 1)
                }
                .shadow(color: .black.opacity(selected ? 0.28 : 0.12), radius: selected ? 10 : 4, y: 2)

            if let title {
                Text(title)
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .foregroundStyle(selected ? Color.white : Color.white.opacity(0.72))
                    .lineLimit(1)
                    .frame(maxWidth: 72)
            }
        }
        .scaleEffect(selected ? 1.08 : 1)
        .animation(.easeOut(duration: 0.1), value: selected)
    }

    private func titledEmptyMarker(title: String, selected: Bool) -> some View {
        VStack(spacing: 4) {
            emptySlotMarker(selected: selected)
            Text(title)
                .font(.system(size: 9, weight: .semibold, design: .rounded))
                .foregroundStyle(selected ? Color.white : Color.white.opacity(0.55))
                .lineLimit(1)
                .frame(maxWidth: 72)
        }
    }

    private func emptySlotMarker(selected: Bool) -> some View {
        Circle()
            .strokeBorder(
                Color.white.opacity(selected ? 0.35 : 0.12),
                style: StrokeStyle(lineWidth: 1, dash: selected ? [] : [3, 4])
            )
            .frame(width: 16, height: 16)
            .opacity(selected ? 0.9 : 0.45)
    }

    private var centerHub: some View {
        ZStack {
            Circle()
                .fill(.regularMaterial)
                .frame(width: RadialGeometry.innerRadius * 2 - 4, height: RadialGeometry.innerRadius * 2 - 4)
                .overlay {
                    Circle()
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                }

            if let title = selectedTitle {
                VStack(spacing: 6) {
                    if let snippet = selectedSnippet {
                        SiteIconView(snippet: snippet, diameter: 36, iconPadding: 5)
                            .shadow(color: .black.opacity(0.15), radius: 6, y: 2)
                    }
                    Text(title)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .frame(maxWidth: RadialGeometry.innerRadius * 1.6)
                }
                .transition(.opacity.combined(with: .scale(scale: 0.94)))
            } else {
                VStack(spacing: 4) {
                    Image(systemName: "circle.dotted")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text(centerCaption)
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .animation(.easeOut(duration: 0.12), value: viewModel.selectedSlot)
    }

    private func wedgePath(
        center: CGPoint,
        innerRadius: CGFloat,
        outerRadius: CGFloat,
        start: CGFloat,
        end: CGFloat
    ) -> Path {
        var path = Path()
        path.addArc(
            center: center,
            radius: outerRadius,
            startAngle: .radians(Double(start)),
            endAngle: .radians(Double(end)),
            clockwise: false
        )
        path.addArc(
            center: center,
            radius: innerRadius,
            startAngle: .radians(Double(end)),
            endAngle: .radians(Double(start)),
            clockwise: true
        )
        path.closeSubpath()
        return path
    }
}