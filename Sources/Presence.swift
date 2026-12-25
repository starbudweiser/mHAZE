// mHAZE — icône de la barre des menus : clic (panneau), clic droit (menu), défilement (intensité), et raccourci global.
import AppKit
import Carbon.HIToolbox
import SwiftUI

final class FloatPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) { MainActor.assumeIsolated { Presence.shared.closePanel() } }
}

@MainActor
final class Presence: NSObject {
    static let shared = Presence()
    private var item: NSStatusItem?
    private var panel: FloatPanel?
    private var closedAt = Date.distantPast
    private var clicks: Any?, scrolls: [Any] = []
    private var carry = 0.0
    private var m: Model { Model.shared }

    func start() {
        let i = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        i.autosaveName = "mHAZE"
        i.button?.target = self; i.button?.action = #selector(clicked); i.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        item = i
        update()
        // Selon la version de macOS, le défilement arrive à l'appli ou seulement au moniteur global.
        if let l = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel, handler: { e in
            nonisolated(unsafe) let e = e
            return MainActor.assumeIsolated { Presence.shared.scrolled(e) } ? nil : e
        }) { scrolls.append(l) }
        if let g = NSEvent.addGlobalMonitorForEvents(matching: .scrollWheel, handler: { e in
            nonisolated(unsafe) let e = e
            MainActor.assumeIsolated { _ = Presence.shared.scrolled(e) }
        }) { scrolls.append(g) }
    }
    func update() {
        item?.button?.image = Self.silhouette()
        item?.button?.appearsDisabled = !m.config.enabled
        item?.button?.setAccessibilityLabel(Brand.name)
        item?.button?.toolTip = L.t("icon.help", Int(m.config[keyPath: m.active].intensity))
    }

    /// Anneau et point (variante A des maquettes), dessinés sur une grille de 18.
    static func silhouette() -> NSImage {
        let img = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { _ in
            NSColor.black.set()
            let ring = NSBezierPath(ovalIn: NSRect(x: 1.7, y: 1.7, width: 14.6, height: 14.6)); ring.lineWidth = 1.5; ring.stroke()
            NSBezierPath(ovalIn: NSRect(x: 4.1, y: 8.1, width: 5.8, height: 5.8)).fill()
            return true
        }
        img.isTemplate = true
        return img
    }

    private func scrolled(_ e: NSEvent) -> Bool {
        guard let w = item?.button?.window, w.frame.insetBy(dx: -1, dy: -3).contains(NSEvent.mouseLocation) else { return false }
        // Vers le haut augmente, quel que soit le sens de défilement du Mac ; l'accélération de la molette est bornée.
        let delta = e.isDirectionInvertedFromDevice ? -e.scrollingDeltaY : e.scrollingDeltaY
        carry += e.hasPreciseScrollingDeltas ? min(5, max(-5, delta / 4)) : min(3, max(-3, delta * 2))
        let whole = carry.rounded(.towardZero)
        if whole != 0 { carry -= whole; m.nudge(whole); update() }
        return true
    }

    @objc private func clicked() {
        if NSApp.currentEvent?.type == .rightMouseUp || NSApp.currentEvent?.modifierFlags.contains(.control) == true { closePanel(); item?.socleShow(menu()); return }
        // Le clic qui ferme le panneau ne le rouvre pas.
        if panel != nil || Date().timeIntervalSince(closedAt) < 0.25 { closePanel(); return }
        show(NSHostingView(rootView: QuickPanel()), gap: 8, right: 0)
    }

    func hello() {
        guard let anchor = item?.socleAnchor() else { return }
        let width = 300 * Sizes.text, visible = anchor.screen?.visibleFrame ?? .zero
        let x = min(max(anchor.rect.midX - width / 2, visible.minX + 8), visible.maxX - width - 8)
        show(NSHostingView(rootView: HelloBubble(arrow: anchor.rect.midX - x - width / 2) { login in
            Model.shared.config.setupDone = true
            if login { Model.shared.setLogin(true) }
            Presence.shared.closePanel()
        }), gap: 4, right: nil, sticky: true)
    }

    private func show<V: View>(_ host: NSHostingView<V>, gap: CGFloat, right: CGFloat?, sticky: Bool = false) {
        guard let anchor = item?.socleAnchor() else { return }
        panel?.orderOut(nil)
        let size = host.fittingSize, visible = anchor.screen?.visibleFrame ?? .zero
        let p = FloatPanel(contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.level = .popUpMenu; p.isOpaque = false; p.backgroundColor = .clear; p.hasShadow = true; p.hidesOnDeactivate = false; p.isReleasedWhenClosed = false
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        p.contentView = host
        let x = min(max(anchor.rect.midX - size.width / 2, visible.minX + 8), visible.maxX - size.width - 8)
        p.setFrame(NSRect(x: x, y: anchor.rect.minY - gap - size.height, width: size.width, height: size.height), display: true)
        panel = p
        if sticky { p.orderFrontRegardless(); return }
        item?.button?.highlight(true)
        p.makeKeyAndOrderFront(nil)
        clicks = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { _ in MainActor.assumeIsolated { Presence.shared.closePanel() } }
    }
    func closePanel() {
        if let c = clicks { NSEvent.removeMonitor(c); clicks = nil }
        guard panel != nil else { return }
        panel?.orderOut(nil); panel = nil; closedAt = Date()
        item?.button?.highlight(false)
        update()
    }

    func menu() -> NSMenu {
        let menu = NSMenu(); menu.autoenablesItems = false
        func add(_ title: String, key: String = "", mods: NSEvent.ModifierFlags = .command, _ action: @escaping () -> Void) {
            let t = MenuAction(action), i = NSMenuItem(title: title, action: #selector(MenuAction.go), keyEquivalent: key)
            i.target = t; i.representedObject = t; i.keyEquivalentModifierMask = mods; menu.addItem(i)
        }
        let s = m.config.shortcut
        add(L.t(m.config.enabled ? "menu.pause" : "menu.resume"), key: s.label.last.map { String($0).lowercased() } ?? "", mods: HotKey.flags(s.modifiers)) { self.m.config.enabled.toggle() }
        if let app = m.frontApp, let id = app.bundleIdentifier, let name = app.localizedName {
            add(L.t(m.isPaused(id) ? "menu.include" : "menu.exclude", name)) { self.m.togglePause(id: id, name: name) }
        }
        menu.addItem(.separator())
        add(L.t("menu.open")) { AppDelegate.shared?.showMain() }
        add(L.t("settings"), key: ",") { self.m.showSettings = true; AppDelegate.shared?.showMain() }
        add(L.t("menu.update")) { UpdateEngine.shared.checkNow() }
        menu.addItem(.separator())
        add(L.t("menu.about")) { About.show() }
        add(L.t("menu.quit"), key: "q") { NSApp.terminate(nil) }
        return menu
    }
}

final class MenuAction: NSObject {
    private let run: () -> Void
    init(_ run: @escaping () -> Void) { self.run = run }
    @objc func go() { run() }
}

/// Raccourci global (Carbon) : sans autorisation, actif même quand aucune fenêtre n'est ouverte.
@MainActor
enum HotKey {
    private static var ref: EventHotKeyRef?
    private static var installed = false

    static func register(_ s: Shortcut) -> Bool {
        if !installed {
            var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
            InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
                DispatchQueue.main.async { MainActor.assumeIsolated { Model.shared.config.enabled.toggle() } }
                return noErr
            }, 1, &spec, nil, nil)
            installed = true
        }
        if let r = ref { UnregisterEventHotKey(r); ref = nil }
        let code = s.keyCode == 0 ? keyCode(for: "h", fallback: UInt32(kVK_ANSI_H)) : s.keyCode
        return RegisterEventHotKey(code, s.modifiers, EventHotKeyID(signature: OSType(0x6D48_415A), id: 1), GetApplicationEventTarget(), 0, &ref) == noErr
    }
    /// Pendant la saisie d'un nouveau raccourci, l'ancien ne doit pas se déclencher.
    static func suspend() { if let r = ref { UnregisterEventHotKey(r); ref = nil } }
    static var isActive: Bool { ref != nil }

    static func flags(_ carbon: UInt32) -> NSEvent.ModifierFlags {
        var f: NSEvent.ModifierFlags = []
        if carbon & UInt32(cmdKey) != 0 { f.insert(.command) }; if carbon & UInt32(shiftKey) != 0 { f.insert(.shift) }
        if carbon & UInt32(optionKey) != 0 { f.insert(.option) }; if carbon & UInt32(controlKey) != 0 { f.insert(.control) }
        return f
    }
    /// Raccourci tapé, ou nil s'il n'a ni ⌘, ni ⌃, ni ⌥.
    static func shortcut(from e: NSEvent) -> Shortcut? {
        var mods: UInt32 = 0, label = ""
        for (flag, carbon, sign) in [(NSEvent.ModifierFlags.control, controlKey, "⌃"), (.option, optionKey, "⌥"), (.shift, shiftKey, "⇧"), (.command, cmdKey, "⌘")] where e.modifierFlags.contains(flag) { mods |= UInt32(carbon); label += sign }
        guard mods & ~UInt32(shiftKey) != 0, let key = e.characters(byApplyingModifiers: [])?.uppercased(), let c = key.unicodeScalars.first, c.value > 32, c.value < 0xF700, c.value != 127, e.keyCode != 0 || key == "A" || key == "Q" else { return nil }
        guard e.keyCode != 0 else { return nil }    // 0 est réservé au raccourci par défaut
        return Shortcut(keyCode: UInt32(e.keyCode), modifiers: mods, label: label + key)
    }
    /// Position de la touche qui écrit ce caractère dans la disposition active.
    private static func keyCode(for wanted: String, fallback: UInt32) -> UInt32 {
        guard let source = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue(), let raw = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) else { return fallback }
        let data = Unmanaged<CFData>.fromOpaque(raw).takeUnretainedValue() as Data
        return data.withUnsafeBytes { buffer -> UInt32 in
            guard let layout = buffer.bindMemory(to: UCKeyboardLayout.self).baseAddress else { return fallback }
            for code in 0..<128 {
                var dead: UInt32 = 0, length = 0, chars = [UniChar](repeating: 0, count: 4)
                UCKeyTranslate(layout, UInt16(code), UInt16(kUCKeyActionDown), 0, UInt32(LMGetKbdType()), OptionBits(kUCKeyTranslateNoDeadKeysBit), &dead, 4, &length, &chars)
                if length == 1, String(utf16CodeUnits: chars, count: 1) == wanted { return UInt32(code) }
            }
            return fallback
        }
    }
}
