//
//  WritingAssistantView.swift
//  MyJournal
//
//  Presents the optional Apple Intelligence Writing Assistant sheet where
//  users choose a writing action, preview generated suggestions, and
//  explicitly Insert or Replace journal text.
//

import SwiftUI

struct WritingAssistantView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Binding var bodyText: String

    let titleText: String
    let theme: JournalTheme
    let textSize: JournalTextSize
    let fontStyle: JournalFontStyle
    let hapticsEnabled: Bool

    @State private var viewModel = WritingAssistantViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    actionSection
                    stateSection
                    footer
                }
                .padding(18)
            }
            .background {
                JournalBackgroundView(theme: theme)
            }
            .navigationTitle("Writing Assistant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .tint(theme.color)
            .onAppear {
                viewModel.refreshAvailability()
            }
            .onDisappear {
                viewModel.cancelGeneration()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Apple Intelligence", systemImage: "sparkles")
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.color)
                .textCase(.uppercase)

            Text("Preview suggestions before changing your journal.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private var actionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Choose an action")
                .font(.headline)

            VStack(spacing: 8) {
                ForEach(WritingAssistantAction.allCases) { action in
                    Button {
                        withOptionalAnimation {
                            viewModel.selectedAction = action
                            viewModel.resetSuggestion()
                        }
                    } label: {
                        actionRow(for: action)
                    }
                    .buttonStyle(.plain)
                    .disabled(action.requiresExistingText && bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityLabel(action.displayName)
                }
            }

            if viewModel.selectedAction == .start {
                TextField("What do you want to write about?", text: $viewModel.topic, axis: .vertical)
                    .textInputAutocapitalization(.sentences)
                    .lineLimit(1...3)
                    .padding(12)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(theme.color.opacity(0.13), lineWidth: 0.8)
                    }
                    .submitLabel(.done)
            }

            Button {
                viewModel.generate(title: titleText, body: bodyText)
            } label: {
                Label("Generate Suggestion", systemImage: "sparkles")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!canGenerate)
            .accessibilityLabel("Generate writing suggestion")
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground).opacity(0.82), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    @ViewBuilder
    private var stateSection: some View {
        switch viewModel.state {
        case .idle:
            EmptyView()
        case .generating:
            HStack(spacing: 12) {
                ProgressView()
                Text("Writing...")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(24)
            .accessibilityLabel("Writing suggestion is generating")
        case .suggestion(let suggestion):
            suggestionPreview(suggestion)
                .onAppear {
                    HapticFeedback.success(enabled: hapticsEnabled)
                }
        case .unavailable(let message):
            messageView(title: "Writing Assistant Unavailable", message: message, systemImage: "sparkles")
        case .error(let message):
            messageView(title: "Couldn't Generate Suggestion", message: message, systemImage: "exclamationmark.triangle")
        }
    }

    private var footer: some View {
        Text("Suggestions use Apple Intelligence when available. Your journal text changes only when you choose Insert or Replace.")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func actionRow(for action: WritingAssistantAction) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: action.symbolName)
                .font(.headline)
                .foregroundStyle(viewModel.selectedAction == action ? theme.color : .secondary)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 3) {
                Text(action.displayName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)

                Text(action.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            if viewModel.selectedAction == action {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(theme.color)
            }
        }
        .padding(11)
        .background(
            viewModel.selectedAction == action
                ? theme.color.opacity(0.10)
                : Color(.tertiarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
    }

    private func suggestionPreview(_ suggestion: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Suggested Revision")
                .font(.headline)

            Text(suggestion)
                .font(JournalVisualStyle.journalFont(textSize: textSize, fontStyle: fontStyle, usage: .editor))
                .lineSpacing(JournalVisualStyle.lineSpacing(textSize: textSize, fontStyle: fontStyle, usage: .editor))
                .foregroundStyle(.primary)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.tertiarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            HStack(spacing: 10) {
                Button {
                    insertSuggestion(suggestion)
                } label: {
                    Label("Insert", systemImage: "text.insert")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityLabel("Insert suggestion")

                Button(role: .destructive) {
                    replaceWithSuggestion(suggestion)
                } label: {
                    Label("Replace", systemImage: "arrow.triangle.2.circlepath")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .accessibilityLabel("Replace journal text with suggestion")
            }

            Button {
                viewModel.generate(title: titleText, body: bodyText)
            } label: {
                Label("Try Again", systemImage: "arrow.clockwise")
            }
            .disabled(viewModel.state.isGenerating)
            .accessibilityLabel("Try again")
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground).opacity(0.86), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.98)))
    }

    private func messageView(title: String, message: String, systemImage: String) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(theme.color)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground).opacity(0.86), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var canGenerate: Bool {
        guard viewModel.availability.isAvailable, !viewModel.state.isGenerating else { return false }
        if viewModel.selectedAction == .start {
            return !viewModel.topic.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        return !bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func insertSuggestion(_ suggestion: String) {
        let trimmedSuggestion = suggestion.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedBody = bodyText.trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmedBody.isEmpty {
            bodyText = trimmedSuggestion
        } else {
            bodyText = trimmedBody + "\n\n" + trimmedSuggestion
        }

        dismiss()
    }

    private func replaceWithSuggestion(_ suggestion: String) {
        bodyText = suggestion.trimmingCharacters(in: .whitespacesAndNewlines)
        dismiss()
    }

    private func withOptionalAnimation(_ updates: () -> Void) {
        if reduceMotion {
            updates()
        } else {
            withAnimation(.snappy, updates)
        }
    }
}

#Preview {
    WritingAssistantView(
        bodyText: .constant("Today was busier than I expected, but I got a lot accomplished."),
        titleText: "A productive day",
        theme: .blue,
        textSize: .standard,
        fontStyle: .serif,
        hapticsEnabled: false
    )
}
