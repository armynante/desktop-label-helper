import SwiftUI

@main
struct DesktopLabelHelperApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var coordinator = DesktopLabelCoordinator()

    var body: some Scene {
        MenuBarExtra {
            MenuBarContentView(coordinator: coordinator)
        } label: {
            Label("Desktop Label Helper", systemImage: "rectangle.on.rectangle")
        }
        .menuBarExtraStyle(.menu)

        Window("Desktop Label Settings", id: DesktopLabelCoordinator.settingsWindowID) {
            SettingsView(store: coordinator.settingsStore)
        }
        .windowResizability(.contentSize)
        .defaultSize(width: 520, height: 380)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}

private struct MenuBarContentView: View {
    @ObservedObject var coordinator: DesktopLabelCoordinator
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Group {
            Button("Open Settings") {
                openWindow(id: DesktopLabelCoordinator.settingsWindowID)
            }

            Toggle(
                "Show Badge",
                isOn: Binding(
                    get: { coordinator.settingsStore.isBadgeVisible },
                    set: { coordinator.settingsStore.isBadgeVisible = $0 }
                )
            )

            Divider()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
        }
    }
}
