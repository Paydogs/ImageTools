import ProjectDescription

let project = Project(
    name: "ImageTools",
    targets: [
        .target(
            name: "ImageTools",
            destinations: .macOS,
            product: .app,
            bundleId: "net.kishonti.ImageTools",
            deploymentTargets: .macOS("15.0"),
            infoPlist: .extendingDefault(
                with: [
                    "CFBundleName": "ImageTools",
                    "CFBundleDisplayName": "ImageTools",
                    "CFBundleIconName": "AppIcon",
                    "LSMinimumSystemVersion": "15.0",
                    "NSHumanReadableCopyright": "",
                    // Offers the app in Finder's "Open With", where it can be made the default.
                    // "Alternate" leaves the current default alone until the user picks this app.
                    "CFBundleDocumentTypes": [
                        [
                            "CFBundleTypeName": "Image",
                            "CFBundleTypeRole": "Viewer",
                            "LSHandlerRank": "Alternate",
                            "LSItemContentTypes": [
                                "public.png",
                                "public.jpeg",
                                "public.svg-image",
                                "com.adobe.pdf",
                            ],
                        ],
                    ],
                ]
            ),
            sources: ["Sources/**"],
            resources: ["Resources/**"],
            dependencies: [],
            settings: .settings(
                base: ["ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon"]
            )
        ),
    ]
)
