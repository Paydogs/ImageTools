import Observation

/// What the asset generator tab remembers: its images, the one selected, and the platforms to export.
@MainActor
@Observable
final class AssetGeneratorViewModel {
    let images = DropModel()
    var selectedID: DroppedImage.ID?
    var enabledPlatforms: Set<String> = ["iOS", "macOS", "Android"]
}
