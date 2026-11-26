import AppKit
import SwiftUI

extension View {
    /// Makes this view an image in a side-by-side strip: a badge to drag it elsewhere or remove
    /// it, and a drop slot where another image's handle can be dropped to take its place.
    func stripItemControls(for item: DroppedImage,
                           dropTargetID: Binding<DroppedImage.ID?>,
                           onRemove: @escaping () -> Void,
                           onMove: @escaping (DroppedImage.ID) -> Bool) -> some View {
        modifier(StripItemControls(item: item,
                                   dropTargetID: dropTargetID,
                                   onRemove: onRemove,
                                   onMove: onMove))
    }
}

private struct StripItemControls: ViewModifier {
    let item: DroppedImage
    /// The image under a reorder drag right now, shared by the whole strip so only one slot lights up.
    @Binding var dropTargetID: DroppedImage.ID?
    let onRemove: () -> Void
    /// Moves the dragged image into this one's slot; false when nothing moved.
    let onMove: (DroppedImage.ID) -> Bool

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .topLeading) {
                ImageControls(item: item, onRemove: onRemove)
                    .padding(6)
            }
            .overlay(alignment: .leading) {
                if dropTargetID == item.id {
                    Rectangle()
                        .fill(Color.accentColor)
                        .frame(width: 3)
                        .allowsHitTesting(false)
                }
            }
            .dropDestination(for: String.self) { (identifiers: [String], _: CGPoint) in
                dropTargetID = nil
                guard let dragged = identifiers.first,
                      let id = UUID(uuidString: dragged) else { return false }
                return onMove(id)
            } isTargeted: { (targeted: Bool) in
                if targeted {
                    dropTargetID = item.id
                } else if dropTargetID == item.id {
                    dropTargetID = nil
                }
            }
    }
}

/// The per-image badge: a hamburger handle to drag the image to a new position, and an ✕ to remove it.
private struct ImageControls: View {
    let item: DroppedImage
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "line.3.horizontal")
                .foregroundStyle(.secondary)
                .contentShape(Rectangle())
                .draggable(item.id.uuidString) {
                    Image(nsImage: item.image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 80, height: 80)
                }
                .onHover { inside in
                    if inside { NSCursor.openHand.push() } else { NSCursor.pop() }
                }
                .help("Drag onto another image to reorder")

            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.red)
            }
            .buttonStyle(.plain)
            .help("Remove this image")
        }
        .font(.system(size: 12, weight: .semibold))
        .padding(.horizontal, 7)
        .padding(.vertical, 4)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(Color.secondary.opacity(0.25)))
    }
}
