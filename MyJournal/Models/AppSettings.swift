//
//  AppSettings.swift
//  MyJournal
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum PreferenceKey {
    static let journalLayout = "journalLayout"
    static let appAppearance = "appAppearance"
    static let journalTheme = "journalTheme"
    static let journalTextSize = "journalTextSize"
    static let showEntryPreviews = "showEntryPreviews"
    static let showFavoriteIndicators = "showFavoriteIndicators"
    static let hapticsEnabled = "hapticsEnabled"
    static let soundFeedbackEnabled = "soundFeedbackEnabled"
    static let saveSound = "saveSound"
    static let journalFontStyle = "journalFontStyle"
    static let defaultSort = "defaultSort"
    static let defaultCategory = "defaultCategory"
    static let showWordCount = "showWordCount"
    static let showCharacterCount = "showCharacterCount"
    static let writingAssistantEnabled = "writingAssistantEnabled"
}

enum JournalLayout: String, CaseIterable, Identifiable {
    case standard
    case compact
    case cards

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .standard:
            "Standard"
        case .compact:
            "Compact"
        case .cards:
            "Cards"
        }
    }

    var symbolName: String {
        switch self {
        case .standard:
            "list.bullet.rectangle"
        case .compact:
            "list.bullet"
        case .cards:
            "rectangle.grid.1x2"
        }
    }
}

enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system:
            "System"
        case .light:
            "Light"
        case .dark:
            "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system:
            nil
        case .light:
            .light
        case .dark:
            .dark
        }
    }
}

enum JournalTheme: String, CaseIterable, Identifiable {
    case blue
    case sage
    case indigo
    case plum
    case amber

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .blue:
            "System Blue"
        case .sage:
            "Sage"
        case .indigo:
            "Indigo"
        case .plum:
            "Plum"
        case .amber:
            "Warm Amber"
        }
    }

    var color: Color {
        switch self {
        case .blue:
            .blue
        case .sage:
            Color(red: 0.36, green: 0.54, blue: 0.43)
        case .indigo:
            .indigo
        case .plum:
            Color(red: 0.48, green: 0.28, blue: 0.56)
        case .amber:
            Color(red: 0.78, green: 0.48, blue: 0.16)
        }
    }
}

enum JournalTextSize: String, CaseIterable, Identifiable {
    case small
    case standard
    case large

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .small:
            "Small"
        case .standard:
            "Standard"
        case .large:
            "Large"
        }
    }

    var previewFont: Font {
        switch self {
        case .small:
            .caption
        case .standard:
            .subheadline
        case .large:
            .body
        }
    }

    var previewTextStyle: Font.TextStyle {
        switch self {
        case .small:
            .caption
        case .standard:
            .subheadline
        case .large:
            .body
        }
    }

    var editorTextStyle: Font.TextStyle {
        switch self {
        case .small:
            .callout
        case .standard:
            .body
        case .large:
            .title3
        }
    }

    var editorFont: Font {
        .system(editorTextStyle)
    }
}

enum JournalFontCategory: String, CaseIterable, Identifiable {
    case modern = "Modern"
    case classic = "Classic"
    case handwritten = "Handwritten"

    var id: String { rawValue }
}

enum JournalFontStyle: String, CaseIterable, Identifiable {
    case system
    case rounded
    case serif
    case monospaced
    case classic
    case typewriter
    case handwritten
    case cursive
    case elegantScript
    case casualScript

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system:
            "System"
        case .rounded:
            "Rounded"
        case .serif:
            "Serif"
        case .monospaced:
            "Monospaced"
        case .classic:
            "Classic"
        case .typewriter:
            "Typewriter"
        case .handwritten:
            "Handwritten"
        case .cursive:
            "Cursive"
        case .elegantScript:
            "Elegant Script"
        case .casualScript:
            "Casual Script"
        }
    }

    var category: JournalFontCategory {
        switch self {
        case .system, .rounded, .monospaced:
            .modern
        case .serif, .classic, .typewriter:
            .classic
        case .handwritten, .cursive, .elegantScript, .casualScript:
            .handwritten
        }
    }

    var nativeFontName: String? {
        switch self {
        case .system, .rounded, .serif, .monospaced:
            nil
        case .classic:
            "HoeflerText-Regular"
        case .typewriter:
            "AmericanTypewriter"
        case .handwritten:
            "Noteworthy-Light"
        case .cursive:
            "SnellRoundhand"
        case .elegantScript:
            "SnellRoundhand-Bold"
        case .casualScript:
            "MarkerFelt-Thin"
        }
    }

    var fallbackDesign: Font.Design {
        switch self {
        case .system:
            .default
        case .rounded, .handwritten, .casualScript:
            .rounded
        case .serif, .classic, .cursive, .elegantScript:
            .serif
        case .monospaced, .typewriter:
            .monospaced
        }
    }

    var resolvedFontName: String? {
        guard let nativeFontName else { return nil }
        #if canImport(UIKit)
        return UIFont(name: nativeFontName, size: 17) == nil ? nil : nativeFontName
        #else
        return nativeFontName
        #endif
    }

    var lineSpacingAdjustment: CGFloat {
        switch self {
        case .handwritten, .casualScript:
            1.5
        case .cursive, .elegantScript:
            2
        default:
            0
        }
    }

    func sizeAdjustment(for usage: JournalFontUsage) -> CGFloat {
        switch self {
        case .cursive, .elegantScript:
            switch usage {
            case .editor, .preview:
                2
            case .editorTitle, .rowTitle, .cardTitle:
                1
            }
        case .handwritten, .casualScript:
            switch usage {
            case .editor, .preview:
                1
            case .editorTitle, .rowTitle, .cardTitle:
                0
            }
        default:
            0
        }
    }
}

