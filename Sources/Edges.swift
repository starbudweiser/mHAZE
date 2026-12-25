// mHAZE — option « Barre des menus et Dock » : un voile posé par-dessus chacun, levé au survol et quand le bureau est actif.
import AppKit
import ApplicationServices

/// Place de la barre des menus et du Dock sur un écran, en coordonnées AppKit.
struct EdgeZone: Equatable {
    enum Kind: Hashable { case menu, dock }
    var kind: Kind
    var frame: CGRect       // zone voilée
    var hover: CGRect       // zone qui lève le voile, jusqu'au bord de l'écran
    var radius: CGFloat = 0

    /// `icons` : cadre du Dock, connu avec l'accessibilité. Sans lui, toute la bande du Dock est voilée.
    /// Barre ou Dock masqués automatiquement : aucune zone, ils n'apparaissent qu'au survol.
    static func zones(screen s: CGRect, visible v: CGRect, icons: CGRect?) -> [EdgeZone] {
        var out: [EdgeZone] = []
        let top = s.maxY - v.maxY
        if top >= 10 { let r = CGRect(x: s.minX, y: v.maxY, width: s.width, height: top); out.append(EdgeZone(kind: .menu, frame: r, hover: r.insetBy(dx: -1, dy: -1))) }
        let below = v.minY - s.minY, left = v.minX - s.minX, right = s.maxX - v.maxX, height = v.maxY - s.minY
        let depth = max(below, left, right)
        guard depth >= 10 else { return out }
        let band = below >= 10 ? CGRect(x: s.minX, y: s.minY, width: s.width, height: below)
            : CGRect(x: left >= 10 ? s.minX : v.maxX, y: s.minY, width: depth, height: height)
        guard let icons, icons.intersects(band) else { return out + [EdgeZone(kind: .dock, frame: band, hover: band.insetBy(dx: -1, dy: -1))] }
        // Le Dock flotte à 5 points du bord ; son cadre annoncé donne sa longueur exacte.
        let gap: CGFloat = 5, thick = depth - gap
        var r = icons
        if below >= 10 { r = CGRect(x: icons.minX, y: s.minY + gap, width: icons.width, height: thick) }
        else { r = CGRect(x: left >= 10 ? s.minX + gap : v.maxX, y: icons.minY, width: thick, height: icons.height) }
        r = r.intersection(band)
        let reach = below >= 10 ? CGRect(x: r.minX, y: s.minY, width: r.width, height: depth) : CGRect(x: band.minX, y: r.minY, width: depth, height: r.height)
        return out + [EdgeZone(kind: .dock, frame: r, hover: reach.insetBy(dx: -1, dy: -1), radius: (thick * 0.28).rounded())]
    }
    /// Le voile principal laisse la place aux bandes entières, pour ne pas assombrir deux fois le fond.
    static func trimmed(_ screen: CGRect, _ zones: [EdgeZone]) -> CGRect {
        var r = screen
        for z in zones where z.kind == .menu || z.radius == 0 {
            if z.frame.width >= r.width { r = CGRect(x: r.minX, y: z.frame.minY <= r.minY ? z.frame.maxY : r.minY, width: r.width, height: r.height - z.frame.height) }
            else if z.kind == .dock, z.frame.height >= r.height { r = CGRect(x: z.frame.minX <= r.minX ? z.frame.maxX : r.minX, y: r.minY, width: r.width - z.frame.width, height: r.height) }
        }
        return r
    }
}

@MainActor
final class EdgeVeils {
    private struct Key: Hashable { var display: UInt32; var kind: EdgeZone.Kind }
    private var veils: [Key: ScreenVeil] = [:]
    private var zones: [Key: EdgeZone] = [:]
    private var wanted: Set<Key> = []
    private var lit: Key?                       // zone survolée
    private var menusBefore: Set<Int> = []      // menus déjà ouverts à l'arrivée du pointeur
    private var monitors: [Any] = []
    private var icons: CGRect?

