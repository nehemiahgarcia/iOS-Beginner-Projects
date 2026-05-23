import Foundation

@MainActor
final class SeekViewModel: ObservableObject {
    @Published var query = ""
    @Published var response: SeekResponse?
    @Published var messages: [SeekMessage] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func seek(service: SeekService) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            response = try await service.seek(query: trimmed)
            messages.append(SeekMessage(role: .user, text: trimmed))
            if let response {
                messages.append(SeekMessage(role: .assistant, text: response.reflectionText))
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func continueConversation(_ text: String, service: SeekService) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        messages.append(SeekMessage(role: .user, text: trimmed))
        isLoading = true
        defer { isLoading = false }

        do {
            response = try await service.continueConversation(messages: messages)
            if let response {
                messages.append(SeekMessage(role: .assistant, text: response.encouragementText))
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

