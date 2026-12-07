import SwiftUI
import AppKit
import UniformTypeIdentifiers

/// Menu bar mirroring the Windows 7-Zip File Manager commands, plus a
/// Language menu and a command that makes Mac7zip the default opener for
/// archive types.
struct AppCommands: Commands {
    @ObservedObject var model: AppModel
    @ObservedObject var localization = Localization.shared

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button(L("Open…")) { model.openFromPanel() }
                .keyboardShortcut("o", modifiers: .command)
            Button(L("Add to Archive…")) { model.beginAdd() }
                .keyboardShortcut("n", modifiers: .command)
        }

        CommandGroup(after: .newItem) {
            Divider()
            Button(L("Open Inside")) { if let node = openInsideNode { model.openInside(node) } }
                .disabled(openInsideNode == nil)
            Button(L("Open Outside")) { if let node = openOutsideNode { model.openOutside(node) } }
                .disabled(openOutsideNode == nil)
            Button(L("View")) { if let node = singleFileNode { model.viewFile(node) } }
                .disabled(singleFileNode == nil)
            Button(L("Edit")) { if let node = singleFileNode { model.editFile(node) } }
                .disabled(singleFileNode == nil)
            Divider()
            Button(L("Rename")) { if let node = singleNode { model.beginRename(node) } }
                .disabled(singleNode == nil)
            Button(L("Copy To…")) { model.copySelectedTo() }
                .disabled(model.selection.isEmpty)
            Button(L("Move To…")) { model.moveSelectedTo() }
                .disabled(model.selection.isEmpty)
            Divider()
            Button(L("Create Folder")) { model.beginCreate(.folder) }
                .disabled(!model.hasArchive)
            Button(L("Create File")) { model.beginCreate(.file) }
                .disabled(!model.hasArchive)
            Divider()
            Button(L("Delete")) { model.deleteSelected() }
                .disabled(model.selection.isEmpty)
            Button(L("Properties")) { if let node = singleNode { model.showProperties(node) } }
                .disabled(singleNode == nil)
        }

        CommandGroup(after: .pasteboard) {
            Divider()
            Button(L("Select All")) { model.selectAllItems() }
                .keyboardShortcut("a", modifiers: .command)
                .disabled(!model.hasArchive)
            Button(L("Deselect All")) { model.deselectAllItems() }
                .keyboardShortcut("a", modifiers: [.command, .shift])
                .disabled(model.selection.isEmpty)
            Button(L("Invert Selection")) { model.invertSelection() }
                .disabled(!model.hasArchive)
        }

        CommandGroup(after: .toolbar) {
            Divider()
            Menu(L("Sort By")) {
                ForEach(SortKey.allCases) { key in
                    Toggle(key.title, isOn: Binding(
                        get: { model.sort.key == key },
                        set: { if $0 { model.sortBy(key) } }
                    ))
                }
            }
            .disabled(!model.hasArchive)
            Toggle(L("Ascending"), isOn: Binding(
                get: { model.sort.ascending },
                set: { _ in model.sortBy(model.sort.key) }
            ))
            .disabled(!model.hasArchive || model.sort.key == .unsorted)
            Toggle(L("Flat View"), isOn: Binding(
                get: { model.flatView },
                set: { _ in model.toggleFlatView() }
            ))
            .disabled(!model.hasArchive)
            Menu(L("Select Columns")) {
                ForEach(DetailsColumn.allCases) { column in
                    Toggle(column.title, isOn: Binding(
                        get: { model.visibleColumns.contains(column) },
                        set: { model.setColumn(column, visible: $0) }
                    ))
                }
            }
            Divider()
            Picker(L("View Mode"), selection: Binding(
                get: { model.viewMode },
                set: { model.setViewMode($0) }
            )) {
                ForEach(ViewMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.inline)
            Toggle(L("Show Folder Tree"), isOn: Binding(
                get: { model.showTreePanel },
                set: { _ in model.toggleTreePanel() }
            ))
            .keyboardShortcut("t", modifiers: [.command, .shift])
            Divider()
            Button(L("Refresh")) { model.refresh() }
                .keyboardShortcut("r", modifiers: .command)
                .disabled(!model.hasArchive)
        }

        CommandMenu(L("Operations")) {
            Button(L("Extract All…")) { model.beginExtractAll() }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(!model.hasArchive)
            Button(L("Extract Selected…")) { model.beginExtractSelected() }
                .disabled(!model.hasArchive || model.selection.isEmpty)
            Divider()
            Button(L("Test")) { model.testArchive() }
                .keyboardShortcut("t", modifiers: .command)
                .disabled(!model.hasArchive)
            Button(L("Delete")) { model.deleteSelected() }
                .disabled(!model.hasArchive || model.selection.isEmpty)
            Divider()
            Button(L("Info")) { model.showInfo() }
                .disabled(!model.hasArchive)
        }

        CommandMenu(L("Tools")) {
            Menu(L("Checksum")) {
                ForEach(["CRC32", "CRC64", "SHA1", "SHA256", "BLAKE2sp"], id: \.self) { algorithm in
                    Button(algorithm) { model.checksumArchive(algorithm: algorithm) }
                }
            }
            .disabled(!model.hasArchive)
        }

        CommandMenu(L("Go")) {
            Button(L("Go Up One Level")) { model.goUp() }
                .keyboardShortcut(.upArrow, modifiers: .command)
                .disabled(model.currentFolder.isEmpty)
            Button(L("Root")) { model.goRoot() }
                .keyboardShortcut(.upArrow, modifiers: [.command, .shift])
                .disabled(!model.hasArchive)
        }

        CommandMenu(L("Language")) {
            Picker("", selection: Binding(
                get: { localization.language },
                set: { localization.setLanguage($0) }
            )) {
                Text(L("System")).tag(AppLanguage.system)
                Text("English").tag(AppLanguage.english)
                Text("简体中文").tag(AppLanguage.simplifiedChinese)
            }
            .pickerStyle(.inline)
        }

        CommandMenu(L("Associate")) {
            Button(L("Open Archives with Mac7zip by Default")) {
                AssociateDefaults.setMac7zipAsDefaultHandler()
            }
            .disabled(!model.engineAvailable)
            Button(L("Restore System Default Handlers")) {
                AssociateDefaults.restoreSystemHandlers()
            }
        }

        CommandGroup(replacing: .help) {
            Button(L("About Mac7zip")) {
                NSApp.orderFrontStandardAboutPanel(options: [
                    .credits: NSAttributedString(
                        string: L("Mac7zip — a macOS GUI built on the official 7-Zip engine.\n7-Zip © Igor Pavlov.")
                    )
                ])
            }
        }
    }

    // MARK: - Selection helpers

    private var singleNode: ArchiveTreeNode? {
        model.selection.count == 1 ? model.selectedNodes.first : nil
    }

    private var singleFileNode: ArchiveTreeNode? {
        guard let node = singleNode, !node.isDirectory else { return nil }
        return node
    }

    private var openOutsideNode: ArchiveTreeNode? {
        guard let node = singleNode else { return nil }
        return node.isDirectory ? (SystemOpen.handles(node) ? node : nil) : node
    }

    private var openInsideNode: ArchiveTreeNode? {
        guard let node = singleNode else { return nil }
        if node.isDirectory { return SystemOpen.handles(node) ? node : nil }
        return ArchiveTypes.extensions.contains((node.name as NSString).pathExtension.lowercased()) ? node : nil
    }
}

