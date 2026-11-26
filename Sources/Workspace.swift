import Foundation
import Observation

/// Everything the window shows that has to outlast its views. SwiftUI rebuilds the window's
/// views whenever Finder opens a file in the app, so state held in them would be lost each time.
@MainActor
@Observable
final class Workspace {
    var selectedTool: Tool = .viewer
    let viewer = DropModel(acceptedTypes: ViewerView.acceptedTypes)
    let comparison = ComparisonViewModel()
    let assetGenerator = AssetGeneratorViewModel()

    /// Shows files opened from Finder in the viewer, bringing it to the front.
    func open(_ urls: [URL]) {
        viewer.importURLs(urls)
        selectedTool = .viewer
    }
}
