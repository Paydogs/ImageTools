import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// A small dashed drop target that accepts the model's file types, or opens a file picker when clicked.
/// Fills the width it is given so it fits whatever column hosts it.
struct DropZoneView: View {
    let model: DropModel
    @State private var isTargeted = false

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "photo.badge.plus")
                .font(.system(size: 22))
            Text("Drop\n\(typesLabel)")
                .font(.caption2)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(isTargeted ? Color.accentColor : Color.secondary)
        .frame(maxWidth: .infinity)
        .frame(height: 100)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isTargeted ? Color.accentColor.opacity(0.1) : Color.clear)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(
                    isTargeted ? Color.accentColor : Color.secondary,
                    style: StrokeStyle(lineWidth: 1.5, dash: [5])
                )
        )
        .contentShape(Rectangle())
        .onTapGesture(perform: openPanel)
        .help("Click to choose images, or drop them here")
        .onDrop(of: [.fileURL], isTargeted: $isTargeted) { providers in
            model.handleDrop(providers: providers)
        }
    }

    /// The accepted types, e.g. "PNG / JPG".
    private var typesLabel: String {
        model.acceptedTypes.map(\.dropLabel).joined(separator: " / ")
    }

    private func openPanel() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true
        panel.allowedContentTypes = model.acceptedTypes
        panel.message = "Choose one or more images to import"
        if panel.runModal() == .OK {
            model.importURLs(panel.urls)
        }
    }
}

private extension UTType {
    /// The type's extension for the drop zone label. JPEG keeps the familiar "JPG" over its preferred "jpeg".
    var dropLabel: String {
        (self == .jpeg ? "jpg" : preferredFilenameExtension ?? identifier).uppercased()
    }
}