/// Updates Launch Services so double-clicking an archive opens it in Mac7zip
/// instead of extracting it. The first launch applies the archive formats
/// automatically; the menu can repeat or undo it.
enum AssociateDefaults {
    /// Archive content types Mac7zip can open. Disk images are deliberately
    /// left out: double-clicking a .dmg should mount it, not open the browser.
    /// Mirrors the UTIs in `Scripts/Info.plist`.
    static let archiveTypes: [UTType] = [
        "org.7-zip.7-zip-archive",
        "org.7-zip.7z-001",
        "com.rarlab.rar-archive",
        "public.zip-archive",
        "public.tar-archive",
        "org.gnu.gnu-zip-archive",
        "org.gnu.gnu-zip-tar-archive",
        "public.bzip2-archive",
        "public.tar-bzip2-archive",
        "org.tukaani.xz-archive",
        "org.tukaani.tar-xz-archive",
        "org.zstandard.zst",
        "org.7-zip.lzma",
        "org.7-zip.lzh",
        "org.7-zip.arj",
        "org.7-zip.aes",
        "com.microsoft.cab",
        "com.microsoft.wim",
        "com.sun.java-archive",
        "com.google.android.apk-archive",
        "com.redhat.rpm-archive",
        "org.debian.deb-archive",
        "public.cpio-archive",
        "org.squashfs.squashfs",
    ].compactMap(UTType.init)

