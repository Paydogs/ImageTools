import AppKit
import ImageIO
import UniformTypeIdentifiers

/// A single image that was dropped onto the app, with its loaded preview and metadata.
struct DroppedImage: Identifiable {
    let id = UUID()
    /// Changes when the file is renamed on disk.
    var url: URL
    let image: NSImage
    let byteSize: Int64
    let pixelWidth: Int
    let pixelHeight: Int

    /// User-editable base name used for exported files. Defaults to the source file name.
    var exportName: String

    var name: String { url.lastPathComponent }
    /// The file name without its extension.
    var baseName: String { url.deletingPathExtension().lastPathComponent }
    var ext: String { url.pathExtension.uppercased() }
    var formattedSize: String { ByteCountFormatter.string(fromByteCount: byteSize, countStyle: .file) }
    var resolution: String { "\(pixelWidth) × \(pixelHeight)" }

    /// The export base name, falling back to the source file name if the field is left blank.
    var effectiveName: String {
        let trimmed = exportName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? baseName : trimmed
    }
}

extension DroppedImage {
    /// Loads the image and its metadata from a file URL. Returns nil for files outside `types` or unreadable ones.
    init?(url: URL, accepting types: [UTType]) {
        guard let type = UTType(filenameExtension: url.pathExtension),
              types.contains(where: { (accepted: UTType) in type.conforms(to: accepted) }),
              let image = NSImage(contentsOf: url) else { return nil }
        self.url = url
        self.image = image
        self.exportName = url.deletingPathExtension().lastPathComponent

        let attributes = try? FileManager.default.attributesOfItem(atPath: url.path)
        self.byteSize = (attributes?[.size] as? NSNumber)?.int64Value ?? 0

        var width = 0
        var height = 0
        if let source = CGImageSourceCreateWithURL(url as CFURL, nil),
           let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] {
            width = (properties[kCGImagePropertyPixelWidth] as? NSNumber)?.intValue ?? 0
            height = (properties[kCGImagePropertyPixelHeight] as? NSNumber)?.intValue ?? 0
        }
        // Vector files (SVG, PDF) have no pixels; the size they draw at stands in.
        if width == 0 || height == 0 {
            width = Int(image.size.width.rounded())
            height = Int(image.size.height.rounded())
        }
        self.pixelWidth = width
        self.pixelHeight = height
    }
}
