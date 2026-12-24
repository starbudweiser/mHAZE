import AppKit

let args = CommandLine.arguments
// Essais sans fenêtre : `--selftest`, `--capture <écran> <dark|sand> <fichier.png>`.
if args.contains("--selftest") { exit(MainActor.assumeIsolated { SelfTest.run() }) }
if let i = args.firstIndex(of: "--capture"), i + 3 < args.count { exit(MainActor.assumeIsolated { Capture.run(args[i + 1], args[i + 2], args[i + 3]) }) }
let app = NSApplication.shared
let delegate = MainActor.assumeIsolated { AppDelegate() }
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
