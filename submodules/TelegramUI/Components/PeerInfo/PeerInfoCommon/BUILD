load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "LocalProfileVisuals",
    module_name = "LocalProfileVisuals",
    srcs = glob(["Sources/Extreme*.swift"], exclude = ["Sources/ExtremeProfileShelf.swift"]),
    copts = ["-warnings-as-errors"],
    deps = [
        "//submodules/AccountContext",
        "//submodules/ComponentFlow",
        "//submodules/Components/ComponentDisplayAdapters",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/TelegramCore",
        "//submodules/TelegramPresentationData",
        "//submodules/TelegramUI/Components/Gifts/GiftItemComponent",
        "//submodules/TelegramUI/Components/PeerInfo/PeerInfoRatingComponent",
        "//submodules/TelegramUI/Components/Settings/CollectibleItemInfoScreen",
        "//submodules/Display",
    ],
    visibility = ["//visibility:public"],
)

swift_library(
    name = "PeerInfoCommon",
    module_name = "PeerInfoCommon",
    srcs = glob(["Sources/**/*.swift"], exclude = ["Sources/Extreme*.swift"]) + ["Sources/ExtremeProfileShelf.swift"],
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        ":LocalProfileVisuals",
        "//submodules/AccountContext",
        "//submodules/AnimatedStickerNode",
        "//submodules/AppBundle",
        "//submodules/AsyncDisplayKit",
        "//submodules/AvatarNode",
        "//submodules/ChatListUI",
        "//submodules/ComponentFlow",
        "//submodules/Components/ComponentDisplayAdapters",
        "//submodules/TelegramUI/Components/Gifts/GiftItemComponent",
        "//submodules/TelegramUI/Components/PeerInfo/PeerInfoRatingComponent",
        "//submodules/ConfettiEffect",
        "//submodules/ContextUI",
        "//submodules/Display",
        "//submodules/InviteLinksUI",
        "//submodules/PresentationDataUtils",
        "//submodules/TelegramUI/Components/SendInviteLinkScreen",
        "//submodules/SSignalKit/SwiftSignalKit",
        "//submodules/TelegramAnimatedStickerNode",
        "//submodules/TelegramCore",
        "//submodules/TelegramPresentationData",
        "//submodules/TelegramStringFormatting",
        "//submodules/UndoUI",
    ],
    visibility = [
        "//visibility:public",
    ],
)
