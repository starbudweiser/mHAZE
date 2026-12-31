// mHAZE — suit la fenêtre active et range les voiles. Sans autorisation : notifications du système, clics et relecture
// chaque seconde. Avec l'accès au Mac, facultatif et utile même limité à quelques apps : l'appli active signale elle-même le changement de fenêtre, relecture toutes les 3 s.
// En pause ou écran éteint : plus aucune relecture.
import AppKit
import ApplicationServices

@MainActor
final class FocusWatcher {
    static let shared = FocusWatcher()
    private var veils: [UInt32: ScreenVeil] = [:]
    let edges = EdgeVeils()
    private var timer: Timer?
    private var axObserver: AXObserver?
    private var axPid: pid_t = 0
    private var pending: [DispatchWorkItem] = []
    private var tokens: [NSObjectProtocol] = []
    private var monitor: Any?
    private var started = false, asleep = false
    private var windows: [Win] = []
    private var desktop = false             // dernier clic sur le bureau
    private var finderTop: Int?             // première fenêtre du Finder à ce moment-là

    func start() {
        let ws = NSWorkspace.shared.notificationCenter
        tokens.append(ws.addObserver(forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main) { n in
            let id = (n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)?.bundleIdentifier
            MainActor.assumeIsolated { if id != Self.finder { FocusWatcher.shared.desktop = false }; FocusWatcher.shared.changed() }
        })
        tokens.append(ws.addObserver(forName: NSWorkspace.screensDidSleepNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { FocusWatcher.shared.asleep = true; FocusWatcher.shared.schedule() }
        })
        for n in [NSWorkspace.didTerminateApplicationNotification, NSWorkspace.didHideApplicationNotification,
                  NSWorkspace.didUnhideApplicationNotification, NSWorkspace.activeSpaceDidChangeNotification, NSWorkspace.didWakeNotification, NSWorkspace.screensDidWakeNotification] {
            tokens.append(ws.addObserver(forName: n, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { FocusWatcher.shared.asleep = false; FocusWatcher.shared.changed() }
            })
        }
        tokens.append(NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { _ in
            MainActor.assumeIsolated { FocusWatcher.shared.changed() }
        })
        monitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .leftMouseUp, .rightMouseDown]) { e in
            let down = e.type != .leftMouseUp
            MainActor.assumeIsolated { if down { FocusWatcher.shared.clicked() }; FocusWatcher.shared.changed() }
        }
        started = true
        changed()
    }

    /// Relecture de secours, seulement quand elle sert.
    private func schedule() {
        let wanted: TimeInterval? = !started || asleep || !Model.shared.config.enabled ? nil : axObserver != nil ? 3 : 1
        guard timer?.timeInterval != wanted else { return }
        timer?.invalidate(); timer = nil
        guard let wanted else { return }
        let t = Timer(timeInterval: wanted, repeats: true) { _ in MainActor.assumeIsolated { FocusWatcher.shared.refresh() } }
        t.tolerance = wanted * 0.3
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    func stop() { veils.values.forEach { $0.close() }; veils = [:]; edges.close(); started = false; schedule() }

    /// Un clic hors de toute fenêtre, dans la zone utile d'un écran, vise le bureau.
    private func clicked() {
        guard let point = CGEvent(source: nil)?.location, let top = NSScreen.screens.first?.frame.maxY else { return }
        read()
        let area = NSScreen.screens.map { s in CGRect(x: s.visibleFrame.minX, y: top - s.visibleFrame.maxY, width: s.visibleFrame.width, height: s.visibleFrame.height) }
        desktop = Engine.hitsDesktop(point, windows: windows, area: area)
        finderTop = windows.first { $0.pid == finderPid }?.id
    }
    private static let finder = "com.apple.finder"
    private var finderPid: Int32 { NSRunningApplication.runningApplications(withBundleIdentifier: Self.finder).first?.processIdentifier ?? 0 }

    /// L'ordre des fenêtres suit la notification de quelques millisecondes : on relit tout de suite, puis deux fois.
    func changed() {
        pending.forEach { $0.cancel() }
        refresh()
        pending = [0.05, 0.2].map { delay in
            let w = DispatchWorkItem { MainActor.assumeIsolated { FocusWatcher.shared.refresh() } }
            DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: w)
            return w
        }
    }

    func refresh() {
        guard started else { return }
        let config = Model.shared.config
        let app = NSWorkspace.shared.frontmostApplication
        let trusted = SystemAccess.state != .none
        observe(app, trusted)
        schedule()
        let screens = NSScreen.screens
        let order = read()
        let onFinder = app?.bundleIdentifier == Self.finder
        // Une fenêtre du Finder ouverte ou passée devant depuis le clic : on quitte le bureau.
        if desktop, onFinder, windows.first(where: { $0.pid == app?.processIdentifier })?.id != finderTop { desktop = false }
        let paused = !config.enabled || config.pausedApps.contains { $0.id == app?.bundleIdentifier }
        let plan = Engine.plan(.init(windows: windows, displays: screens.map { Display(id: $0.displayID, frame: CGDisplayBounds($0.displayID)) },
                                     front: app?.processIdentifier ?? 0, frontIsFinder: onFinder, desktop: desktop,
                                     paused: paused, wholeApp: config.wholeApp, perScreen: config.perScreen))
        let style = Model.shared.style, top = screens.first?.frame.maxY ?? 0
        // Le flou se voit jusqu'à deux fois et demie son rayon.
        let zones = edges.layout(screens, on: config.edges && config.enabled && !asleep, spread: config.edgesBlurred ? CGFloat(style.radius * 2.5) : 0,
                                 sharp: Engine.sharp(plan, windows).mapValues { $0.map { CGRect(x: $0.minX, y: top - $0.maxY, width: $0.width, height: $0.height) } })
        syncVeils(screens, zones)
        for (id, veil) in veils { veil.apply(plan[id] ?? .hidden, style: style, order: order) }
        edges.apply(plan)
        Model.shared.noteFront(app, trusted: trusted)
    }

    /// Relit les fenêtres ordinaires, de l'avant vers l'arrière ; rend leur ordre, voiles compris.
    @discardableResult private func read() -> [Int] {
        let mine = veils.values.reduce(into: Set<Int>()) { $0.formUnion($1.ids) }
        let raw = (CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]]) ?? []
        var order: [Int] = [], found: [Win] = []
        for w in raw {
            guard w[kCGWindowLayer as String] as? Int == 0, let id = w[kCGWindowNumber as String] as? Int else { continue }
            if mine.contains(id) { order.append(id); continue }
            guard let pid = w[kCGWindowOwnerPID as String] as? Int32, (w[kCGWindowAlpha as String] as? Double ?? 1) > 0.02,
                  let bounds = w[kCGWindowBounds as String] as? NSDictionary, let frame = CGRect(dictionaryRepresentation: bounds),
                  frame.width >= 60, frame.height >= 60 else { continue }
            order.append(id); found.append(Win(id: id, pid: pid, frame: frame))
        }
        windows = found
        return order
    }

    private func syncVeils(_ screens: [NSScreen], _ zones: [UInt32: [EdgeZone]]) {
        let ids = Set(screens.map(\.displayID))
        for (id, v) in veils where !ids.contains(id) { v.close(); veils[id] = nil }
        for s in screens {
            let r = EdgeZone.trimmed(s.frame, zones[s.displayID] ?? [])
            if let v = veils[s.displayID] { v.move(r) } else { veils[s.displayID] = ScreenVeil(frame: r) }
        }
    }

    /// Accès donné : l'appli active prévient quand sa fenêtre principale change.
    private func observe(_ app: NSRunningApplication?, _ trusted: Bool) {
        let pid = trusted ? app?.processIdentifier ?? 0 : 0
        guard pid != axPid else { return }
        if let old = axObserver { CFRunLoopRemoveSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(old), .commonModes); axObserver = nil }
        axPid = pid
        guard pid != 0 else { return }
        guard axPid != getpid() else { return }
        var made: AXObserver?
        guard AXObserverCreate(axPid, { _, _, _, _ in DispatchQueue.main.async { MainActor.assumeIsolated { FocusWatcher.shared.changed() } } }, &made) == .success, let made else { return }
        let element = AXUIElementCreateApplication(axPid)
        AXUIElementSetMessagingTimeout(element, 0.2)
        let added = [kAXFocusedWindowChangedNotification, kAXMainWindowChangedNotification, kAXWindowCreatedNotification, kAXWindowMiniaturizedNotification]
            .map { AXObserverAddNotification(made, element, $0 as CFString, nil) == .success }
        guard added[0] || added[1] else { return }      // l'appli ne prévient pas : la relecture reste à une seconde
        CFRunLoopAddSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(made), .commonModes)
        axObserver = made
    }
}

extension NSScreen {
    var displayID: UInt32 { (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? 0 }
}
