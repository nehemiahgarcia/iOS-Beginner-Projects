import Foundation

protocol SeekService {
    func seek(query: String) async throws -> SeekResponse
    func continueConversation(messages: [SeekMessage]) async throws -> SeekResponse
}

final class MockSeekService: SeekService {
    private let bible = MockBibleService()

    func seek(query: String) async throws -> SeekResponse {
        if Self.containsSelfHarmLanguage(query) {
            return SeekResponse(
                query: query,
                verses: [],
                reflectionText: "I am really glad you named this. If you may hurt yourself or feel unsafe, contact local emergency services now, or reach out to a trusted person who can stay with you.",
                encouragementText: "You deserve immediate care and human support. This app can sit with you, but it cannot replace crisis help.",
                suggestedPrayer: "God, help me take the next safe step and reach someone who can help me right now.",
                isSafetyResponse: true
            )
        }

        let lower = query.lowercased()
        let references: [String]
        let reflection: String

        if lower.contains("lonely") || lower.contains("alone") || lower.contains("loneliness") {
            references = ["PSA.23.1", "ISA.41.1", "MAT.28.1"]
            reflection = "Here are passages that may speak to loneliness. You may want to sit with the image of being shepherded and accompanied."
        } else if lower.contains("strength") || lower.contains("tired") || lower.contains("weak") {
            references = ["ISA.41.1", "PHP.4.4", "PSA.23.3"]
            reflection = "Here are passages for strength without pressure. Receive them slowly, one breath at a time."
        } else {
            references = ["PHP.4.1", "PHP.4.2", "MAT.11.1"]
            reflection = "Here are passages that may speak to this feeling. Let the words be a companion, not a demand."
        }

        var verses: [BibleVerse] = []
        for reference in references {
            verses.append(try await bible.fetchVerse(bibleId: "mock-agape", verseId: reference))
        }

        return SeekResponse(
            query: query,
            verses: verses,
            reflectionText: reflection,
            encouragementText: "You do not have to rush toward feeling better. Begin with honesty, then take one faithful step.",
            suggestedPrayer: "Lord, meet me gently in this moment. Help me receive peace, wisdom, and enough courage for today."
        )
    }

    func continueConversation(messages: [SeekMessage]) async throws -> SeekResponse {
        let last = messages.last?.text ?? "I feel overwhelmed."
        return try await seek(query: last)
    }

    private static func containsSelfHarmLanguage(_ text: String) -> Bool {
        let lower = text.lowercased()
        return [
            "kill myself",
            "end my life",
            "suicide",
            "self harm",
            "hurt myself",
            "i do not want to live",
            "i don't want to live"
        ].contains { lower.contains($0) }
    }
}

