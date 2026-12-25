// mHAZE — état partagé : réglages, voile en cours, appli au premier plan.
import AppKit
import ServiceManagement
import SwiftUI

enum Brand {
    static let name = "mHAZE"
    static let color = Socle.dynamic(dark: (0.969, 0.765, 0.145, 1), light: (0.541, 0.353, 0, 1))
}

@MainActor
final class Model: ObservableObject {
    static let shared = Model()
    @Published var config = Config() { didSet { if config != oldValue { changed(oldValue) } } }
    @Published var showSettings = false
    /// Pendant la saisie d'un raccourci, l'ancien est retiré : sinon le retaper couperait le voile au lieu d'être lu.
    @Published var recording = false {
        didSet {
            guard recording != oldValue else { return }
            if recording { HotKey.suspend() } else { shortcutFailed = !HotKey.register(config.shortcut) }
        }
    }
    @Published var shortcutFailed = false
    @Published var trusted = false
    @Published var atLogin = false
    @Published var editDark = true          // voile affiché dans la fenêtre quand les deux sont séparés
    @Published var shownZoom = 1.0
    private(set) var frontApp: NSRunningApplication?
    var preview = false                     // captures : aucun effet sur le système
    private var saving: DispatchWorkItem?

    var systemIsDark: Bool { UserDefaults.standard.string(forKey: "AppleInterfaceStyle") == "Dark" }
    /// Voile appliqué maintenant.
    var style: VeilStyle { config.split && !systemIsDark ? config.light : config.dark }
    /// Voile que règle la fenêtre.
    var edited: WritableKeyPath<Config, VeilStyle> { config.split && !editDark ? \.light : \.dark }
    /// Voile que règlent l'icône et le panneau : celui qui est à l'écran.
    var active: WritableKeyPath<Config, VeilStyle> { config.split && !systemIsDark ? \.light : \.dark }

    private func changed(_ old: Config) {
        L.force(config.language)
        Fonts.apply(config.legibleFont)
        if config.split && !old.split { editDark = systemIsDark }
        guard !preview else { return }
        saving?.cancel()
        let w = DispatchWorkItem { MainActor.assumeIsolated { Model.shared.config.save() } }
        saving = w
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: w)
        if old.theme != config.theme { applyTheme() }
        if old.shortcut != config.shortcut { shortcutFailed = !HotKey.register(config.shortcut) }
        if old.language != config.language { AppDelegate.shared?.languageChanged() }
        if old.enabled != config.enabled || old.language != config.language || old.split != config.split
            || old.dark.intensity != config.dark.intensity || old.light.intensity != config.light.intensity { Presence.shared.update() }
        if old.textScale != config.textScale || old.zoom != config.zoom || old.legibleFont != config.legibleFont || old.language != config.language {
            DispatchQueue.main.async { AppDelegate.shared?.applySize() }
        }
        FocusWatcher.shared.refresh()
    }
    func saveNow() { saving?.cancel(); if !preview { config.save() } }

    func applyTheme() { Socle.apply(config.theme == .light ? .light : config.theme == .dark ? .dark : .system) }

    func noteFront(_ app: NSRunningApplication?, trusted now: Bool) {
        if let app, app.processIdentifier != getpid() { frontApp = app }
        if trusted != now { trusted = now }
    }
    func refreshSystem() { trusted = AXIsProcessTrusted(); atLogin = SMAppService.mainApp.status == .enabled }

    func setLogin(_ on: Bool) {
        do { if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() } } catch {
            NSLog("mHAZE : ouverture au démarrage : \(error.localizedDescription)")
            SMAppService.openSystemSettingsLoginItems()
        }
        atLogin = SMAppService.mainApp.status == .enabled
    }
    func askAccessibility() { _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary) }

    func nudge(_ delta: Double) {
        let v = config[keyPath: active].intensity
        config[keyPath: active].intensity = min(100, max(0, (v + delta).rounded()))
    }
    func isPaused(_ id: String?) -> Bool { config.pausedApps.contains { $0.id == id } }
    func togglePause(id: String, name: String) {
        if isPaused(id) { config.pausedApps.removeAll { $0.id == id } } else { config.pausedApps.append(PausedApp(id: id, name: name)) }
    }
    func reset() {
        let d = Config()
        config[keyPath: edited] = edited == \.light ? d.light : d.dark
        config.wholeApp = d.wholeApp; config.perScreen = d.perScreen; config.edges = d.edges; config.edgesBlurred = d.edgesBlurred
    }
    func zoom(_ step: Int) {
        config.zoom = InterfaceZoom.next(from: shownZoom, step: step, in: InterfaceZoom.available(in: Sizes.area, base: Sizes.base))
    }
}