    /// Zones de chaque écran ; vide quand l'option est coupée.
    func layout(_ screens: [NSScreen], on: Bool, trusted: Bool) -> [UInt32: [EdgeZone]] {
        guard on else { close(); return [:] }
        watch(true)
        if lit?.kind != .dock { icons = trusted ? Self.dockIcons() : nil }      // au survol, le Dock peut grossir
        var out: [UInt32: [EdgeZone]] = [:], now: [Key: EdgeZone] = [:]
        for s in screens {
            let z = EdgeZone.zones(screen: s.frame, visible: s.visibleFrame, icons: icons)
            out[s.displayID] = z
            for e in z { now[Key(display: s.displayID, kind: e.kind)] = e }
        }
        for (k, v) in veils where now[k] == nil { v.close(); veils[k] = nil }
        for (k, z) in now {
            if let v = veils[k] { v.move(z.frame) } else { veils[k] = ScreenVeil(frame: z.frame, level: k.kind == .menu ? 26 : 21) }
            veils[k]?.round(z.radius)
        }
        zones = now
        return out
    }

    /// Mêmes écrans voilés que le voile principal : tout se lève ensemble sur le bureau, en pause et en plein écran.
    func apply(_ plan: [UInt32: Placement], style: VeilStyle) {
        guard !veils.isEmpty else { return }
        wanted = Set(veils.keys.filter { plan[$0.display] ?? .hidden != .hidden })
        track()
        show(style)
    }
    func close() { watch(false); veils.values.forEach { $0.close() }; veils = [:]; zones = [:]; wanted = []; lit = nil }

    private func show(_ style: VeilStyle) {
        var s = style
        for (k, v) in veils {
            let on = wanted.contains(k) && k != lit
            s.duration = k == lit ? min(style.duration, 0.12) : min(style.duration, 0.5)
            v.apply(on ? .top : .hidden, style: s, order: nil)
        }
    }

    private func moved() { let old = lit; if track() || lit != old { show(Model.shared.style) } }
    /// Suit le pointeur. Un menu ouvert depuis la barre ou le Dock les garde nets jusqu'à sa fermeture.
    @discardableResult private func track() -> Bool {
        let p = NSEvent.mouseLocation
        let over = zones.first { $0.value.hover.contains(p) }?.key
        guard over != lit else { return false }
        if over == nil, !Self.menus().subtracting(menusBefore).isEmpty { return false }
        if lit == nil { menusBefore = Self.menus() }
        lit = over
        return true
    }
    private func watch(_ on: Bool) {
        guard on != !monitors.isEmpty else { return }
        monitors.forEach(NSEvent.removeMonitor); monitors = []
        guard on else { return }
        let kinds: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDragged]
        if let m = NSEvent.addGlobalMonitorForEvents(matching: kinds, handler: { _ in MainActor.assumeIsolated { FocusWatcher.shared.edges.moved() } }) { monitors.append(m) }
        if let m = NSEvent.addLocalMonitorForEvents(matching: kinds, handler: { e in MainActor.assumeIsolated { FocusWatcher.shared.edges.moved() }; return e }) { monitors.append(m) }
    }

    private static func menus() -> Set<Int> {
        let raw = (CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]]) ?? []
        return Set(raw.filter { $0[kCGWindowLayer as String] as? Int == Int(CGWindowLevelForKey(.popUpMenuWindow)) }.compactMap { $0[kCGWindowNumber as String] as? Int })
    }
    private static func dockIcons() -> CGRect? {
        guard let pid = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock").first?.processIdentifier,
              let top = NSScreen.screens.first?.frame.maxY else { return nil }
        let dock = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(dock, 0.2)
        var list: CFTypeRef?, value: CFTypeRef?, r = CGRect.zero
        guard AXUIElementCopyAttributeValue(dock, kAXChildrenAttribute as CFString, &list) == .success, let first = (list as? [AXUIElement])?.first,
              AXUIElementCopyAttributeValue(first, "AXFrame" as CFString, &value) == .success, let value, CFGetTypeID(value) == AXValueGetTypeID(),
              AXValueGetValue(value as! AXValue, .cgRect, &r), r.width > 20, r.height > 20 else { return nil }
        return CGRect(x: r.minX, y: top - r.maxY, width: r.width, height: r.height)
    }
}
