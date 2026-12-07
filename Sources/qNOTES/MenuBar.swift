import AppKit
import Carbon.HIToolbox
import SwiftUI
import qNOTESCore

/// Fenêtre du volet : sans cadre, redimensionnable, prend le focus clavier, se ferme avec Échap.
private final class QuickPanel: NSPanel {
    var onEscape: () -> Void = {}
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
    override func cancelOperation(_ sender: Any?) { onEscape() }
}

/// Icône dans la barre de menu + volet de notes rapide, redimensionnable (clic gauche), menu (clic droit).
@MainActor
final class MenuBarController: NSObject, NSWindowDelegate {
    static let defaultSize = NSSize(width: 440, height: 520)
    static let minSize = NSSize(width: 340, height: 280)
    static let sizeKeys = ("quickWidth", "quickHeight")

    private let model: AppModel
    private let store: NoteStore
    private let panel: QuickPanel
    private var item: NSStatusItem?
    private var lastShown = Date.distantPast
    /// Le volet était-il affiché quand le bouton a été enfoncé ? Le clic lui fait perdre le focus (il se ferme) avant l'action.
    private var visibleAtMouseDown: Bool?
    private var mouseMonitor: Any?
    private var resizeStart: (mouse: NSPoint, frame: NSRect)?
    private var menuAnchor = MenuAnchor()
    var openApp: () -> Void = {}
    var openSettings: () -> Void = {}
    var openAbout: () -> Void = {}

