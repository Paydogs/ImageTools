import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// Shows dropped images, SVGs and PDFs (first page) side by side, each in a dark blue frame
/// above its info box, filling the height and scrolling sideways when they outgrow the width.
struct ViewerView: View {
    /// Matches the document types in Project.swift, so whatever Finder opens here is shown.
    static let acceptedTypes: [UTType] = [.png, .jpeg, .svg, .pdf]

    let model: DropModel
    /// The image under a reorder drag, highlighted as the drop slot.
    @State private var dropTargetID: DroppedImage.ID?

    private static let frameColor = Color(red: 0.05, green: 0.15, blue: 0.45)
    private static let frameWidth: CGFloat = 2
    /// Space between the frames, and around the strip.
    private static let gap: CGFloat = 8

    var body: some View {
        HStack(spacing: 0) {
            ToolSidebar(model: model) {
                if !model.items.isEmpty {
                    Button("Clear Workspace", role: .destructive, action: model.clear)
                        .buttonStyle(.bordered)
                        .frame(maxWidth: .infinity)
                }
            }

            Divider()

            Group {
                if model.items.isEmpty {
                    Text("Drop or select images to view")
                        .foregroundStyle(.secondary)
                } else {
                    strip
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 600, minHeight: 400)
    }

    private var strip: some View {
        GeometryReader { (geometry: GeometryProxy) in
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: Self.gap) {
                    ForEach(model.items) { (item: DroppedImage) in
                        // The info box keeps its own height; the image takes what is left.
                        VStack(alignment: .leading, spacing: Self.gap) {
                            FittedImage(image: item.image)
                                .stripItemControls(for: item,
                                                   dropTargetID: $dropTargetID,
                                                   onRemove: { model.remove(id: item.id) },
                                                   onMove: { (draggedID: DroppedImage.ID) in
                                                       model.move(id: draggedID, toSlotOf: item.id)
                                                   })
                                // Drawn in its own padding, so the frame never covers the image's edge.
                                .padding(Self.frameWidth)
                                .overlay {
                                    Rectangle()
                                        .strokeBorder(Self.frameColor, lineWidth: Self.frameWidth)
                                        .allowsHitTesting(false)
                                }

                            ImageInfoBox(item: item) { (name: String) in
                                try model.rename(id: item.id, to: name)
                            }
                        }
                        .frame(height: max(0, geometry.size.height - 2 * Self.gap))
                    }
                }
                .padding(Self.gap)
            }
        }
    }
}

/// Draws through AppKit because SwiftUI's `Image` rasterises an `NSImage` at its own size,
/// blurring SVG and PDF when scaled up; `NSImageView` redraws vectors at the size shown.
private struct FittedImage: NSViewRepresentable {
    let image: NSImage

    func makeNSView(context: Context) -> NSImageView {
        let view = PassiveImageView()
        view.imageScaling = .scaleProportionallyUpOrDown
        return view
    }

    func updateNSView(_ view: NSImageView, context: Context) {
        view.image = image
    }

    /// The largest size of the image's own shape that fits the proposal, so a frame around it hugs
    /// the image. An open dimension follows the other one, as the strip's free width does its height.
    func sizeThatFits(_ proposal: ProposedViewSize, nsView: NSImageView, context: Context) -> CGSize? {
        let natural = image.size
        guard natural.width > 0, natural.height > 0 else { return .zero }
        let scale = min((proposal.width ?? .infinity) / natural.width,
                        (proposal.height ?? .infinity) / natural.height)
        guard scale.isFinite else { return natural }
        return CGSize(width: natural.width * scale, height: natural.height * scale)
    }
}

/// Lets the mouse through to SwiftUI, so the drag handle and remove button over the image keep working.
private final class PassiveImageView: NSImageView {
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}

#Preview {
    ViewerView(model: DropModel(acceptedTypes: ViewerView.acceptedTypes))
}
