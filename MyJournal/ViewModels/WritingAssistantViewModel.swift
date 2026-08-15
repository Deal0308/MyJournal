//
//  WritingAssistantViewModel.swift
//  MyJournal
//
//  Manages presentation state for the optional Apple Intelligence Writing
//  Assistant, including selected action, loading, generated suggestions,
//  availability messaging, errors, and request cancellation.
//

import Foundation
import Observation

@MainActor
@Observable
final class WritingAssistantViewModel {
    // MARK: - State

    var selectedAction = WritingAssistantAction.start
    var topic = ""
    var state = AssistantState.idle
    var availability = JournalWritingAssistant.availability

    private var generationTask: Task<Void, Never>?

    // MARK: - Generation

    func refreshAvailability() {
        availability = JournalWritingAssistant.availability
        if case .unavailable(let message) = availability {
            state = .unavailable(message)
        }
    }

    func generate(title: String, body: String) {
        generationTask?.cancel()

        guard availability.isAvailable else {
            state = .unavailable(availability.message ?? "Apple Intelligence is unavailable.")
            return
        }

        state = .generating
        let request = WritingAssistantRequest(
            action: selectedAction,
            title: title,
            body: body,
            topic: topic
        )

        generationTask = Task {
            do {
                let suggestion = try await JournalWritingAssistant.generateSuggestion(for: request)
                guard !Task.isCancelled else { return }
                state = .suggestion(suggestion)
            } catch is CancellationError {
                state = .idle
            } catch {
                guard !Task.isCancelled else { return }
                state = .error(error.localizedDescription)
            }
        }
    }

    func cancelGeneration() {
        generationTask?.cancel()
        generationTask = nil
    }

    func resetSuggestion() {
        if availability.isAvailable {
            state = .idle
        }
    }
}

enum AssistantState: Equatable {
    case idle
    case generating
    case suggestion(String)
    case unavailable(String)
    case error(String)

    var isGenerating: Bool {
        if case .generating = self {
            return true
        }
        return false
    }
}
