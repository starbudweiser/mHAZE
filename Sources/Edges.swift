// mHAZE — option « Barre des menus et Dock » : une bande par-dessus chacun. Au survol, elle passe dessous : l'élément redevient net
// et le fond reste voilé. La bande va d'un bord à l'autre de l'écran : elle ne dépend pas de la forme du Dock, qui peut changer.
import AppKit

/// Bande de la barre des menus ou du Dock sur un écran, en coordonnées AppKit.
struct EdgeZone: Equatable {
    enum Kind: Hashable { case menu, dock }
    enum Side { case top, bottom, left, right }
    var kind: Kind
    var side: Side
    var frame: CGRect       // zone voilée, marge du flou comprise
    var hover: CGRect       // zone qui rend l'élément net

    /// `spread` : débordement du flou. La bande s'élargit d'autant pour qu'il s'éteigne sans coupure, mais jamais sur une
    /// fenêtre à épargner (`sharp`). Barre ou Dock masqués automatiquement : aucune bande, ils n'apparaissent qu'au survol.
    static func zones(screen s: CGRect, visible v: CGRect, spread: CGFloat = 0, sharp: [CGRect] = []) -> [EdgeZone] {
        var out: [EdgeZone] = []
        func add(_ kind: Kind, _ side: Side, _ r: CGRect) {
            var wide = r
            let gaps = sharp.filter { $0.intersects(v) }.map { w -> CGFloat in
                switch side { case .top: r.minY - w.maxY; case .bottom: w.minY - r.maxY; case .left: w.minX - r.maxX; case .right: r.minX - w.maxX }
            }
            // Sous la barre des menus, 12 points au plus : les icônes du bureau commencent juste après.
            let m = max(0, min(kind == .menu ? min(spread, 12) : spread, gaps.min() ?? spread)).rounded(.down)
            switch side {
            case .top: wide.origin.y -= m; wide.size.height += m
            case .bottom: wide.size.height += m
            case .left: wide.size.width += m
            case .right: wide.origin.x -= m; wide.size.width += m
            }
            out.append(EdgeZone(kind: kind, side: side, frame: wide, hover: r.insetBy(dx: -1, dy: -1)))
        }
        if s.maxY - v.maxY >= 10 { add(.menu, .top, CGRect(x: s.minX, y: v.maxY, width: s.width, height: s.maxY - v.maxY)) }
        if v.minY - s.minY >= 10 { add(.dock, .bottom, CGRect(x: s.minX, y: s.minY, width: s.width, height: v.minY - s.minY)) }
        else if v.minX - s.minX >= 10 { add(.dock, .left, CGRect(x: s.minX, y: s.minY, width: v.minX - s.minX, height: v.maxY - s.minY)) }
        else if s.maxX - v.maxX >= 10 { add(.dock, .right, CGRect(x: v.maxX, y: s.minY, width: s.maxX - v.maxX, height: v.maxY - s.minY)) }
        // Dock sur un côté : sa bande va jusqu'en haut, sous celle de la barre.
        if out.count == 2, out[1].side != .bottom { out[1].frame.size.height = s.height }
        return out
    }
    /// Le voile principal laisse la place à la bande du Dock, pour ne pas assombrir deux fois le fond autour de lui. Il passe sous
    /// celle de la barre des menus : les icônes du bureau, juste dessous, ne sont pas coupées.
    static func trimmed(_ screen: CGRect, _ zones: [EdgeZone]) -> CGRect {
        var r = screen
        for z in zones {
            switch z.side {
            case .top: break
            case .bottom: r.size.height = r.maxY - z.frame.maxY; r.origin.y = z.frame.maxY
            case .left: r.size.width = r.maxX - z.frame.maxX; r.origin.x = z.frame.maxX
            case .right: r.size.width = z.frame.minX - r.minX
            }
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

    /// Zones de chaque écran ; vide quand l'option est coupée. `sharp` : fenêtres à épargner, en coordonnées AppKit.
    func layout(_ screens: [NSScreen], on: Bool, spread: CGFloat, sharp: [UInt32: [CGRect]]) -> [UInt32: [EdgeZone]] {
        guard on else { close(); return [:] }
        watch(true)
        var out: [UInt32: [EdgeZone]] = [:], now: [Key: EdgeZone] = [:]
        for s in screens {
            let z = EdgeZone.zones(screen: s.frame, visible: s.visibleFrame, spread: spread, sharp: sharp[s.displayID] ?? [])
            out[s.displayID] = z
            for e in z { now[Key(display: s.displayID, kind: e.kind)] = e }
        }
        for (k, v) in veils where now[k] == nil { v.close(); veils[k] = nil }
        for (k, z) in now {
            if let v = veils[k] { v.move(z.frame) } else { veils[k] = ScreenVeil(frame: z.frame) }
            if k.kind == .menu { veils[k]?.feather(z.frame.height - z.hover.height + 2) }
        }
        zones = now
        return out
    }

    /// Mêmes écrans voilés que le voile principal : tout se lève ensemble sur le bureau, en pause et en plein écran.
    func apply(_ plan: [UInt32: Placement]) {
        guard !veils.isEmpty else { return }
        wanted = Set(veils.keys.filter { plan[$0.display] ?? .hidden != .hidden })
        track()
        show()
    }
    func close() { watch(false); veils.values.forEach { $0.close() }; veils = [:]; zones = [:]; wanted = []; lit = nil }

    /// Barre des menus : niveau 24, icônes 25. Dock : niveau 20.
    private func show() {
        let base = Model.shared.style, over = base.blurred(Model.shared.config.edgesBlur)
        for (k, v) in veils {
            var s = k == lit ? base : over
            s.duration = min(base.duration, k == lit ? 0.12 : 0.5)
            let on = wanted.contains(k)
            // Au survol, la bande du Dock passe dessous ; sous la barre des menus, le voile principal est déjà là.
            if k.kind == .menu { v.apply(on && k != lit ? .level(26) : .hidden, style: s, order: nil) }
            else { v.apply(on ? .level(k == lit ? 19 : 21) : .hidden, style: s, order: nil) }
        }
    }

    private func moved() { let old = lit; if track() || lit != old { show() } }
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
}
