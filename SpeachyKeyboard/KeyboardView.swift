import SwiftUI

struct KeyboardView: View {
    @Bindable var state: KeyboardState

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                // Globus
                Button {
                    state.inputViewController?.advanceToNextInputMode()
                } label: {
                    Image(systemName: "globe")
                        .font(.title2)
                        .foregroundStyle(.primary)
                        .frame(width: 44, height: 44)
                }

                Spacer()

                Text("Aufnahme in Speachy App starten")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                // Einfügen-Button
                Button {
                    state.insertFromClipboard()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "doc.on.clipboard")
                        Text("Einfügen")
                            .font(.subheadline)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(height: 90)
            .background(Color(uiColor: .secondarySystemBackground))
        }
    }
}
