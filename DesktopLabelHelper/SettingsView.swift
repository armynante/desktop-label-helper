import SwiftUI

private enum SettingsTokens {
    static let windowPadding: CGFloat = 24
    static let sectionSpacing: CGFloat = 20
    static let rowSpacing: CGFloat = 12
    static let rowPadding: CGFloat = 12
    static let cornerRadius: CGFloat = 14
}

struct SettingsView: View {
    @ObservedObject var store: DesktopLabelSettingsStore

    var body: some View {
        VStack(alignment: .leading, spacing: SettingsTokens.sectionSpacing) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Desktop Labels")
                    .font(.title2.weight(.semibold))
                Text("Choose the label shown next to each desktop number on the floating badge.")
                    .foregroundStyle(.secondary)
            }

            ScrollView {
                VStack(alignment: .leading, spacing: SettingsTokens.rowSpacing) {
                    ForEach(store.sortedMappings) { mapping in
                        DesktopLabelRow(
                            mapping: mapping,
                            onDesktopIndexChanged: { store.updateDesktopIndex(id: mapping.id, desktopIndex: $0) },
                            onLabelChanged: { store.updateLabel(id: mapping.id, label: $0) },
                            onRemove: { store.removeMapping(id: mapping.id) }
                        )
                    }
                }
            }

            HStack {
                Button("Add Mapping") {
                    store.addMapping()
                }

                Spacer()

                Text("Each desktop number should stay unique.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(SettingsTokens.windowPadding)
        .frame(width: 520, height: 380)
        .background(Color(nsColor: .windowBackgroundColor))
    }
}

private struct DesktopLabelRow: View {
    let mapping: DesktopLabelMapping
    let onDesktopIndexChanged: (Int) -> Void
    let onLabelChanged: (String) -> Void
    let onRemove: () -> Void

    init(
        mapping: DesktopLabelMapping,
        onDesktopIndexChanged: @escaping (Int) -> Void,
        onLabelChanged: @escaping (String) -> Void,
        onRemove: @escaping () -> Void
    ) {
        self.mapping = mapping
        self.onDesktopIndexChanged = onDesktopIndexChanged
        self.onLabelChanged = onLabelChanged
        self.onRemove = onRemove
    }

    var body: some View {
        HStack(spacing: SettingsTokens.rowSpacing) {
            Stepper(
                value: Binding(
                    get: { mapping.desktopIndex },
                    set: { onDesktopIndexChanged($0) }
                ),
                in: 1...99
            ) {
                HStack(spacing: 6) {
                    Text("Desktop")
                    Text("\(mapping.desktopIndex)")
                        .monospacedDigit()
                        .fontWeight(.semibold)
                }
                .frame(width: 108, alignment: .leading)
            }
            .fixedSize(horizontal: true, vertical: false)

            TextField("Label", text: Binding(
                get: { mapping.label },
                set: { onLabelChanged($0) }
            ))
            .textFieldStyle(.roundedBorder)

            Button(role: .destructive, action: onRemove) {
                Image(systemName: "trash")
            }
            .buttonStyle(.borderless)
            .help("Remove this mapping")
        }
        .padding(SettingsTokens.rowPadding)
        .background(
            RoundedRectangle(cornerRadius: SettingsTokens.cornerRadius, style: .continuous)
                .fill(Color(nsColor: .controlBackgroundColor))
        )
    }
}
