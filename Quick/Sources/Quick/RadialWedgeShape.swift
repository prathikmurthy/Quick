import QuickCore
import SwiftUI

/// Annular wedge matching `RadialMenuView` geometry (for precise hit targets).
struct RadialWedgeShape: Shape {
    var slotIndex: Int
    var innerRadius: CGFloat = RadialGeometry.innerRadius
    var outerRadius: CGFloat = RadialGeometry.outerRadius

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let start = RadialGeometry.wedgeStartAngleRadians(slotIndex)
        let end = RadialGeometry.wedgeEndAngleRadians(slotIndex)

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