    init(model: AppModel, store: NoteStore) {
        self.model = model
        self.store = store
        panel = QuickPanel(contentRect: NSRect(origin: .zero, size: Self.savedSize()), styleMask: [.borderless, .resizable],
                           backing: .buffered, defer: false)
        super.init()
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.minSize = Self.minSize
        panel.maxSize = NSSize(width: 1200, height: 1400)
        panel.delegate = self
        panel.onEscape = { [weak self] in self?.close() }
        applyLevel()
        NotificationCenter.default.addObserver(forName: UserDefaults.didChangeNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.applyLevel() }
        }
    }

    /// Avertit l'appli quand le volet s'ouvre ou se ferme (rythme de relecture des notes).
    var onVisibilityChange: (Bool) -> Void = { _ in }

    /// Contenu du volet, construit à l'ouverture et libéré à la fermeture : fermé, il ne garde aucune vue en mémoire.
    private func ensureContent() {
        guard panel.contentView == nil || !(panel.contentView is NSHostingView<QuickView>) else { return }
        let content = QuickView(model: model, store: store,
                                openApp: { [weak self] in self?.close(); self?.openApp() },
                                beginResize: { [weak self] in self?.beginResize() },
                                resize: { [weak self] in self?.resize() })
        let host = NSHostingView(rootView: content)
        host.wantsLayer = true
        host.layer?.cornerRadius = 12
        host.layer?.masksToBounds = true
        panel.contentView = host
    }

    /// Niveau du volet selon le réglage : devant tout, ou au rang des fenêtres ordinaires (il passe alors derrière les autres).
    private func applyLevel() {
        panel.level = Prefs.panel == "back" ? .normal : .popUpMenu
    }

    /// Gros point blanc (image non « template » : il reste blanc quelle que soit la barre de menu).
    private static func whiteDot() -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { rect in
            NSColor.white.setFill()
            NSBezierPath(ovalIn: rect.insetBy(dx: 2, dy: 2)).fill()
            return true
        }
        image.isTemplate = false
        return image
    }

    private static func savedSize() -> NSSize {
        let d = Prefs.defaults
        let w = d.double(forKey: sizeKeys.0), h = d.double(forKey: sizeKeys.1)
        return w >= minSize.width && h >= minSize.height ? NSSize(width: w, height: h) : defaultSize
    }

    private func saveSize() {
        Prefs.defaults.set(Double(panel.frame.width), forKey: Self.sizeKeys.0)
        Prefs.defaults.set(Double(panel.frame.height), forKey: Self.sizeKeys.1)
    }

    var isVisible: Bool { item != nil }

    func setVisible(_ visible: Bool) {
        if visible, item == nil {
            let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
            if let button = status.button {
                button.image = Self.whiteDot()
                button.image?.accessibilityDescription = L("menubar.tooltip")
                // Pas d'info-bulle sur l'icône : macOS 27 peut la laisser affichée.
                button.target = self
                button.action = #selector(clicked)
                button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            }
            item = status
            mouseMonitor = NSEvent.addLocalMonitorForEvents(matching: .leftMouseDown) { [weak self] event in
                if let self, event.window != nil, event.window === self.item?.button?.window { self.visibleAtMouseDown = self.panel.isVisible }
                return event
            }
        } else if !visible, let status = item {
            close()
            if let monitor = mouseMonitor { NSEvent.removeMonitor(monitor); mouseMonitor = nil }
            NSStatusBar.system.removeStatusItem(status)
            item = nil
        }
    }

    @objc private func clicked() {
        // Un clic réel place le curseur sur l'icône affichée ; une activation par accessibilité ne dit rien de sa position.
        let event = NSApp.currentEvent?.type
        let click = event == .leftMouseUp || event == .rightMouseUp ? NSEvent.mouseLocation : nil
        if event == .rightMouseUp { showMenu(click: click); return }
        // Un second clic sur l'icône referme le volet ; il ne doit pas le rouvrir parce que le clic l'a déjà fait fermer.
        let wasVisible = visibleAtMouseDown ?? (panel.isVisible)
        visibleAtMouseDown = nil
        if wasVisible { close() } else { show(click: click) }
    }

    /// Rectangle de l'icône à l'écran et son écran, corrigés quand la fenêtre de l'icône est restée ailleurs.
    private func anchor(click: NSPoint?) -> (rect: NSRect, screen: NSScreen?)? {
        guard let button = item?.button, let window = button.window else { return nil }
        let known = window.convertToScreen(button.convert(button.bounds, to: nil))
        let clicked = click.flatMap { point in NSScreen.screens.first { NSMouseInRect(point, $0.frame, false) } }
        var barBottom = known.minY
        if let screen = clicked {
            barBottom = screen.frame.maxY - max(screen.frame.maxY - screen.visibleFrame.maxY, NSStatusBar.system.thickness)
        }
        let rect = menuAnchor.resolve(known: known, click: click, barBottom: barBottom)
        let center = NSPoint(x: rect.midX, y: rect.midY)
        return (rect, NSScreen.screens.first { NSMouseInRect(center, $0.frame, false) } ?? window.screen)
    }

    func toggle() {
        if panel.isVisible { close() } else { show() }
    }

    func close() {
        panel.orderOut(nil)
        onVisibilityChange(false)
        // Après la fin de l'édition en cours (le texte est déjà dans le magasin), les vues du volet sont libérées.
        DispatchQueue.main.async { [weak self] in
            guard let self, !self.panel.isVisible else { return }
            self.panel.contentView = nil
        }
    }

    func show(click: NSPoint? = nil) {
        if model.selectedID == nil || store.note(model.selectedID!) == nil {
            if let first = store.notes.first { model.selectedID = first.id } else { model.newNote() }
        }
        ensureContent()
        onVisibilityChange(true)
        let size = panel.frame.size
        var origin = NSPoint(x: 100, y: 100)
        if let (icon, screen) = anchor(click: click) {
            origin = NSPoint(x: icon.midX - size.width / 2, y: icon.minY - 4 - size.height)
            let area = (screen ?? NSScreen.main)?.visibleFrame ?? .zero
            origin.x = max(area.minX + 8, min(origin.x, area.maxX - size.width - 8))
            origin.y = max(area.minY + 8, origin.y)
        }
        panel.setFrameOrigin(origin)
        lastShown = Date()
        NSApp.activate(ignoringOtherApps: true)
        panel.orderFrontRegardless()
        panel.makeKey()
        DispatchQueue.main.async { [weak self] in
            guard let view = self?.panel.contentView,
                  let text = view.firstDescendant(ofType: NoteTextView.self, where: { _ in true }) else { return }
            self?.panel.makeFirstResponder(text)
        }
    }

    func windowDidResignKey(_ notification: Notification) {
        // Le changement d'application en cours d'ouverture ne doit pas refermer aussitôt le volet.
        guard Prefs.panel == "auto", panel.isVisible, Date().timeIntervalSince(lastShown) > 0.3 else { return }
        close()
    }

    func windowDidEndLiveResize(_ notification: Notification) { saveSize() }

    // Poignée du coin : le coin haut-gauche reste en place, la souris (coordonnées écran) donne la nouvelle taille.
    private func beginResize() { resizeStart = (NSEvent.mouseLocation, panel.frame) }

    private func resize() {
        guard let start = resizeStart else { return }
        let now = NSEvent.mouseLocation
        let width = max(Self.minSize.width, min(panel.maxSize.width, start.frame.width + now.x - start.mouse.x))
        let height = max(Self.minSize.height, min(panel.maxSize.height, start.frame.height - (now.y - start.mouse.y)))
        panel.setFrame(NSRect(x: start.frame.minX, y: start.frame.maxY - height, width: width, height: height), display: true)
        if NSEvent.pressedMouseButtons == 0 { saveSize(); resizeStart = nil }
    }

    private func showMenu(click: NSPoint?) {
        let menu = NSMenu()
        func add(_ title: String, _ action: Selector) {
            let entry = NSMenuItem(title: title, action: action, keyEquivalent: "")
            entry.target = self
            menu.addItem(entry)
        }
        add(L("menubar.open"), #selector(menuOpen))
        add(L("note.new"), #selector(menuNew))
        add(L("menu.settings"), #selector(menuSettings))
        add(L("about.menu"), #selector(menuAbout))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: L("menu.quit"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: ""))
        // Jamais `item.menu` : avec plusieurs écrans, macOS ouvre alors le menu loin de l'icône.
        guard let (icon, screen) = anchor(click: click) else { return }
        var x = icon.minX
        if let area = screen?.frame { x = min(max(x, area.minX), area.maxX - menu.size.width - 4) }
        item?.button?.highlight(true)
        menu.popUp(positioning: nil, at: NSPoint(x: x, y: icon.minY - 4), in: nil)
        item?.button?.highlight(false)
    }

    @objc private func menuOpen() { openApp() }
    @objc private func menuNew() { model.newNote(); show() }
    @objc private func menuSettings() { openSettings() }
    @objc private func menuAbout() { openAbout() }
}

// MARK: Volet

private let dotColors: [Color] = RichText.palette.map { Color(hex: $0) }

struct QuickView: View {
    @ObservedObject var model: AppModel
    @ObservedObject var store: NoteStore
    var openApp: () -> Void = {}
    var beginResize: () -> Void = {}
    var resize: () -> Void = {}
    @State private var resizing = false
    @State private var selection = ""
    @AppStorage(Prefs.fontSize) private var fontSize = Prefs.defaultFontSize
    @AppStorage(Prefs.fontFamily) private var fontFamily = ""
    @AppStorage(Prefs.monospaced) private var mono = false
    @AppStorage(Prefs.dotNumbers) private var dotNumbers = false

    var body: some View {
        let note = model.selectedID.flatMap { store.note($0) }
        VStack(spacing: 0) {
            HStack(spacing: Socle.M.space2) {
                // Toutes les notes, dans l'ordre choisi dans la liste ; les couleurs se répètent au-delà de sept.
                ScrollViewReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Socle.M.space2) {
                            ForEach(Array(store.notes.enumerated()), id: \.element.id) { index, entry in
                                Dot(color: dotColors[index % dotColors.count], number: dotNumbers ? index + 1 : nil, selected: entry.id == model.selectedID,
                                    title: entry.title.isEmpty ? L("note.untitled") : entry.title)
                                    .id(entry.id)
                                    .onTapGesture { model.selectedID = entry.id }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .onChange(of: model.selectedID) { _, id in if let id { withAnimation { proxy.scrollTo(id) } } }
                }
                Button { model.newNote() } label: { Image(systemName: "plus").font(.system(size: 13)) }
                    .buttonStyle(SocleButtonStyle(.tertiary, height: 28)).frame(width: 34)
                    .help(L("note.new"))
                Menu {
                    ForEach(store.notes.prefix(60)) { entry in
                        Button((entry.pinned ? "📌 " : "") + (entry.title.isEmpty ? L("note.untitled") : entry.title)) { model.selectedID = entry.id }
                    }
                } label: { Image(systemName: "list.bullet").font(.system(size: 13)) }
                    .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize()
                    .help(L("menubar.notes"))
            }
            .padding(.horizontal, Socle.M.space3).padding(.vertical, Socle.M.space2)
            Rectangle().fill(Socle.C.border).frame(height: 1)
            if let note {
                NoteEditor(noteID: note.id, text: note.text, rtf: note.rtf, fontSize: fontSize, fontFamily: mono ? RichText.monoFamily : fontFamily,
                           onChange: { store.update(id: note.id, text: $0, rtf: $1) },
                           onSelection: { selection = $0 })
            } else {
                Spacer()
            }
            Rectangle().fill(Socle.C.border).frame(height: 1)
            HStack(spacing: Socle.M.space3) {
                let counts = TextCounts(selection.isEmpty ? (note?.text ?? "") : selection)
                Text(L("count.words", counts.words) + " · " + L("count.chars", counts.characters))
                    .socle(Socle.T.meta).foregroundStyle(Socle.C.textSubtle)
                Spacer()
                Button(action: openApp) { Image(systemName: "arrow.up.forward.app").font(.system(size: 13)) }
                    .buttonStyle(SocleButtonStyle(.tertiary, height: 26)).frame(width: 32)
                    .help(L("menubar.open"))
                Image(systemName: "arrow.up.left.and.arrow.down.right").font(.system(size: 10))
                    .foregroundStyle(Socle.C.textSubtle).frame(width: 22, height: 22).contentShape(Rectangle())
                    .onHover { inside in if inside { NSCursor.crosshair.push() } else { NSCursor.pop() } }
                    .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .global)
                        .onChanged { _ in if !resizing { resizing = true; beginResize() }; resize() }
                        .onEnded { _ in resizing = false; resize() })
                    .help(L("menubar.resize"))
            }
            .padding(.horizontal, Socle.M.space3).padding(.vertical, Socle.M.space1_5)
            .surfaceBackground(Socle.C.surfaceRaised)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .surfaceBackground(Socle.C.surface, base: true)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Socle.C.borderStrong, lineWidth: 1))
    }
}

