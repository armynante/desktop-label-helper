import AppKit
import ApplicationServices
import Combine
import Foundation

@_silgen_name("CGSMainConnectionID")
private func CGSMainConnectionID() -> Int32

@_silgen_name("CGSCopyManagedDisplaySpaces")
private func CGSCopyManagedDisplaySpaces(_ cid: Int32) -> CFArray?

private enum CGSSpaceType: Int32 {
    case user = 0
    case fullscreen = 1
    case system = 2
}

enum BadgeState: Equatable {
    case loading
    case desktop(index: Int, label: String, isFallback: Bool)
    case status(title: String, subtitle: String?)
}

@MainActor
final class SpaceTracker: ObservableObject {
    @Published private(set) var badgeState: BadgeState = .loading

    private let settingsStore: DesktopLabelSettingsStore
    private var activeSpaceObserver: NSObjectProtocol?

    init(settingsStore: DesktopLabelSettingsStore) {
        self.settingsStore = settingsStore
    }

    func start() {
        refresh()

        activeSpaceObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.activeSpaceDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refresh()
            }
        }
    }

    deinit {
        if let activeSpaceObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(activeSpaceObserver)
        }
    }

    func refresh() {
        badgeState = makeBadgeState()
    }

    private func makeBadgeState() -> BadgeState {
        guard let currentSpace = primaryDisplaySpace() else {
            return .status(title: "Space", subtitle: "Unavailable")
        }

        switch currentSpace {
        case .desktop(let index):
            return settingsStore.badgeState(for: index)
        case .fullscreen:
            return .status(title: "Fullscreen", subtitle: "Primary display")
        case .system(let id):
            return .status(title: "Space \(id)", subtitle: "Primary display")
        }
    }

    private func primaryDisplaySpace() -> PrimaryDisplaySpace? {
        let connectionID = CGSMainConnectionID()
        guard connectionID > 0,
              let displaySpaces = CGSCopyManagedDisplaySpaces(connectionID) as? [[String: Any]],
              !displaySpaces.isEmpty else {
            return nil
        }

        let primaryDisplayID = Int(CGMainDisplayID())
        let primaryDisplayInfo = displaySpaces.first(where: { intValue($0["Display ID"]) == primaryDisplayID }) ?? displaySpaces.first

        guard let primaryDisplayInfo,
              let currentSpaceInfo = primaryDisplayInfo["Current Space"] as? [String: Any],
              let currentSpaceID = extractSpaceID(from: currentSpaceInfo) else {
            return nil
        }

        let spaces = primaryDisplayInfo["Spaces"] as? [[String: Any]] ?? []
        var userSpaceIDs: [Int] = []
        var currentType: CGSSpaceType = .system

        for space in spaces {
            guard let spaceID = extractSpaceID(from: space) else { continue }
            let type = extractSpaceType(from: space)

            if type == .user {
                userSpaceIDs.append(spaceID)
            }

            if spaceID == currentSpaceID {
                currentType = type
            }
        }

        switch currentType {
        case .user:
            guard let index = userSpaceIDs.firstIndex(of: currentSpaceID) else {
                return .system(id: currentSpaceID)
            }
            return .desktop(index: index + 1)
        case .fullscreen:
            return .fullscreen
        case .system:
            return .system(id: currentSpaceID)
        }
    }

    private func extractSpaceID(from value: [String: Any]) -> Int? {
        let id64 = intValue(value["id64"])
        if id64 > 0 {
            return id64
        }

        let id = intValue(value["id"])
        if id > 0 {
            return id
        }

        let managedSpaceID = intValue(value["ManagedSpaceID"])
        if managedSpaceID > 0 {
            return managedSpaceID
        }

        return nil
    }

    private func extractSpaceType(from value: [String: Any]) -> CGSSpaceType {
        CGSSpaceType(rawValue: Int32(intValue(value["type"]))) ?? .user
    }

    private func intValue(_ value: Any?) -> Int {
        switch value {
        case let number as NSNumber:
            return number.intValue
        case let value as Int:
            return value
        case let value as Int32:
            return Int(value)
        case let value as Int64:
            return Int(value)
        default:
            return 0
        }
    }

    private enum PrimaryDisplaySpace {
        case desktop(index: Int)
        case fullscreen
        case system(id: Int)
    }
}
