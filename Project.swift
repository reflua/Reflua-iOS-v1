import ProjectDescription

let project = Project(
    name: "Reflua",
    organizationName: "Reflua",
    targets: [
        .target(
            name: "Reflua",
            destinations: .iOS,
            product: .app,
            bundleId: "com.reflua.ios",
            deploymentTargets: .iOS("17.0"),
            infoPlist: .extendingDefault(
                with: [
                    "CFBundleDisplayName": "Reflua",
                    "UILaunchScreen": [:],
                    "UIUserInterfaceStyle": "Light",
                    "UIAppFonts": [
                        "Pretendard-Regular.otf",
                        "Pretendard-Medium.otf",
                        "Pretendard-SemiBold.otf",
                        "Pretendard-Bold.otf",
                        "JetBrainsMono-Regular.ttf",
                    ],
                ]
            ),
            sources: ["Sources/**"],
            resources: ["Resources/**"],
            dependencies: [],
            settings: .settings(
                base: [
                    "SWIFT_VERSION": "6.0",
                    "ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS": "YES",
                    // 앱 아이콘과 강조 색상 에셋을 추가하면 아래 두 값을 제거한다.
                    "ASSETCATALOG_COMPILER_APPICON_NAME": "",
                    "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "",
                ],
                defaultSettings: .recommended
            )
        ),
    ]
)
