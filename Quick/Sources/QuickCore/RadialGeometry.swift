import CoreGraphics
import Foundation

public enum RadialLayout {
    public static let slotCount = 8
}

public enum RadialGeometry {
    public static let panelSize: CGFloat = 360
    public static let screenMargin: CGFloat = 16
    public static let outerRadius: CGFloat = 156
    public static let innerRadius: CGFloat = 58
    public static let deadZoneRadius: CGFloat = 46
    /// Minimum pointer travel from the gesture anchor before a wedge can be selected (avoids accidental paste on tap or when the panel is clamped at a screen edge).
    public static let gestureActivationRadius: CGFloat = 20
    public static let iconOrbitRadius: CGFloat = (outerRadius + innerRadius) / 2
    public static let hysteresisDegrees: Double = 6
    public static let slotCount = RadialLayout.slotCount

    public static func slotMidAngleRadians(_ slot: Int) -> CGFloat {
        let start = -CGFloat.pi / 2
        let step = (2 * CGFloat.pi) / CGFloat(slotCount)
        return start + CGFloat(slot) * step + step / 2
    }

    public static func iconCenter(for slot: Int, in panelSize: CGFloat) -> CGPoint {
        let center = CGPoint(x: panelSize / 2, y: panelSize / 2)
        let angle = slotMidAngleRadians(slot)
        return CGPoint(
            x: center.x + iconOrbitRadius * cos(angle),
            y: center.y + iconOrbitRadius * sin(angle)
        )
    }

    public static func wedgeStartAngleRadians(_ slot: Int) -> CGFloat {
        let step = (2 * CGFloat.pi) / CGFloat(slotCount)
        return -CGFloat.pi / 2 + CGFloat(slot) * step
    }

    public static func wedgeEndAngleRadians(_ slot: Int) -> CGFloat {
        wedgeStartAngleRadians(slot) + (2 * CGFloat.pi) / CGFloat(slotCount)
    }

    public static func pointerAngleDegrees(from center: CGPoint, to point: CGPoint) -> Double {
        let dx = Double(point.x - center.x)
        let dy = Double(point.y - center.y)
        var deg = atan2(dx, -dy) * 180 / .pi
        if deg < 0 { deg += 360 }
        return deg
    }

    public static func distance(from center: CGPoint, to point: CGPoint) -> CGFloat {
        hypot(point.x - center.x, point.y - center.y)
    }

    public static func slot(
        pointer: CGPoint,
        panelCenter: CGPoint,
        previous: Int?,
        gestureAnchor: CGPoint,
        activationRadius: CGFloat = gestureActivationRadius
    ) -> Int? {
        if distance(from: gestureAnchor, to: pointer) < activationRadius {
            return nil
        }
        return slot(pointer: pointer, panelCenter: panelCenter, previous: previous)
    }

    public static func slot(pointer: CGPoint, panelCenter: CGPoint, previous: Int?) -> Int? {
        let dist = distance(from: panelCenter, to: pointer)
        if dist <= deadZoneRadius {
            return nil
        }

        let angle = pointerAngleDegrees(from: panelCenter, to: pointer)
        guard let index = wedgeIndex(containingPointerAngle: angle, panelCenter: panelCenter) else {
            return nil
        }

        if let previous, previous != index {
            let prevCenter = pointerDegrees(atWedgeMid: previous, panelCenter: panelCenter)
            var delta = abs(angle - prevCenter)
            if delta > 180 { delta = 360 - delta }
            let sector = 360.0 / Double(slotCount)
            let boundary = sector / 2 - hysteresisDegrees / 2
            if delta < boundary {
                return previous
            }
        }

        return index
    }

    /// Matches `RadialWedgeShape` / canvas wedges (not the legacy centered-sector buckets).
    private static func wedgeIndex(containingPointerAngle angle: Double, panelCenter: CGPoint) -> Int? {
        for slot in 0 ..< slotCount {
            let start = pointerDegrees(onWedgeBoundary: slot, isStart: true, panelCenter: panelCenter)
            let end = pointerDegrees(onWedgeBoundary: slot, isStart: false, panelCenter: panelCenter)
            if pointerAngle(angle, inWedgeFrom: start, to: end) {
                return slot
            }
        }
        return nil
    }

    private static func pointerDegrees(onWedgeBoundary slot: Int, isStart: Bool, panelCenter: CGPoint) -> Double {
        let radians = isStart ? wedgeStartAngleRadians(slot) : wedgeEndAngleRadians(slot)
        let probe = CGPoint(
            x: panelCenter.x + 100 * cos(radians),
            y: panelCenter.y + 100 * sin(radians)
        )
        return pointerAngleDegrees(from: panelCenter, to: probe)
    }

    private static func pointerDegrees(atWedgeMid slot: Int, panelCenter: CGPoint) -> Double {
        let radians = slotMidAngleRadians(slot)
        let probe = CGPoint(
            x: panelCenter.x + 100 * cos(radians),
            y: panelCenter.y + 100 * sin(radians)
        )
        return pointerAngleDegrees(from: panelCenter, to: probe)
    }

    /// Wedge sweep follows canvas wedge paths: clockwise in pointer-angle space from `start` to `end`.
    private static func pointerAngle(_ angle: Double, inWedgeFrom start: Double, to end: Double) -> Bool {
        let a = angle
        if start < end {
            return a >= start && a < end
        }
        if start > end {
            return a >= start || a < end
        }
        return false
    }

    public static func clampedPanelOrigin(
        cursor: CGPoint,
        panelSize: CGFloat,
        visibleMinX: CGFloat,
        visibleMinY: CGFloat,
        visibleMaxX: CGFloat,
        visibleMaxY: CGFloat,
        margin: CGFloat = screenMargin
    ) -> CGPoint {
        var origin = CGPoint(
            x: cursor.x - panelSize / 2,
            y: cursor.y - panelSize / 2
        )

        let minX = visibleMinX + margin
        let minY = visibleMinY + margin
        let maxX = visibleMaxX - panelSize - margin
        let maxY = visibleMaxY - panelSize - margin

        origin.x = max(minX, min(origin.x, maxX))
        origin.y = max(minY, min(origin.y, maxY))
        return origin
    }
}