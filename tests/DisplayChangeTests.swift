import AppKit

// Starts the overlay, moves its panel to where a stale launch frame can land after displays are
// rearranged, announces a display change and expects the panel back at the top of the notch screen.
@main struct DisplayChangeTests {
    @MainActor static func main() {
        setenv("ARGUS_BIN", "/usr/bin/true", 1) // no sessions, no chimes
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            let panel = NSApp.windows.first { $0 is NSPanel }!
            let screen = NSScreen.screens.first { $0.safeAreaInsets.top > 0 } ?? NSScreen.main!
            let expected = NSRect(x: screen.frame.minX, y: screen.frame.maxY - 600, width: screen.frame.width, height: 600)
            precondition(panel.frame == expected, "launch frame \(panel.frame), expected \(expected)")
            panel.setFrame(expected.offsetBy(dx: 300, dy: -200), display: true)
            NotificationCenter.default.post(name: NSApplication.didChangeScreenParametersNotification, object: NSApp)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                precondition(panel.frame == expected, "after a display change \(panel.frame), expected \(expected)")
                print("display change tests passed")
                exit(0)
            }
        }
        NotchApp.main()
    }
}
