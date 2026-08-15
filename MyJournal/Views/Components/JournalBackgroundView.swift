//
//  JournalBackgroundView.swift
//  MyJournal
//

import SwiftUI

struct JournalBackgroundView: View {
    let theme: JournalTheme

    @Environment(\.colorScheme) private var colorScheme

    private var primaryOpacity: Double {
        colorScheme == .dark ? 0.26 : 0.18
    }

    private var secondaryOpacity: Double {
        colorScheme == .dark ? 0.14 : 0.10
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color(.systemGroupedBackground)

            VStack(spacing: 0) {
                ZStack(alignment: .top) {
                    Ellipse()
                        .fill(theme.color.opacity(primaryOpacity))
                        .frame(width: 360, height: 230)
                        .blur(radius: 52)
                        .offset(x: -120, y: -92)

                    Ellipse()
                        .fill(theme.color.opacity(secondaryOpacity))
                        .frame(width: 250, height: 170)
                        .blur(radius: 58)
                        .offset(x: 130, y: -36)

                    LinearGradient(
                        colors: [
                            theme.color.opacity(secondaryOpacity),
                            Color.clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 330)
                }
                .frame(height: 340)
                .clipped()

                Color.clear
            }
            .allowsHitTesting(false)
        }
        .ignoresSafeArea()
    }
}

#Preview {
    JournalBackgroundView(theme: .sage)
}
