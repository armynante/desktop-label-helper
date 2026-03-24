import CoreGraphics
import Combine
import Foundation

struct DesktopLabelMapping: Codable, Hashable, Identifiable {
    let id: UUID
    var desktopIndex: Int
    var label: String

    init(id: UUID = UUID(), desktopIndex: Int, label: String) {
        self.id = id
        self.desktopIndex = desktopIndex
        self.label = label
    }
}

@MainActor
final class DesktopLabelSettingsStore: ObservableObject {
    @Published var mappings: [DesktopLabelMapping] {
        didSet { saveMappings() }
    }

    @Published var isBadgeVisible: Bool {
        didSet { userDefaults.set(isBadgeVisible, forKey: Keys.isBadgeVisible) }
    }

    private(set) var badgeOrigin: CGPoint? {
        didSet { saveBadgeOrigin() }
    }

    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.mappings = Self.loadMappings(from: userDefaults)
        self.isBadgeVisible = userDefaults.object(forKey: Keys.isBadgeVisible) as? Bool ?? true
        self.badgeOrigin = Self.loadBadgeOrigin(from: userDefaults)
    }

    var sortedMappings: [DesktopLabelMapping] {
        mappings.sorted {
            if $0.desktopIndex == $1.desktopIndex {
                return $0.label.localizedCaseInsensitiveCompare($1.label) == .orderedAscending
            }
            return $0.desktopIndex < $1.desktopIndex
        }
    }

    func mapping(withID id: UUID) -> DesktopLabelMapping? {
        mappings.first(where: { $0.id == id })
    }

    func updateDesktopIndex(id: UUID, desktopIndex: Int) {
        guard let index = mappings.firstIndex(where: { $0.id == id }) else { return }
        mappings[index].desktopIndex = max(1, desktopIndex)
    }

    func updateLabel(id: UUID, label: String) {
        guard let index = mappings.firstIndex(where: { $0.id == id }) else { return }
        mappings[index].label = label
    }

    func addMapping() {
        let nextIndex = nextUnusedDesktopIndex()
        mappings.append(DesktopLabelMapping(desktopIndex: nextIndex, label: "New Label"))
    }

    func removeMapping(id: UUID) {
        mappings.removeAll { $0.id == id }
    }

    func updateBadgeOrigin(_ origin: CGPoint) {
        badgeOrigin = origin
    }

    func badgeState(for desktopIndex: Int) -> BadgeState {
        if let mapping = sortedMappings.first(where: { $0.desktopIndex == desktopIndex }) {
            let trimmed = mapping.label.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                return .desktop(index: desktopIndex, label: trimmed, isFallback: false)
            }
        }

        return .desktop(index: desktopIndex, label: "Desktop", isFallback: true)
    }

    private func nextUnusedDesktopIndex() -> Int {
        let used = Set(mappings.map(\.desktopIndex))
        var candidate = 1
        while used.contains(candidate) {
            candidate += 1
        }
        return candidate
    }

    private func saveMappings() {
        if let data = try? JSONEncoder().encode(mappings) {
            userDefaults.set(data, forKey: Keys.mappings)
        }
    }

    private func saveBadgeOrigin() {
        guard let badgeOrigin else {
            userDefaults.removeObject(forKey: Keys.badgeOriginX)
            userDefaults.removeObject(forKey: Keys.badgeOriginY)
            return
        }

        userDefaults.set(badgeOrigin.x, forKey: Keys.badgeOriginX)
        userDefaults.set(badgeOrigin.y, forKey: Keys.badgeOriginY)
    }

    private static func loadMappings(from userDefaults: UserDefaults) -> [DesktopLabelMapping] {
        guard let data = userDefaults.data(forKey: Keys.mappings),
              let decoded = try? JSONDecoder().decode([DesktopLabelMapping].self, from: data),
              !decoded.isEmpty else {
            return defaultMappings
        }

        return decoded
    }

    private static func loadBadgeOrigin(from userDefaults: UserDefaults) -> CGPoint? {
        let x = userDefaults.object(forKey: Keys.badgeOriginX) as? Double
        let y = userDefaults.object(forKey: Keys.badgeOriginY) as? Double

        guard let x, let y else { return nil }
        return CGPoint(x: x, y: y)
    }

    private enum Keys {
        static let mappings = "desktopLabelMappings"
        static let isBadgeVisible = "desktopLabelIsBadgeVisible"
        static let badgeOriginX = "desktopLabelBadgeOriginX"
        static let badgeOriginY = "desktopLabelBadgeOriginY"
    }

    private static let defaultMappings: [DesktopLabelMapping] = [
        DesktopLabelMapping(desktopIndex: 1, label: "General"),
        DesktopLabelMapping(desktopIndex: 2, label: "Writing"),
        DesktopLabelMapping(desktopIndex: 3, label: "Music"),
        DesktopLabelMapping(desktopIndex: 4, label: "Business"),
    ]
}
