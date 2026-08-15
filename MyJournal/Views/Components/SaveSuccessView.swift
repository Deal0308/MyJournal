//
//  SaveSuccessView.swift
//  MyJournal
//

import SwiftUI

struct SaveSuccessView: View {
    let theme: JournalTheme
    let reduceMotion: Bool
    let isVisible: Bool

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(theme.color)
                .symbolEffect(.bounce, value: isVisible && !reduceMotion)

            Text("Entry Saved")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 0.6)
        }
        .shadow(color: Color.black.opacity(0.12), radius: 16, x: 0, y: 8)
        .scaleEffect(reduceMotion ? 1 : (isVisible ? 1 : 0.82))
        .opacity(isVisible ? 1 : 0)
        .accessibilityLabel("Entry saved")
        .allowsHitTesting(false)
    }
}

#Preview {
    SaveSuccessView(theme: .sage, reduceMotion: false, isVisible: true)
        .padding()
}
