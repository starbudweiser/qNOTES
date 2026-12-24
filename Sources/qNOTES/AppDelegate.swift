import AppKit
import SwiftUI
import UniformTypeIdentifiers
import qNOTESCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    let store: NoteStore
    let model: AppModel
    let backups: BackupScheduler
    let updates = UpdateEngine.shared
    private var window: NSWindow?
    private var widgetBridge: WidgetBridge?
    private var settingsWindow: NSWindow?
    private var menuBar: MenuBarController?
    private var hotKey: HotKey?
    private var appliedDisplay = ""
    private var isCapture: Bool { CommandLine.arguments.contains { $0.hasPrefix("--capture") } }

    override init() {
        let directory = (Prefs.sync ? NoteStore.iCloudDirectory : nil) ?? NoteStore.localDirectory
        store = NoteStore(directory: directory)
        model = AppModel(store: store)
        backups = BackupScheduler(store: store)
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        Socle.apply()
        buildMenu()
        updateWatching()
        for name in [NSApplication.didBecomeActiveNotification, NSApplication.didResignActiveNotification] {
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.updateWatching() }
            }
        }
        backups.start()
        // Essais (dossier de données redirigé) : le widget réel ne reçoit jamais de notes d'essai.
        if ProcessInfo.processInfo.environment["QNOTES_DATA_DIR"] == nil { widgetBridge = WidgetBridge(store: store) }
        updates.configure(repo: "qNOTES", lang: { Bundle.main.preferredLocalizations.first ?? "en" })
        updates.autoCheck = { Prefs.defaults.object(forKey: Prefs.autoUpdate) as? Bool ?? true }
        updates.autoInstall = { Prefs.defaults.object(forKey: Prefs.autoUpdate) as? Bool ?? true }
        updates.canInstall = { !NSApp.isActive }   // pas de relance pendant qu'on se sert de l'appli
        updates.start()
        setUpDisplay()
        NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.applyDisplay(); self?.applyWindowPrefs() }
        }
    }

    // MARK: Relecture du dossier des notes

    private var panelVisible = false
    private var watchInterval: TimeInterval = 0

    /// Toutes les 4 s quand qNOTES est utilisé (appli active ou volet ouvert), toutes les 30 s sinon :
    /// les notes venues d'iCloud arrivent quand même, sans réveiller le Mac pour rien.
    private func updateWatching() {
        let active = NSApp.isActive || panelVisible
        let interval: TimeInterval = active ? 4 : 30
        guard interval != watchInterval else { return }
        watchInterval = interval
        store.startWatching(interval: interval)
        if active { store.reload() }
    }

    // MARK: Dock et barre de menu

    private func setUpDisplay() {
        guard !isCapture else { return }
        let bar = MenuBarController(model: model, store: store)
        bar.openApp = { [weak self] in self?.showMainWindow() }
        bar.openSettings = { [weak self] in self?.showSettings() }
        bar.openAbout = { [weak self] in self?.showAbout() }
        bar.onVisibilityChange = { [weak self] visible in self?.panelVisible = visible; self?.updateWatching() }
        menuBar = bar
        hotKey = HotKey { [weak self] in
            guard let self else { return }
            if let bar = self.menuBar, bar.isVisible { bar.toggle() } else { self.showMainWindow() }
        }
        applyDisplay()
    }

    /// Applique les réglages Affichage (Dock, barre de menu, les deux) et le raccourci global ; sans effet si rien n'a changé.
    private func applyDisplay() {
        guard let bar = menuBar, let hotKey else { return }
        let key = Prefs.display + (Prefs.hotkey ? "+hotkey" : "")
        guard key != appliedDisplay else { return }
        appliedDisplay = key
        bar.setVisible(Prefs.display != "dock")
        NSApp.setActivationPolicy(Prefs.display == "menubar" ? .accessory : .regular)
        if Prefs.hotkey { hotKey.register() } else { hotKey.unregister() }
    }

    /// « Toujours au premier plan » et « Fond translucide » pour la fenêtre principale, appliqués en direct.
    private func applyWindowPrefs() {
        guard let w = window else { return }
        w.level = Prefs.onTop ? .floating : .normal
        w.isOpaque = !Prefs.translucentWindow
        w.backgroundColor = Prefs.translucentWindow ? .clear : .windowBackgroundColor
    }

    private var shownOnActivation = false

    /// La fenêtre s'ouvre quand l'appli devient active (lancement par l'utilisateur), pas quand Raccourcis la lance en arrière-plan.
    func applicationDidBecomeActive(_ notification: Notification) {
        guard !shownOnActivation else { return }
        shownOnActivation = true
        if Prefs.display == "menubar" { return }   // seule l'icône de la barre de menu : pas de fenêtre au lancement
        if window == nil, !NSApp.windows.contains(where: { $0.isVisible }) { showMainWindow() }
    }

    /// Lien `qnotes://note/<id>` (clic sur le widget) : ouvre la note.
    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            guard let id = WidgetShare.noteID(from: url), store.note(id) != nil else { continue }
            shownOnActivation = true
            showMainWindow()
            model.query = ""
            model.selectedID = id
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag { showMainWindow() }
        return true
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { Prefs.display == "dock" }

    func applicationWillTerminate(_ notification: Notification) {
        store.flush()
    }

    // MARK: Fenêtres

    func makeMainWindow() -> NSWindow {
        let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 980, height: 660),
                         styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        w.sable()
        w.title = "qNOTES"
        w.minSize = NSSize(width: 860, height: 460)
        w.isReleasedWhenClosed = false
        w.delegate = self
        w.contentView = NSHostingView(rootView: ContentView(model: model, store: store))
        w.socleCenter()
        return w
    }

    func showMainWindow() {
        if window == nil { window = makeMainWindow() }
        applyWindowPrefs()
        window?.present()
    }

    @objc func showSettings() {
        if settingsWindow == nil {
            let actions = SettingsActions(
                applySync: { [weak self] in self?.applySync() },
                backupNow: { [weak self] in self?.backups.backupNow() ?? false },
                restore: { [weak self] in self?.backups.restore($0) ?? false },
                checkUpdates: { [weak self] in self?.updates.checkNow() })
            let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 560, height: 640), styleMask: [.titled, .closable], backing: .buffered, defer: false)
            w.title = L("menu.settings.title")
            w.isReleasedWhenClosed = false
            w.sable()
            w.contentView = NSHostingView(rootView: SettingsView(actions: actions))
            w.socleCenter()
            settingsWindow = w
        }
        settingsWindow?.present()
    }

    @objc func showAbout() { About.show() }

    func applySync() {
        if Prefs.sync, let cloud = NoteStore.iCloudDirectory {
            store.switchDirectory(to: cloud)
        } else {
            store.switchDirectory(to: NoteStore.localDirectory)
        }
    }

    // MARK: Actions de menu

    @objc func newNote() {
        showMainWindow()
        model.newNote()
    }

    @objc func deleteNote() {
        if let id = model.selectedID { model.requestDelete(id) }
    }

    @objc func exportNote() {
        guard let id = model.selectedID, let note = store.note(id) else { return }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.rtf]
        panel.nameFieldStringValue = (note.title.isEmpty ? L("note.untitled") : note.title).replacingOccurrences(of: "/", with: "-") + ".rtf"
        if panel.runModal() == .OK, let url = panel.url { try? RichText.rtf(of: note).write(to: url) }
    }

    // MARK: Import

    /// Import depuis Tot : dernière sauvegarde trouvée (lecture seule, Tot n'est pas modifié), sinon choix de fichiers.
    @objc func importNotes() {
        showMainWindow()
        if let url = Importer.latestTotBackup(), let notes = try? Importer.notes(from: url), !notes.isEmpty {
            let date = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date()
            let alert = NSAlert()
            alert.messageText = L("import.title")
            alert.informativeText = L("import.message", date.formatted(date: .abbreviated, time: .shortened), notes.count)
            alert.addButton(withTitle: L("import.latest"))
            alert.addButton(withTitle: L("import.choose"))
            alert.addButton(withTitle: L("common.cancel"))
            switch alert.runModal() {
            case .alertFirstButtonReturn: finishImport(notes)
            case .alertSecondButtonReturn: chooseImportFiles()
            default: break
            }
        } else {
            chooseImportFiles(message: L("import.none"))
        }
    }

    private func chooseImportFiles(message: String? = nil) {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [.json, .plainText, UTType(filenameExtension: "md") ?? .plainText]
        panel.message = message ?? L("import.panel")
        guard panel.runModal() == .OK else { return }
        let notes = panel.urls.flatMap { (try? Importer.notes(from: $0)) ?? [] }
        if notes.isEmpty {
            let alert = NSAlert()
            alert.messageText = L("import.empty")
            alert.runModal()
        } else {
            finishImport(notes)
        }
    }

    private func finishImport(_ notes: [Note]) {
        backups.backupNow()   // filet de sécurité avant d'ajouter quoi que ce soit
        let report = Importer.add(notes, to: store)
        if let first = report.firstID { model.selectedID = first }
        let alert = NSAlert()
        alert.messageText = L("import.done", report.added, report.alreadyPresent)
        alert.runModal()
    }

    @objc func togglePin() {
        guard let id = model.selectedID, let note = store.note(id) else { return }
        store.setPinned(id: id, !note.pinned)
    }

    @objc func focusSearch() {
        showMainWindow()
        if let field = window?.contentView?.firstDescendant(ofType: NSTextField.self, where: { $0.isEditable }) {
            window?.makeFirstResponder(field)
        }
    }

    @objc func formatAction(_ sender: NSMenuItem) {
        guard let raw = sender.representedObject as? String, let action = FormatAction(rawValue: raw) else { return }
        EditorController.shared.apply(action)
    }

    private func formatItems() -> [NSMenuItem] {
        let keys: [(FormatAction, String, NSEvent.ModifierFlags)] = [
            (.title, "1", .command), (.subtitle, "2", .command), (.body, "0", .command),
            (.bold, "b", .command), (.italic, "i", .command), (.underline, "u", .command), (.strike, "x", [.command, .shift]),
            (.alignLeft, "{", .command), (.alignCenter, "|", .command), (.alignRight, "}", .command),
            (.bullet, "8", [.command, .shift]), (.numbered, "7", [.command, .shift]), (.task, "t", [.command, .shift]),
            (.link, "k", .command), (.separator, "", .command),
        ]
        var items: [NSMenuItem] = []
        for (action, key, mods) in keys {
            let i = item(FormatLabels.name(action), #selector(formatAction(_:)), key, mods, target: self)
            i.representedObject = action.rawValue
            items.append(i)
            if action == .body || action == .strike || action == .alignRight || action == .task { items.append(.separator()) }
        }
        return items
    }

    // MARK: Menus

    private func item(_ title: String, _ action: Selector?, _ key: String = "", _ mods: NSEvent.ModifierFlags = .command, target: AnyObject? = nil) -> NSMenuItem {
        let i = NSMenuItem(title: title, action: action, keyEquivalent: key)
        i.keyEquivalentModifierMask = mods
        i.target = target
        return i
    }

    private func buildMenu() {
        let main = NSMenu()
        func add(_ title: String, _ items: [NSMenuItem]) {
            let holder = NSMenuItem()
            let menu = NSMenu(title: title)
            items.forEach(menu.addItem)
            holder.submenu = menu
            main.addItem(holder)
        }
        let updateItem = item(Updater.text("menu", lang: updates.currentLang), #selector(UpdateMenuTarget.fire), target: UpdateMenuTarget.shared)
        add("qNOTES", [
            item(L("about.menu"), #selector(showAbout), target: self),
            updateItem,
            .separator(),
            item(L("menu.settings"), #selector(showSettings), ",", target: self),
            .separator(),
            item(L("menu.hide"), #selector(NSApplication.hide(_:)), "h"),
            item(L("menu.hideothers"), #selector(NSApplication.hideOtherApplications(_:)), "h", [.command, .option]),
            item(L("menu.showall"), #selector(NSApplication.unhideAllApplications(_:))),
            .separator(),
            item(L("menu.quit"), #selector(NSApplication.terminate(_:)), "q"),
        ])
        add(L("menu.file"), [
            item(L("note.new"), #selector(newNote), "n", target: self),
            item(L("menu.pin"), #selector(togglePin), "p", [.command, .shift], target: self),
            item(L("menu.import"), #selector(importNotes), "i", [.command, .shift], target: self),
            item(L("menu.export"), #selector(exportNote), "e", [.command, .shift], target: self),
            .separator(),
            item(L("note.delete"), #selector(deleteNote), String(UnicodeScalar(NSBackspaceCharacter)!), .command, target: self),
            .separator(),
            item(L("menu.close"), #selector(NSWindow.performClose(_:)), "w"),
        ])
        add(L("menu.edit"), [
            item(L("menu.undo"), Selector(("undo:")), "z"),
            item(L("menu.redo"), Selector(("redo:")), "z", [.command, .shift]),
            .separator(),
            item(L("menu.cut"), #selector(NSText.cut(_:)), "x"),
            item(L("menu.copy"), #selector(NSText.copy(_:)), "c"),
            item(L("menu.paste"), #selector(NSText.paste(_:)), "v"),
            item(L("menu.selectall"), #selector(NSText.selectAll(_:)), "a"),
            .separator(),
            item(L("menu.find"), #selector(NSResponder.performTextFinderAction(_:)), "f").tagged(1),
            item(L("menu.search"), #selector(focusSearch), "f", [.command, .option], target: self),
        ])
        add(L("menu.format"), formatItems())
        add(L("menu.window"), [
            item(L("menu.minimize"), #selector(NSWindow.performMiniaturize(_:)), "m"),
            item(L("menu.zoom"), #selector(NSWindow.performZoom(_:))),
        ])
        NSApp.mainMenu = main
        NSApp.windowsMenu = main.items.last?.submenu
    }
}

private extension NSMenuItem {
    func tagged(_ tag: Int) -> NSMenuItem { self.tag = tag; return self }
}

extension NSView {
    func firstDescendant<T: NSView>(ofType: T.Type, where match: (T) -> Bool) -> T? {
        for sub in subviews {
            if let t = sub as? T, match(t) { return t }
            if let found = sub.firstDescendant(ofType: ofType, where: match) { return found }
        }
        return nil
    }
}
