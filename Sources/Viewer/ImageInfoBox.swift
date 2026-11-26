import SwiftUI

/// The details under an image in the viewer: its file name, which renames the file when edited,
/// then its extension and resolution.
struct ImageInfoBox: View {
    let item: DroppedImage
    /// Renames the file on disk; throws when the name is invalid or taken.
    let onRename: (String) throws -> Void

    @State private var name = ""
    @State private var renameError: String?
    @FocusState private var isFocused: Bool

    private static let labelWidth: CGFloat = 70

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            row("Name") {
                TextField("Name", text: $name)
                    .textFieldStyle(.roundedBorder)
                    .font(.callout)
                    .focused($isFocused)
                    .onSubmit(commit)
                    .onExitCommand { name = item.baseName }
                    .onChange(of: isFocused) { (_: Bool, focused: Bool) in
                        if !focused { commit() }
                    }
                    .help("Edit and press Return to rename the file")
            }
            row("Extension") { Text(item.ext) }
            row("Resolution") { Text(item.resolution) }
        }
        .padding(8)
        .frame(width: 240)
        .background(RoundedRectangle(cornerRadius: 6).fill(Color(nsColor: .controlBackgroundColor)))
        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Color.secondary.opacity(0.2)))
        .onAppear { name = item.baseName }
        .onChange(of: item.url) { name = item.baseName }
        .alert("Couldn’t Rename",
               isPresented: Binding(get: { renameError != nil },
                                    set: { (shown: Bool) in if !shown { renameError = nil } }),
               actions: {},
               message: { Text(renameError ?? "") })
    }

    /// Renames once the edit is done. A failure puts the current name back before the alert
    /// shows, so the focus the alert takes does not retry the same name.
    private func commit() {
        name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard name != item.baseName else { return }
        do {
            try onRename(name)
        } catch {
            name = item.baseName
            renameError = error.localizedDescription
        }
    }

    private func row(_ label: String, @ViewBuilder value: () -> some View) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: Self.labelWidth, alignment: .leading)
            value()
                .font(.callout)
                .textSelection(.enabled)
        }
    }
}
