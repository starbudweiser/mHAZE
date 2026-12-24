// Sonde : appli au premier plan, puis pile des fenêtres de chaque écran avec la place et l'opacité des voiles.
// Usage : swift sonde.swift <pid de mHAZE> [relevés] [intervalle en s]
import AppKit
let pid = Int32(CommandLine.arguments[1])!, n = Int(CommandLine.arguments.dropFirst(2).first ?? "1")!, dt = Double(CommandLine.arguments.dropFirst(3).first ?? "1")!
var last = ""
for _ in 0..<n {
    RunLoop.main.run(until: Date().addingTimeInterval(0.01))
    let l = (CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], 0) as? [[String: Any]] ?? []).filter { $0["kCGWindowLayer"] as? Int == 0 }
    let s = l.map { w -> String in
        let b = CGRect(dictionaryRepresentation: w["kCGWindowBounds"] as! NSDictionary)!, mine = w["kCGWindowOwnerPID"] as? Int32 == pid
        return mine && b.width > 1000 ? String(format: "[VOILE %.3f x=%.0f]", w["kCGWindowAlpha"] as? Double ?? -1, b.minX) : "\(w["kCGWindowOwnerName"] ?? "?")(\(Int(b.minX)),\(Int(b.width))x\(Int(b.height)))"
    }.joined(separator: " > ")
    let line = "\(NSWorkspace.shared.frontmostApplication?.localizedName ?? "nil") | \(s)"
    if line != last { print(line); last = line }
    Thread.sleep(forTimeInterval: dt)
}
