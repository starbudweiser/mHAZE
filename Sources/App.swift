// mHAZE — démarrage, fenêtre (taille calée sur son contenu), menus.
import AppKit
import Carbon.HIToolbox
import SwiftUI

/// Tailles : textes (100 à 150 %) et fenêtre, dont la hauteur suit le contenu pour que rien ne soit coupé.
@MainActor
enum Sizes {
    static let texts = Config.textScales
    static var text: CGFloat { CGFloat(Model.shared.config.textScale) }
    static var base = NSSize(width: 690, height: 498)
    static var area: NSSize { (AppDelegate.shared?.window?.screen ?? NSScreen.main)?.visibleFrame.size ?? NSSize(width: 1280, height: 720) }
    static func measure() {
        let width = 690 * text, m = Model.shared
        func height<V: View>(_ v: V, _ w: CGFloat) -> CGFloat { NSHostingController(rootView: v.font(ui(13)).frame(width: w).fixedSize(horizontal: false, vertical: true)).sizeThatFits(in: NSSize(width: w, height: 4000)).height }
        base = NSSize(width: width.rounded(), height: (52 + max(height(MainPage(m: m), width), height(SettingsSheet(m: m), 560 * text) + 24)).rounded(.up))
    }
}

struct ZoomedRoot: View {
    @ObservedObject var m = Model.shared
    var body: some View { ZoomedContent(zoom: CGFloat(m.shownZoom)) { RootView() } }
}

