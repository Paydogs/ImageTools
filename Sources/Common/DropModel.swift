import AppKit
import Observation
import UniformTypeIdentifiers

/// Holds the list of dropped images and handles incoming drops.
@MainActor
@Observable
final class DropModel {
    var items: [DroppedImage] = []

    /// File types a drop or the open panel takes; anything else is ignored.
    let acceptedTypes: [UTType]

    init(acceptedTypes: [UTType] = [.png, .jpeg]) {
        self.acceptedTypes = acceptedTypes
    }

    /// Loads dropped file URLs, keeping only supported images. Loading happens off the
    /// main thread; each successfully loaded image is appended on the main actor.
    func handleDrop(providers: [NSItemProvider]) -> Bool {
        // Copied out so the off-main loader never touches the main-actor model.
        let types = acceptedTypes
        var handled = false
        for provider in providers where provider.canLoadObject(ofClass: URL.self) {
            handled = true
            _ = provider.loadObject(ofClass: URL.self) { [weak self] url, _ in
                guard let self, let url, let item = DroppedImage(url: url, accepting: types) else { return }
                Task { @MainActor in self.items.append(item) }
            }
        }
        return handled
    }

    /// Imports file URLs directly (e.g. from the open panel), keeping only supported images.
    func importURLs(_ urls: [URL]) {
        for url in urls {
            if let item = DroppedImage(url: url, accepting: acceptedTypes) { items.append(item) }
        }
    }

    func clear() {
        items.removeAll()
    }

    /// Removes a single image.
    func remove(id: DroppedImage.ID) {
        items.removeAll { $0.id == id }
    }

    /// Renames the image's file on disk, keeping its extension. Throws for an empty name or one
    /// holding a path separator, and when the file system refuses — e.g. the name is taken.
    func rename(id: DroppedImage.ID, to name: String) throws {
        guard let index = items.firstIndex(where: { (item: DroppedImage) in item.id == id }) else { return }
        guard !name.isEmpty, !name.contains("/"), !name.contains(":") else {
            throw CocoaError(.fileWriteInvalidFileName)
        }
        let source = items[index].url
        let target = source.deletingLastPathComponent()
            .appendingPathComponent(name)
            .appendingPathExtension(source.pathExtension)
        guard target != source else { return }
        try FileManager.default.moveItem(at: source, to: target)
        items[index].url = target
    }

    /// Moves the image with `id` into the slot currently occupied by `targetID`.
    /// Returns false when either id is unknown or the move would change nothing.
    @discardableResult
    func move(id: DroppedImage.ID, toSlotOf targetID: DroppedImage.ID) -> Bool {
        guard id != targetID,
              let from = items.firstIndex(where: { $0.id == id }),
              let to = items.firstIndex(where: { $0.id == targetID }) else { return false }
        let item = items.remove(at: from)
        items.insert(item, at: to)
        return true
    }
}
