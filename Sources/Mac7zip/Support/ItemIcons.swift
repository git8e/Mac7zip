import AppKit
import UniformTypeIdentifiers

/// Items that macOS opens itself rather than browsing as archives.
///
/// Double-clicking one of these inside an archive extracts it and hands it to
/// the system — launch an app, mount a disk image, run an installer. The
/// context menu still offers "Open Inside" so their contents can be browsed.
enum SystemOpen {
    /// Directories that are really a single openable item.
    static let bundleExtensions: Set<String> = ["app", "sparsebundle"]

    /// File types with a native macOS handler.
    static let fileExtensions: Set<String> = [
        "dmg", "iso", "img", "cdr", "sparseimage", "pkg", "mpkg",
    ]

    static func handles(_ node: ArchiveTreeNode) -> Bool {
        let ext = (node.name as NSString).pathExtension.lowercased()
        guard !ext.isEmpty else { return false }
        return node.isDirectory ? bundleExtensions.contains(ext) : fileExtensions.contains(ext)
    }
}

/// Icons for items shown inside an archive.
///
/// Most items get a monochrome SF Symbol, but application bundles, disk images
/// and installers use the icon macOS itself shows for that type, so they are
/// recognisable at a glance.
enum ItemIcons {
    static func systemIcon(for node: ArchiveTreeNode, size: CGFloat) -> NSImage? {
        guard let type = systemType(for: node) else { return nil }
        let image = NSWorkspace.shared.icon(for: type)
        image.size = NSSize(width: size, height: size)
        return image
    }

    private static func systemType(for node: ArchiveTreeNode) -> UTType? {
        let ext = (node.name as NSString).pathExtension.lowercased()
        guard !ext.isEmpty else { return nil }
        let matches = node.isDirectory
            ? iconBundleExtensions.contains(ext)
            : iconFileExtensions.contains(ext)
        guard matches else { return nil }
        return UTType(filenameExtension: ext)
    }

    /// Bundles that deserve their own icon (Finder shows a package icon too).
    private static let iconBundleExtensions: Set<String> = [
        "app", "appex", "bundle", "framework", "xpc", "sparsebundle",
    ]

    /// Disk images and installers.
    private static let iconFileExtensions: Set<String> = [
        "dmg", "iso", "img", "cdr", "sparseimage", "pkg", "mpkg",
    ]
}