enum JournalVisualStyle {
    static let favoriteColor = Color(red: 0.84, green: 0.55, blue: 0.16)

    static func color(for category: String) -> Color {
        switch category {
        case JournalCategory.work.rawValue:
            return .indigo
        case JournalCategory.school.rawValue:
            return Color(red: 0.72, green: 0.43, blue: 0.12)
        default:
            return Color(red: 0.52, green: 0.30, blue: 0.58)
        }
    }

    static func symbolName(for category: String) -> String {
        switch category {
        case JournalCategory.work.rawValue:
            return "briefcase.fill"
        case JournalCategory.school.rawValue:
            return "graduationcap.fill"
        default:
            return "person.fill"
        }
    }

    static func displayDate(for date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        }

        if calendar.isDateInYesterday(date) {
            return "Yesterday"
        }

        return date.formatted(date: .abbreviated, time: .omitted)
    }

    static func journalFont(textSize: JournalTextSize, fontStyle: JournalFontStyle, usage: JournalFontUsage) -> Font {
        let pointSize = usage.pointSize(for: textSize) + fontStyle.sizeAdjustment(for: usage)

        if let fontName = fontStyle.resolvedFontName {
            return .custom(fontName, size: pointSize, relativeTo: usage.textStyle(for: textSize))
        }

        let baseFont = Font.system(usage.textStyle(for: textSize), design: fontStyle.fallbackDesign)
        if let weight = usage.systemWeight {
            return baseFont.weight(weight)
        }
        return baseFont
    }

    static func lineSpacing(textSize: JournalTextSize, fontStyle: JournalFontStyle, usage: JournalFontUsage) -> CGFloat {
        usage.baseLineSpacing(for: textSize) + fontStyle.lineSpacingAdjustment
    }
}

enum JournalFontUsage {
    case editorTitle
    case rowTitle
    case cardTitle
    case preview
    case editor

    var systemWeight: Font.Weight? {
        switch self {
        case .editorTitle, .rowTitle, .cardTitle:
            .semibold
        case .preview, .editor:
            nil
        }
    }

    func textStyle(for textSize: JournalTextSize) -> Font.TextStyle {
        switch self {
        case .editorTitle:
            .largeTitle
        case .rowTitle:
            .headline
        case .cardTitle:
            .title3
        case .preview:
            textSize.previewTextStyle
        case .editor:
            textSize.editorTextStyle
        }
    }

    func pointSize(for textSize: JournalTextSize) -> CGFloat {
        switch self {
        case .editorTitle:
            switch textSize {
            case .small:
                30
            case .standard:
                34
            case .large:
                38
            }
        case .rowTitle:
            switch textSize {
            case .small:
                16
            case .standard:
                17
            case .large:
                19
            }
        case .cardTitle:
            switch textSize {
            case .small:
                19
            case .standard:
                21
            case .large:
                23
            }
        case .preview:
            switch textSize {
            case .small:
                13
            case .standard:
                15
            case .large:
                17
            }
        case .editor:
            switch textSize {
            case .small:
                16
            case .standard:
                18
            case .large:
                22
            }
        }
    }

    func baseLineSpacing(for textSize: JournalTextSize) -> CGFloat {
        switch self {
        case .editorTitle, .rowTitle:
            1
        case .cardTitle:
            1.5
        case .preview:
            textSize == .large ? 3 : 2
        case .editor:
            textSize == .large ? 6 : 5
        }
    }
}

enum HapticFeedback {
    static func impact(enabled: Bool) {
        guard enabled else { return }
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }

    static func success(enabled: Bool) {
        guard enabled else { return }
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }
}

enum TextStatistics {
    static func wordCount(for text: String) -> Int {
        text.split { $0.isWhitespace || $0.isNewline }.count
    }

    static func characterCount(for text: String) -> Int {
        text.count
    }
}

enum PreferenceDefaults {
    static let journalLayout = JournalLayout.standard.rawValue
    static let appAppearance = AppAppearance.system.rawValue
    static let journalTheme = JournalTheme.blue.rawValue
    static let journalTextSize = JournalTextSize.standard.rawValue
    static let showEntryPreviews = true
    static let showFavoriteIndicators = true
    static let hapticsEnabled = true
    static let soundFeedbackEnabled = false
    static let saveSound = JournalSound.softChime.rawValue
    static let journalFontStyle = JournalFontStyle.system.rawValue
    static let defaultSort = JournalSortOrder.newest.rawValue
    static let defaultCategory = JournalCategory.personal.rawValue
    static let showWordCount = true
    static let showCharacterCount = false
    static let writingAssistantEnabled = true
}
