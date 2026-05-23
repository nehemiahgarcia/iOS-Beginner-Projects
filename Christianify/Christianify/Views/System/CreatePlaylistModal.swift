import SwiftData
import SwiftUI

struct CreatePlaylistModal: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var playlistName = ""
    @State private var selectedCover = "sparkles"

    private let covers = ["sparkles", "music.mic", "sunrise.fill", "moon.stars.fill", "heart.fill"]

    var body: some View {
        ZStack {
            SanctuaryBackground()

            VStack(alignment: .leading, spacing: 22) {
                SanctuaryScreenHeader(title: "Create Playlist", subtitle: "Offline vault")

                TextField("Playlist Name", text: $playlistName)
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .sanctuaryWordsAutocapitalization()
                    .padding(18)
                    .foregroundStyle(.white)
                    .glassCard(cornerRadius: 18)

                VStack(alignment: .leading, spacing: 12) {
                    Text("Pick Cover")
                        .sectionTitleStyle()

                    HStack {
                        ForEach(covers, id: \.self) { cover in
                            Button {
                                selectedCover = cover
                            } label: {
                                Image(systemName: cover)
                                    .font(.system(size: 20, weight: .bold))
                                    .frame(width: 48, height: 48)
                                    .foregroundStyle(selectedCover == cover ? .black : .white)
                                    .background(selectedCover == cover ? SanctuaryTheme.gold : Color.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Spacer()

                HStack(spacing: 12) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .foregroundStyle(.white)
                    .glassCard(cornerRadius: 16)

                    Button("Save") {
                        savePlaylist()
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .foregroundStyle(.black)
                    .background(SanctuaryTheme.gold, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .disabled(playlistName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .opacity(playlistName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
                }
            }
            .padding(20)
        }
    }

    private func savePlaylist() {
        let name = playlistName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }

        let playlist = Playlist(name: name, subtitle: "Created by Nehemiah", coverName: selectedCover)
        modelContext.insert(playlist)
        try? modelContext.save()
        dismiss()
    }
}