final class MainWindow: ZoomableWindow {}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    static var shared: AppDelegate?
    /// Essais : fenêtre ouverte derrière le travail, sans prendre le focus.
    static let isQuiet = CommandLine.arguments.contains("--quiet")
    static var isDev: Bool { (Bundle.main.bundleIdentifier ?? "").hasSuffix(".dev") }
    private static let showNote = Notification.Name("fr.stephan.mhaze.show")
    var window: MainWindow?
    private var termination: DispatchSourceSignal?

    func applicationDidFinishLaunching(_ n: Notification) {
        Self.shared = self
        let me = Bundle.main.bundleIdentifier ?? ""
        if NSRunningApplication.runningApplications(withBundleIdentifier: me).contains(where: { $0.processIdentifier != getpid() && !$0.isTerminated }) {
            DistributedNotificationCenter.default().postNotificationName(Self.showNote, object: me, userInfo: nil, deliverImmediately: true)
            Thread.sleep(forTimeInterval: 0.3); exit(0)
        }
        DistributedNotificationCenter.default().addObserver(forName: Self.showNote, object: me, queue: .main) { _ in MainActor.assumeIsolated { AppDelegate.shared?.showMain() } }
        DistributedNotificationCenter.default().addObserver(forName: Notification.Name("AppleInterfaceThemeChangedNotification"), object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { Model.shared.objectWillChange.send(); Presence.shared.update(); FocusWatcher.shared.refresh() }
        }
        let m = Model.shared
        m.preview = true; m.config = Config.load(); m.preview = false
        m.editDark = m.systemIsDark
        L.force(m.config.language); Fonts.apply(m.config.legibleFont)
        Socle.brand(Brand.name, color: Brand.color)
        m.applyTheme(); m.refreshSystem()
        NSApp.mainMenu = mainMenu()
        Presence.shared.start()
        m.shortcutFailed = !HotKey.register(m.config.shortcut)
        watchKeys()
        signal(SIGTERM, SIG_IGN)
        termination = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .main)
        termination?.setEventHandler { NSApp.terminate(nil) }
        termination?.resume()
        SystemAccess.isOptional = true
        SystemAccess.setUp(lang: { L.code }, why: L.table["access.why"] ?? [], font: { size, weight in ui(size, weight == .bold ? .bold : weight == .semibold ? .semibold : .regular) },
                           textScale: { Sizes.text })
        UpdateEngine.shared.configure(repo: "mHAZE", lang: { L.code }, brandName: Brand.name)
        UpdateEngine.shared.autoInstall = { MainActor.assumeIsolated { Model.shared.config.autoUpdate } }
        if !Self.isDev { UpdateEngine.shared.start() }
        // Posé pendant le lancement, le voile activerait l'appli et prendrait le focus : on attend qu'il soit fini.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            FocusWatcher.shared.start()
            if CommandLine.arguments.contains("--window") { self.showMain() }
            if CommandLine.arguments.contains("--settings") { Model.shared.showSettings = true; self.showMain() }
            if !Model.shared.config.setupDone { DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { Presence.shared.hello() } }
        }
    }

    private func watchKeys() {
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { e in
            nonisolated(unsafe) let e = e
            let used = MainActor.assumeIsolated { () -> Bool in
                let m = Model.shared
                if m.recording {
                    if e.keyCode == UInt16(kVK_Escape) { m.recording = false } else if let s = HotKey.shortcut(from: e) { m.recording = false; m.config.shortcut = s } else { NSSound.beep() }
                    return true
                }
                if let step = InterfaceZoom.shortcut(e) { m.zoom(step); return true }
                return false
            }
            return used ? nil : e
        }
    }

    func showMain() {
        let m = Model.shared
        m.refreshSystem()
        if window == nil {
            Sizes.measure()
            m.shownZoom = InterfaceZoom.fitting(m.config.zoom, in: Sizes.area, base: Sizes.base)
            WindowChrome.scale = CGFloat(m.shownZoom)
            let size = NSSize(width: Sizes.base.width * m.shownZoom, height: Sizes.base.height * m.shownZoom)
            let w = MainWindow(contentRect: NSRect(origin: .zero, size: size), styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
            w.title = Brand.name
            WindowChrome.apply(w)
            w.backgroundColor = NSColor(C.bg); w.isReleasedWhenClosed = false
            let host = NSHostingController(rootView: ZoomedRoot()); host.sizingOptions = []
            w.contentViewController = host
            w.setContentSize(size); w.delegate = self
            w.socleCenter()
            window = w
        }
        if Self.isQuiet { window?.orderBack(nil) } else { NSApp.activate(ignoringOtherApps: true); window?.makeKeyAndOrderFront(nil) }
        DispatchQueue.main.async { self.placeButtons() }
    }

    func applySize() {
        About.reset()
        Sizes.measure()
        let m = Model.shared
        guard let w = window else { return }
        m.shownZoom = InterfaceZoom.fitting(m.config.zoom, in: Sizes.area, base: Sizes.base)
        w.setContentSize(NSSize(width: 1, height: 1))     // `resize` ne fait que grandir : on repart du plus petit
        InterfaceZoom.resize(w, to: CGFloat(m.shownZoom), base: Sizes.base)
    }
    func languageChanged() { NSApp.mainMenu = mainMenu() }

    private func placeButtons() { if let w = window { WindowChrome.placeButtons(w) } }
    func windowDidResize(_ n: Notification) { placeButtons() }
    func windowDidBecomeKey(_ n: Notification) { placeButtons(); Model.shared.refreshSystem() }
    func windowDidResignKey(_ n: Notification) { placeButtons(); Model.shared.recording = false }
    func windowWillClose(_ n: Notification) {
        Model.shared.showSettings = false; Model.shared.recording = false
        // La fenêtre fermée rend sa mémoire ; elle se recrée à la réouverture.
        DispatchQueue.main.async { self.window?.delegate = nil; self.window?.contentViewController = nil; self.window = nil }
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ s: NSApplication) -> Bool { false }
    func applicationShouldHandleReopen(_ s: NSApplication, hasVisibleWindows f: Bool) -> Bool { showMain(); return false }
    func applicationWillTerminate(_ n: Notification) { FocusWatcher.shared.stop(); Model.shared.saveNow() }

    func mainMenu() -> NSMenu {
        let main = NSMenu()
        func submenu(_ title: String) -> NSMenu { let i = NSMenuItem(); main.addItem(i); let m = NSMenu(title: title); i.submenu = m; return m }
        func add(_ m: NSMenu, _ title: String, _ action: Selector, _ key: String, _ target: AnyObject? = nil) { let i = NSMenuItem(title: title, action: action, keyEquivalent: key); i.target = target; m.addItem(i) }
        let app = submenu(Brand.name)
        add(app, L.t("menu.about"), #selector(showAbout), "", self)
        add(app, L.t("settings"), #selector(openSettings), ",", self)
        add(app, L.t("menu.update"), #selector(checkUpdates), "", self)
        app.addItem(.separator())
        add(app, L.t("menu.hide"), #selector(NSApplication.hide(_:)), "h")
        add(app, L.t("menu.quit"), #selector(NSApplication.terminate(_:)), "q")
        InterfaceZoom.addMenuItems(to: submenu(L.t("menu.view")), titles: (L.t("menu.zoomIn"), L.t("menu.zoomOut"), L.t("menu.zoomReset")), target: self, actions: (#selector(zoomIn), #selector(zoomOut), #selector(zoomReset)))
        let win = submenu(L.t("menu.window"))
        add(win, L.t("menu.minimize"), #selector(NSWindow.performMiniaturize(_:)), "m")
        add(win, L.t("menu.close"), #selector(NSWindow.performClose(_:)), "w")
        return main
    }
    @objc func zoomIn() { Model.shared.zoom(1) }
    @objc func zoomOut() { Model.shared.zoom(-1) }
    @objc func zoomReset() { Model.shared.zoom(0) }
    @objc func showAbout() { About.show() }
    @objc func openSettings() { Model.shared.showSettings = true; showMain() }
    @objc func checkUpdates() { UpdateEngine.shared.checkNow() }
}