private struct Dot: View {
    let color: Color
    let number: Int?
    let selected: Bool
    let title: String

    var body: some View {
        let size: CGFloat = number == nil ? 14 : 18
        Circle().fill(color).frame(width: size, height: size)
            .overlay {
                if let number { Text("\(number)").font(.system(size: 10, weight: .bold)).foregroundStyle(Color.black.opacity(0.8)) }
            }
            .overlay(Circle().stroke(Socle.C.textStrong, lineWidth: selected ? 2 : 0).padding(-3))
            .frame(width: 24, height: 24)
            .contentShape(Rectangle())
            .help(title)
    }
}

// MARK: Raccourci global

/// Raccourci clavier global (Carbon : aucune autorisation d'accessibilité nécessaire).
@MainActor
final class HotKey {
    private var ref: EventHotKeyRef?
    private var handler: EventHandlerRef?
    private let onPress: () -> Void

    init(onPress: @escaping () -> Void) { self.onPress = onPress }

    var isRegistered: Bool { ref != nil }

    func register(keyCode: Int = kVK_ANSI_N, modifiers: Int = controlKey | optionKey) {
        guard ref == nil else { return }
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, userData in
            guard let userData else { return noErr }
            let hotKey = Unmanaged<HotKey>.fromOpaque(userData).takeUnretainedValue()
            DispatchQueue.main.async { MainActor.assumeIsolated { hotKey.onPress() } }
            return noErr
        }, 1, &spec, Unmanaged.passUnretained(self).toOpaque(), &handler)
        RegisterEventHotKey(UInt32(keyCode), UInt32(modifiers), EventHotKeyID(signature: OSType(0x714E_4F54), id: 1),
                            GetApplicationEventTarget(), 0, &ref)
    }

    func unregister() {
        if let ref { UnregisterEventHotKey(ref) }
        if let handler { RemoveEventHandler(handler) }
        ref = nil
        handler = nil
    }
}
