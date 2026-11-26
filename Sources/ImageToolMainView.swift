import SwiftUI

/// A tool the main window shows as a tab.
enum Tool: String, CaseIterable, Identifiable {
    case viewer
    case comparison
    case assetGenerator

    var id: String { rawValue }

    var title: String {
        switch self {
        case .viewer: "Viewer"
        case .assetGenerator: "Asset Generator"
        case .comparison: "Comparison"
        }
    }

    var icon: String {
        switch self {
        case .viewer: "photo"
        case .assetGenerator: "photo.on.rectangle.angled"
        case .comparison: "rectangle.split.2x1"
        }
    }

}

/// The app's single window: every tool lives in its own tab, filling the screen.
struct ImageToolMainView: View {
    @Bindable var workspace: Workspace

    var body: some View {
        TabView(selection: $workspace.selectedTool) {
            ForEach(Tool.allCases) { (tool: Tool) in
                Tab(tool.title, systemImage: tool.icon, value: tool) {
                    view(for: tool)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private func view(for tool: Tool) -> some View {
        switch tool {
        case .viewer: ViewerView(model: workspace.viewer)
        case .assetGenerator: AssetGeneratorView(viewModel: workspace.assetGenerator)
        case .comparison: ComparisonView(viewModel: workspace.comparison)
        }
    }
}

#Preview {
    ImageToolMainView(workspace: Workspace())
}