    private static let didAutoAssociateKey = "didAutoAssociateArchives"

    /// Associates the archive formats on the first launch, but only for an
    /// installed copy (a build in `build/` or on a mounted DMG would leave
    /// Launch Services pointing at a path that disappears).
    static func applyOnFirstLaunchIfNeeded() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: didAutoAssociateKey) else { return }
        let path = Bundle.main.bundleURL.standardizedFileURL.path
        guard path.hasPrefix("/Applications/")
                || path.hasPrefix(NSHomeDirectory() + "/Applications/") else { return }
        setMac7zipAsDefaultHandler(showAlert: false) { succeeded in
            if succeeded > 0 {
                defaults.set(true, forKey: didAutoAssociateKey)
            }
        }
    }

    /// Makes Mac7zip the default handler for every supported archive UTI.
    /// Launch Services applies the change asynchronously, so the completion
    /// runs after all requests settle.
    static func setMac7zipAsDefaultHandler(
        showAlert: Bool = true,
        completion: ((Int) -> Void)? = nil
    ) {
        let app = Bundle.main.bundleURL.standardizedFileURL
        let group = DispatchGroup()
        let lock = NSLock()
        var succeeded = 0

        for type in archiveTypes {
            group.enter()
            NSWorkspace.shared.setDefaultApplication(at: app, toOpen: type) { error in
                let resolved = NSWorkspace.shared.urlForApplication(toOpen: type)?.standardizedFileURL
                if error == nil, resolved == app {
                    lock.lock()
                    succeeded += 1
                    lock.unlock()
                }
                group.leave()
            }
        }

        group.notify(queue: .main) {
            if showAlert {
                let alert = NSAlert()
                alert.alertStyle = .informational
                if succeeded > 0 {
                    alert.messageText = L("Mac7zip is now the default opener")
                    alert.informativeText = LF(
                        "Double-clicking %d archive types will now open them in Mac7zip instead of extracting them.",
                        succeeded
                    )
                } else {
                    alert.messageText = L("Could not update associations")
                    alert.informativeText = L("Launch Services refused the change. Try again from the Associations menu.")
                }
                alert.runModal()
            }
            completion?(succeeded)
        }
    }

    /// Hands the archive types back to Archive Utility, which is what macOS
    /// uses for them before Mac7zip registers itself.
    static func restoreSystemHandlers() {
        let archiveUtility = URL(fileURLWithPath: "/System/Library/CoreServices/Applications/Archive Utility.app")
            .standardizedFileURL
        let group = DispatchGroup()
        let lock = NSLock()
        var restored = 0

        for type in archiveTypes {
            group.enter()
            NSWorkspace.shared.setDefaultApplication(at: archiveUtility, toOpen: type) { error in
                let resolved = NSWorkspace.shared.urlForApplication(toOpen: type)?.standardizedFileURL
                if error == nil, resolved == archiveUtility {
                    lock.lock()
                    restored += 1
                    lock.unlock()
                }
                group.leave()
            }
        }

        group.notify(queue: .main) {
            let alert = NSAlert()
            alert.alertStyle = .informational
            alert.messageText = L("System default handlers restored")
            alert.informativeText = LF(
                "%d archive types were handed back to the system default programs.",
                restored
            )
            alert.runModal()
        }
    }
}
