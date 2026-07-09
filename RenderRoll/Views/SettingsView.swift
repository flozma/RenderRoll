import SwiftUI

struct SettingsView: View {
    @AppStorage("icloudSyncEnabled") private var iCloudSyncEnabled = false

    var body: some View {
        Form {
            Section("Storage") {
                Toggle(isOn: $iCloudSyncEnabled) {
                    Label("iCloud / CloudKit sync", systemImage: "icloud")
                }

                Text("무료 모드에서는 필름 롤을 2개까지 보관할 수 있어요.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Roadmap") {
                Label("In-app subscription gate", systemImage: "creditcard")
                Label("CloudKit asset backup", systemImage: "externaldrive.badge.icloud")
            }
        }
        .navigationTitle("Settings")
        .scrollContentBackground(.hidden)
        .background(Color(red: 0.055, green: 0.052, blue: 0.047))
    }
}
