import CoreGraphics
import Foundation
import QuickCore

private var failures = 0

private func expect(_ condition: Bool, _ message: String, file: String = #fileID, line: Int = #line) {
    guard condition else {
        failures += 1
        fputs("FAIL \(message) (\(file):\(line))\n", stderr)
        return
    }
    fputs("ok \(message)\n", stdout)
}

private func runGeometryTests() {
    let center = CGPoint(x: 180, y: 180)
    let top = CGPoint(x: 180, y: 10)
    expect(RadialGeometry.slot(pointer: top, panelCenter: center, previous: nil) == 0, "slot 0 at top")

    let nearCenter = CGPoint(x: 182, y: 178)
    expect(RadialGeometry.slot(pointer: nearCenter, panelCenter: center, previous: nil) == nil, "dead zone")

    let origin = RadialGeometry.clampedPanelOrigin(
        cursor: CGPoint(x: 20, y: 20),
        panelSize: 360,
        visibleMinX: 0,
        visibleMinY: 0,
        visibleMaxX: 1200,
        visibleMaxY: 800,
        margin: 16
    )
    expect(origin.x >= 16 && origin.y >= 16, "clamped origin inside visible frame")

    let icon = RadialGeometry.iconCenter(for: 0, in: 360)
    expect(icon.y < 180 && icon.x > 180, "slot 0 icon in upper-right wedge near 12 o'clock")

    let outer: CGFloat = 140
    let deg30 = 30.0 * .pi / 180
    let outerWedge0 = CGPoint(
        x: center.x + outer * sin(deg30),
        y: center.y - outer * cos(deg30)
    )
    expect(RadialGeometry.slot(pointer: outerWedge0, panelCenter: center, previous: nil) == 0, "outer wedge 0 at 30°")

    let deg50 = 50.0 * .pi / 180
    let outerWedge1 = CGPoint(
        x: center.x + outer * sin(deg50),
        y: center.y - outer * cos(deg50)
    )
    expect(RadialGeometry.slot(pointer: outerWedge1, panelCenter: center, previous: nil) == 1, "outer wedge 1 at 50°")

    let clampedCursor = CGPoint(x: 300, y: 300)
    expect(
        RadialGeometry.slot(
            pointer: clampedCursor,
            panelCenter: center,
            previous: nil,
            gestureAnchor: clampedCursor
        ) == nil,
        "no selection until pointer moves from gesture anchor"
    )

    let movedTowardTop = CGPoint(x: 285, y: 220)
    expect(
        RadialGeometry.slot(
            pointer: movedTowardTop,
            panelCenter: center,
            previous: nil,
            gestureAnchor: clampedCursor
        ) != nil,
        "selection after moving from anchor past screen-edge clamp offset"
    )
}

private func runSnippetTests() {
    expect(SlotSnippetBuilder.snippet(from: SlotRecordDTO()) == nil, "empty record")

    let github = SlotSnippetBuilder.snippet(from: SlotRecordDTO(pasteValue: "https://github.com/prathikmurthy"))
    expect(github?.label == "github.com", "host label")
    expect(github?.fallbackSymbolName == "link", "link symbol")

    let titled = SlotSnippetBuilder.snippet(from: SlotRecordDTO(
        label: "GitHub",
        pasteValue: "https://github.com/prathikmurthy"
    ))
    expect(titled?.label == "GitHub", "custom title")

    let email = SlotSnippetBuilder.snippet(from: SlotRecordDTO(pasteValue: "me@example.com"))
    expect(email?.fallbackSymbolName == "envelope.fill", "email symbol")

    let accent = SlotSnippetBuilder.snippet(from: SlotRecordDTO(
        pasteValue: "https://github.com/foo",
        accentColorHex: "FF00AA"
    ))
    expect(accent?.iconColorHex == "FF00AA", "accent hex")

    expect(SlotSnippetBuilder.httpHost(in: "https://www.linkedin.com/in/me") == "www.linkedin.com", "parse host")
    expect(SlotSnippetBuilder.httpHost(in: "not a url") == nil, "reject non-url")
}

runGeometryTests()
runSnippetTests()

if failures > 0 {
    fputs("\n\(failures) test(s) failed\n", stderr)
    exit(1)
}
fputs("\nAll QuickCore self-tests passed.\n", stdout)