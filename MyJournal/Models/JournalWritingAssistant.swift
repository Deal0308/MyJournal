//
//  JournalWritingAssistant.swift
//  MyJournal
//
//  Provides optional Apple Intelligence writing assistance using Apple's
//  Foundation Models framework and handles model availability, prompt
//  generation, response generation, and graceful fallback errors.
//

import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

enum WritingAssistantAction: String, CaseIterable, Identifiable {
    case start
    case continueWriting
    case improve
    case reflective
    case grammar
    case notesToEntry

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .start:
            return "Help Me Start"
        case .continueWriting:
            return "Continue Writing"
        case .improve:
            return "Improve Writing"
        case .reflective:
            return "Make More Reflective"
        case .grammar:
            return "Fix Grammar"
        case .notesToEntry:
            return "Turn Notes Into Entry"
        }
    }

    var symbolName: String {
        switch self {
        case .start:
            return "sparkles"
        case .continueWriting:
            return "text.append"
        case .improve:
            return "wand.and.sparkles"
        case .reflective:
            return "lightbulb"
        case .grammar:
            return "checkmark.seal"
        case .notesToEntry:
            return "list.bullet.clipboard"
        }
    }

    var description: String {
        switch self {
        case .start:
            return "Create a short opening paragraph from a topic."
        case .continueWriting:
            return "Add one natural paragraph that continues your entry."
        case .improve:
            return "Improve clarity, grammar, and flow without changing meaning."
        case .reflective:
            return "Make the writing a little more thoughtful and reflective."
        case .grammar:
            return "Correct spelling, punctuation, and grammar."
        case .notesToEntry:
            return "Turn short notes or fragments into a journal paragraph."
        }
    }

    var requiresExistingText: Bool {
        self != .start
    }
}

enum WritingAssistantAvailability: Equatable {
    case available
    case unavailable(String)

    var isAvailable: Bool {
        self == .available
    }

    var message: String? {
        switch self {
        case .available:
            return nil
        case .unavailable(let message):
            return message
        }
    }
}

struct WritingAssistantRequest {
    let action: WritingAssistantAction
    let title: String
    let body: String
    let topic: String
}

enum JournalWritingAssistantError: LocalizedError {
    case unavailable(String)
    case emptyInput
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .unavailable(let message):
            return message
        case .emptyInput:
            return "Add a topic or journal text before asking for writing assistance."
        case .emptyResponse:
            return "Writing Assistant did not return a suggestion. Please try again."
        }
    }
}

enum JournalWritingAssistant {
    static var availability: WritingAssistantAvailability {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            return FoundationModelsJournalAssistant.availability
        }
        #endif

        return .unavailable("Writing Assistant requires iOS 26 or later with Apple Intelligence support.")
    }

    static func generateSuggestion(for request: WritingAssistantRequest) async throws -> String {
        guard availability.isAvailable else {
            throw JournalWritingAssistantError.unavailable(availability.message ?? "Apple Intelligence is unavailable.")
        }

        guard !request.action.requiresExistingText || !request.body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw JournalWritingAssistantError.emptyInput
        }

        guard request.action != .start || !request.topic.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw JournalWritingAssistantError.emptyInput
        }

        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            return try await FoundationModelsJournalAssistant.generateSuggestion(for: request)
        }
        #endif

        throw JournalWritingAssistantError.unavailable("Writing Assistant requires iOS 26 or later with Apple Intelligence support.")
    }

    static func limitedContext(from text: String, limit: Int = 3_500) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count > limit else { return trimmed }
        return String(trimmed.suffix(limit))
    }
}

#if canImport(FoundationModels)
@available(iOS 26.0, *)
private enum FoundationModelsJournalAssistant {
    static var availability: WritingAssistantAvailability {
        let model = SystemLanguageModel.default
        switch model.availability {
        case .available:
            return .available
        case .unavailable(.deviceNotEligible):
            return .unavailable("This device does not support Apple Intelligence. You can continue writing your journal normally.")
        case .unavailable(.appleIntelligenceNotEnabled):
            return .unavailable("Apple Intelligence is turned off. Enable it in Settings to use Writing Assistant.")
        case .unavailable(.modelNotReady):
            return .unavailable("Apple Intelligence is not ready yet. The model may still be downloading or preparing.")
        case .unavailable:
            return .unavailable("Apple Intelligence is currently unavailable. You can continue writing your journal normally.")
        }
    }

    static func generateSuggestion(for request: WritingAssistantRequest) async throws -> String {
        let model = SystemLanguageModel.default
        guard model.availability == .available else {
            throw JournalWritingAssistantError.unavailable(availability.message ?? "Apple Intelligence is unavailable.")
        }

        let session = LanguageModelSession(model: model, instructions: instructions)
        let response = try await session.respond(to: prompt(for: request))
        let suggestion = response.content.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !suggestion.isEmpty else {
            throw JournalWritingAssistantError.emptyResponse
        }

        return suggestion
    }

    private static let instructions = """
    You are a concise personal journal writing assistant. Help improve or continue the person's journal writing while preserving first-person perspective, meaning, tone, and voice. Do not invent names, events, facts, quotes, or major details. Keep suggestions short and natural. Avoid formal essay language. Return only suggested journal text with no explanation, headings, bullets, or commentary.
    """

    private static func prompt(for request: WritingAssistantRequest) -> String {
        let title = request.title.trimmingCharacters(in: .whitespacesAndNewlines)
        let body = JournalWritingAssistant.limitedContext(from: request.body)
        let topic = request.topic.trimmingCharacters(in: .whitespacesAndNewlines)

        switch request.action {
        case .start:
            return """
            Help me start a personal journal entry about: \(topic)

            Write 2 to 4 first-person sentences. Keep it natural, reflective, and specific only to the topic provided.
            """
        case .continueWriting:
            return """
            Continue this journal entry with approximately one natural paragraph. Preserve the writer's first-person voice and do not invent major new events.

            Title: \(title)
            Entry so far:
            \(body)
            """
        case .improve:
            return """
            Rewrite this journal entry for clarity, grammar, and flow. Preserve the meaning, first-person perspective, and casual voice. Keep the length similar.

            Title: \(title)
            Entry:
            \(body)
            """
        case .reflective:
            return """
            Make this journal entry slightly more thoughtful and reflective while preserving the facts, first-person perspective, and voice. Do not invent major details.

            Title: \(title)
            Entry:
            \(body)
            """
        case .grammar:
            return """
            Correct spelling, punctuation, and grammar in this journal entry. Preserve wording, tone, meaning, and first-person voice as much as possible.

            Entry:
            \(body)
            """
        case .notesToEntry:
            return """
            Turn these short notes or fragments into one natural first-person journal paragraph. Do not invent major facts beyond the notes.

            Notes:
            \(body)
            """
        }
    }
}
#endif
