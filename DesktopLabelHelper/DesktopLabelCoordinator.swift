import AppKit
import Combine
import SwiftUI

@MainActor
final class DesktopLabelCoordinator: ObservableObject {
    static let settingsWindowID = "desktop-label-settings"

    let settingsStore: DesktopLabelSettingsStore
    let badgeViewModel: BadgeViewModel

    private let spaceTracker: SpaceTracker
    private let badgeController: BadgeWindowController
    private var cancellables = Set<AnyCancellable>()
    private var screenObserver: NSObjectProtocol?

    init() {
        let settingsStore = DesktopLabelSettingsStore()
        self.settingsStore = settingsStore
        self.badgeViewModel = BadgeViewModel()
        self.spaceTracker = SpaceTracker(settingsStore: settingsStore)
        self.badgeController = BadgeWindowController(viewModel: badgeViewModel)

        badgeController.onWindowMoved = { [weak settingsStore] origin in
            settingsStore?.updateBadgeOrigin(origin)
        }

        spaceTracker.$badgeState
            .receive(on: RunLoop.main)
            .sink { [weak self] state in
                self?.badgeViewModel.state = state
            }
            .store(in: &cancellables)

        settingsStore.$mappings
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.spaceTracker.refresh()
            }
            .store(in: &cancellables)

        settingsStore.$isBadgeVisible
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] isVisible in
                self?.updateBadgeVisibility(isVisible)
            }
            .store(in: &cancellables)

        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.repositionBadge()
            }
        }

        spaceTracker.start()
        badgeViewModel.state = spaceTracker.badgeState
        updateBadgeVisibility(settingsStore.isBadgeVisible)
    }

    deinit {
        if let screenObserver {
            NotificationCenter.default.removeObserver(screenObserver)
        }
    }

    private func updateBadgeVisibility(_ isVisible: Bool) {
        guard isVisible else {
            badgeController.hide()
            return
        }

        repositionBadge()
        badgeController.show()
    }

    private func repositionBadge() {
        guard settingsStore.isBadgeVisible,
              let screen = NSScreen.screens.first else {
            return
        }

        badgeController.positionWindow(
            on: screen,
            storedOrigin: settingsStore.badgeOrigin
        )
    }
}
