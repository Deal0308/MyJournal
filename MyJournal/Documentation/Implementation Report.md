# My Journal Implementation Report

## Project Overview

My Journal is a polished SwiftUI journal application for creating, reading, editing, deleting, searching, sorting, categorizing, favoriting, archiving, restoring, and permanently deleting journal entries. Journal entries persist locally with SwiftData. The final version preserves all assignment functionality while making the course rubric requirements explicit in the source code and documentation: SwiftData, `@Query`, `@AppStorage`, `VStack`, MVVM, documented Swift files, polished styling, and an optional Apple Intelligence Writing Assistant.

## Technologies Used

- Swift
- SwiftUI
- SwiftData
- Foundation Models for optional Apple Intelligence writing assistance
- Swift concurrency with `async/await`
- Observation with `@Observable` for ViewModels
- SF Symbols
- AVFoundation for optional bundled save-sound playback
- `@AppStorage` for lightweight application preferences
- Native iOS `NavigationStack`, `TabView`, `List`, `Form`, sheets, toolbars, search, menus, context menus, and swipe actions

## Project Architecture

The project uses a clear student-friendly MVVM structure without hiding required SwiftData concepts.

```text
MyJournal/
├── Models/
├── ViewModels/
├── Views/
│   └── Components/
└── Documentation/
```

### Models

- `Models/JournalEntry.swift` contains the `@Model final class JournalEntry` SwiftData model plus category and sort enums.
- `Models/AppSettings.swift` contains preference keys, layout/theme/appearance/text-size/font enums, default preference values, typography helpers, category visual helpers, date display helpers, text-stat helpers, and native haptic helpers.
- `Models/SoundManager.swift` contains `JournalSound` and a small AVFoundation-backed sound playback helper for bundled `.m4a` files.
- `Models/JournalWritingAssistant.swift` acts as a service-style model/helper for optional Foundation Models integration, availability checking, prompt construction, and response generation.

### ViewModels

- `ViewModels/JournalViewModel.swift` acts as the ViewModel for the main Journal screen. It manages search text, category filter state, favorites-only filter state, sort presentation, filtered entry logic, search matching, greeting text, empty-state decisions, and journal statistics.
- `ViewModels/WritingAssistantViewModel.swift` manages Writing Assistant presentation state, selected action, availability, loading state, suggestion state, error state, and generation cancellation.

### Views

- `Views/JournalHomeView.swift` contains the three-tab app shell.
- `Views/EntryListView.swift` displays active journal entries using `@Query`, search, filters, sort, swipe actions, context menus, selectable layouts, and the content-first Journal header.
- `Views/AddEntryView.swift` creates new entries in a writing-focused page-style editor and shows save-success feedback after a successful insert/save.
- `Views/EntryDetailView.swift` edits existing entries directly using the same writing-page visual language.
- `Views/WritingAssistantView.swift` presents the optional Apple Intelligence writing assistant sheet.
- `Views/ArchivedEntriesView.swift` displays archived entries and supports restore and permanent deletion.
- `Views/SettingsView.swift` contains the native SwiftUI Profile/Settings form using `@AppStorage` preferences.
- `Views/FontSelectionView.swift` provides the dedicated journal-font picker with live previews.
- Reusable components include `EntryRowView`, `JournalCardView`, `CategoryBadgeView`, `EmptyStateView`, `FilterChip`, `JournalStatView`, `JournalBackgroundView`, `CategoryPickerPill`, and `SaveSuccessView`.

`ContentView.swift` remains lightweight and displays `JournalHomeView`.

## MVVM Architecture

### Model

`JournalEntry` is the primary data model. It is a SwiftData model marked with `@Model` and stores title, body, date, category, favorite state, and archived state. Supporting enums and helpers define app behavior, preferences, typography, sound, and optional writing-assistant actions.

### View

SwiftUI views present the interface and keep important course concepts visible. `EntryListView` still contains the required SwiftData `@Query`, `List`, `NavigationLink`, `.searchable(text:)`, swipe actions, and `modelContext.delete(...)`. `AddEntryView` still contains `modelContext.insert(...)` and `modelContext.save()` for creating entries. `SettingsView` visibly uses `@AppStorage` for preferences.

### ViewModel

`JournalViewModel` contains presentation and business logic for the Journal screen. `WritingAssistantViewModel` contains presentation state for the optional Apple Intelligence sheet. SwiftData fetching was intentionally not moved into a ViewModel because the rubric and assignment require `@Query` and `modelContext` to remain easy to identify in the views.

## SwiftData Implementation

The app uses SwiftData only for journal-entry persistence.

- `@Model final class JournalEntry` defines the persistent journal entity.
- `JournalEntry` stores `title`, `body`, `date`, `category`, `isFavorite`, and `isArchived`.
- `MyJournalApp.swift` configures local persistence with `.modelContainer(for: JournalEntry.self)`.
- `EntryListView`, `ArchivedEntriesView`, `AddEntryView`, and `EntryDetailView` use `@Environment(\.modelContext)` where inserts or deletes are needed.
- Active and archived list screens use `@Query(sort: \JournalEntry.date, order: .reverse)` to read persisted data from SwiftData newest first.
- No Core Data, FileManager, JSON, UserDefaults, Realm, Firebase, CloudKit, or third-party database is used for journal entries.

## Apple Intelligence Writing Assistant

The app includes an optional Writing Assistant for Add Entry and Entry Detail. It uses Apple's native Foundation Models framework when available and gracefully falls back when Apple Intelligence is unavailable.

The feature supports these actions:

- Help Me Start
- Continue Writing
- Improve Writing
- Make More Reflective
- Fix Grammar
- Turn Notes Into Entry

The assistant never automatically changes journal text. Generated text appears in a preview first. The user must explicitly choose:

- Insert: appends the suggestion to the current body using sensible spacing.
- Replace: replaces the current body with the suggestion.
- Try Again: requests a new suggestion for the same action.
- Cancel/Done: dismisses without changing journal text.

## Foundation Models Implementation

`JournalWritingAssistant` uses availability-safe Foundation Models code:

- `#if canImport(FoundationModels)` protects compilation when the framework is unavailable.
- `#available(iOS 26.0, *)` protects runtime usage on older OS versions.
- `SystemLanguageModel.default` checks Apple Intelligence availability.
- `SystemLanguageModel.Availability` is mapped to user-friendly available/unavailable states.
- `LanguageModelSession(model:instructions:)` creates a short-lived session.
- `respond(to:)` generates one suggestion using `async/await`.

The service handles unavailable states such as device not eligible, Apple Intelligence not enabled, model not ready, and other unavailable conditions. If Apple Intelligence is unavailable, the normal journal editor remains fully functional.

## AI Architecture

The Writing Assistant flow is:

```text
AddEntryView / EntryDetailView
        ↓
WritingAssistantView
        ↓
WritingAssistantViewModel
        ↓
JournalWritingAssistant
        ↓
Foundation Models
        ↓
Apple Intelligence system language model
```

`AddEntryView` and `EntryDetailView` pass the current title/body into `WritingAssistantView`. `WritingAssistantViewModel` manages UI state and cancellation. `JournalWritingAssistant` performs availability checks, builds concise journaling prompts, limits context for long entries, creates a Foundation Models session, and returns suggested journal text.

## AI Prompting and Safety Behavior

The Foundation Models session instructions tell the assistant to:

- Help with personal journal writing.
- Preserve first-person perspective.
- Preserve meaning, tone, and voice.
- Avoid inventing names, events, facts, quotes, or major details.
- Keep suggestions concise.
- Avoid formal essay language.
- Return only suggested journal text.

The app does not persist prompts, conversations, AI metadata, or model history. Generated text becomes normal journal body text only if the user chooses Insert or Replace.

## AI Availability and Fallback

Settings includes an Enable Writing Assistant toggle. When disabled, the editor assistant buttons are hidden. When enabled, the assistant sheet checks Apple Intelligence availability and shows a friendly unavailable message if needed.

The project deployment target was not changed. Foundation Models usage is guarded for iOS 26 or later, so older supported OS versions continue to run the normal journal experience.

## Settings Persistence

Journal entries remain in SwiftData. Lightweight application preferences use `@AppStorage`, which is appropriate for UI and behavior preferences such as layout, theme, appearance, haptics, sound feedback, save sound, journal font, writing assistant enabled state, default sort, default category, text size, and preview visibility.

`@AppStorage` is not used as journal-entry persistence. It only stores user preferences. `SettingsView` includes a source comment explaining this distinction.

## CRUD Implementation

### Create

`AddEntryView` validates that title and body are not blank, creates a `JournalEntry`, inserts it with `modelContext.insert(entry)`, and explicitly calls `try modelContext.save()` before showing success feedback. Duplicate save taps are prevented with an `isSaving` state.

### Read

`EntryListView` and `ArchivedEntriesView` read entries through SwiftData `@Query`. The Journal tab shows active entries, and the Archived tab shows entries where `isArchived == true`.

### Update

`EntryDetailView` uses `@Bindable var entry: JournalEntry`, so edits are made directly to the existing SwiftData object. Title, body, category, favorite status, archive status, and explicitly accepted Writing Assistant suggestions can update the entry body.

### Delete

The Journal list supports `.onDelete`, destructive swipe actions, context-menu deletion, and confirmation dialogs. Archived entries can be permanently deleted. Delete paths call `modelContext.delete(entry)`.

## Entries Screen

The Journal tab is the screen that shows all active journal entries. It supports Standard, Compact, and Cards layouts. The Standard layout remains the default and uses a real SwiftUI `List`, preserving the assignment and rubric requirement.

## Search

The Journal and Archived screens use `.searchable(text:)`. The Journal screen binds search text to `JournalViewModel.searchText`, and `JournalViewModel` performs case-insensitive search against both `entry.title` and `entry.body`.

## Sorting

The baseline SwiftData query is newest-first:

```swift
@Query(sort: \JournalEntry.date, order: .reverse)
private var entries: [JournalEntry]
```

The ViewModel handles the presentation switch between Newest First and Oldest First while the required `@Query` sorting remains visible in `EntryListView`.

## Categories

Entries support the stored categories Work, Personal, and School. The `All` option is only used as a filter.

The Journal screen includes a horizontally scrolling chip row that acts as the category tab/filter section:

- All
- Work
- Personal
- School
- Favorites

`FilterChip` is documented as the component for this category tab/filter control.

## Profile / Settings Screen

`SettingsView` satisfies the Profile/Settings requirement and uses `@AppStorage` extensively. It includes far more than the required three settings.

Examples of `@AppStorage` settings include:

- Journal Layout
- App Appearance
- Accent Theme
- Journal Font
- Journal Text Size
- Default Sort
- Default Category
- Show Entry Previews
- Show Favorite Indicators
- Haptic Feedback
- Sound Feedback
- Save Sound
- Show Word Count
- Show Character Count
- Enable Writing Assistant

## Expanded Journal Typography

Settings includes a Journal Font preference that controls journal-writing typography only. The original persisted values remain stable: `system`, `rounded`, `serif`, and `monospaced`.

| Style | Native Implementation | Category | Fallback |
| --- | --- | --- | --- |
| System | SwiftUI system default design | Modern | System default |
| Rounded | SwiftUI rounded system design | Modern | Rounded system |
| Serif | SwiftUI serif system design | Classic | Serif system |
| Monospaced | SwiftUI monospaced system design | Modern | Monospaced system |
| Classic | `HoeflerText-Regular` | Classic | Serif system |
| Typewriter | `AmericanTypewriter` | Classic | Monospaced system |
| Handwritten | `Noteworthy-Light` | Handwritten | Rounded system |
| Cursive | `SnellRoundhand` | Handwritten | Serif system |
| Elegant Script | `SnellRoundhand-Bold` | Handwritten | Serif system |
| Casual Script | `MarkerFelt-Thin` | Handwritten | Rounded system |

`FontSelectionView` lets users preview and select journal typography. App chrome remains in the native system font.

## VStack Layout

The rubric requires `VStack` to organize sections. The app uses `VStack` meaningfully in multiple places:

- `EntryListView` uses `VStack` for the Journal header, title/subtitle block, and filter/control group.
- `EntryRowView` uses `VStack` to organize row title, preview, category badge, and date.
- `JournalCardView` uses `VStack` to organize card metadata, title, preview, and archived label.
- `AddEntryView` uses `VStack` to organize the title field, metadata controls, editor surface, writing statistics, validation, and assistant button.
- `EntryDetailView` uses `VStack` to organize the editable title, metadata controls, editor surface, writing statistics, and assistant button.
- `WritingAssistantView` uses `VStack` to organize assistant actions, topic entry, status, suggestion preview, and controls.
- `EmptyStateView` uses `VStack` to organize the symbol, title, message, and optional action button.

## Visual Styling

The app exceeds the visual styling requirement with:

- Accent theme colors
- Category-specific colors and SF Symbols
- Rounded entry rows, cards, pills, and editor surfaces
- Padding and spacing throughout the interface
- Theme-aware atmospheric background
- Light/Dark mode support through semantic colors
- Polished typography customization
- Save, favorite, archive, restore, filter, layout, empty-state, and card-press animations

## Navigation

The app uses native SwiftUI navigation. `JournalHomeView` contains a `TabView` with three tabs: Journal, Archived, and Settings. Each tab has its own `NavigationStack`. Entry rows and cards use `NavigationLink` to open `EntryDetailView`. `WritingAssistantView` uses a sheet with its own `NavigationStack`.

## Add Entry Writing Experience

`AddEntryView` is designed to feel like starting a fresh journal page.

- Large editorial title field using the selected Journal Font
- Adaptive category/date/favorite metadata controls
- Large page-like TextEditor surface
- Optional Writing Assistant button when enabled
- Selected Journal Font and Journal Text Size applied to body text
- Word/character stats below the editor
- Subtle validation helper
- Save-success overlay after successful persistence
- Duplicate-save protection with `isSaving`
- Haptic and optional sound feedback

## Detail Writing Experience

`EntryDetailView` visually matches Add Entry while editing an existing SwiftData object directly.

- Editable title using the selected Journal Font
- Adaptive metadata controls
- Editable TextEditor body
- Optional Writing Assistant button when enabled
- Selected Journal Font and Journal Text Size applied to body text
- Favorite animation/haptic
- Archive/delete toolbar actions

## Layout System

The app supports three journal layouts.

### Standard

Standard is the default layout and continues to use SwiftUI `List`, preserving the required list implementation.

### Compact

Compact also uses `List` but displays denser rows for scanning more entries at once.

### Cards

Cards uses a `ScrollView` with `LazyVStack` and `JournalCardView` for larger, more expressive entry previews.

## Source Code Documentation

Every Swift source file in the app target contains a brief header comment explaining what the file does. Larger files use `// MARK:` sections to organize properties, body, layout sections, helpers, and actions. Important course concepts also have short instructional comments, including:

- SwiftData `@Query` in `EntryListView`
- `modelContext.insert(...)` and `modelContext.save()` in `AddEntryView`
- `.modelContainer(for: JournalEntry.self)` in `MyJournalApp.swift`
- `@AppStorage` preferences in `SettingsView`
- MVVM responsibility in `JournalViewModel.swift`
- Foundation Models responsibility in `JournalWritingAssistant.swift`

## Files Created

- `MyJournal/Models/JournalWritingAssistant.swift`
- `MyJournal/ViewModels/JournalViewModel.swift`
- `MyJournal/ViewModels/WritingAssistantViewModel.swift`
- `MyJournal/Views/WritingAssistantView.swift`
- `MyJournal/Models/JournalEntry.swift`
- `MyJournal/Models/AppSettings.swift`
- `MyJournal/Models/SoundManager.swift`
- `MyJournal/Views/AddEntryView.swift`
- `MyJournal/Views/ArchivedEntriesView.swift`
- `MyJournal/Views/CategoryBadgeView.swift`
- `MyJournal/Views/EmptyStateView.swift`
- `MyJournal/Views/EntryDetailView.swift`
- `MyJournal/Views/EntryListView.swift`
- `MyJournal/Views/EntryRowView.swift`
- `MyJournal/Views/FontSelectionView.swift`
- `MyJournal/Views/JournalHomeView.swift`
- `MyJournal/Views/SettingsView.swift`
- `MyJournal/Views/Components/CategoryPickerPill.swift`
- `MyJournal/Views/Components/FilterChip.swift`
- `MyJournal/Views/Components/JournalBackgroundView.swift`
- `MyJournal/Views/Components/JournalCardView.swift`
- `MyJournal/Views/Components/JournalStatView.swift`
- `MyJournal/Views/Components/SaveSuccessView.swift`
- `MyJournal/Documentation/Implementation Report.md`

## Files Modified

This Apple Intelligence pass modified the following files:

- `MyJournal/Documentation/Implementation Report.md`
- `MyJournal/Models/AppSettings.swift`
- `MyJournal/Models/JournalWritingAssistant.swift`
- `MyJournal/ViewModels/WritingAssistantViewModel.swift`
- `MyJournal/Views/AddEntryView.swift`
- `MyJournal/Views/EntryDetailView.swift`
- `MyJournal/Views/SettingsView.swift`
- `MyJournal/Views/WritingAssistantView.swift`

## Key Swift Concepts Demonstrated

- `@Model`
- SwiftData local persistence
- `.modelContainer(for:)`
- `@Environment(\.modelContext)`
- `@Query`
- `List`
- `NavigationStack`
- `NavigationLink`
- `TabView`
- `VStack`
- `TextField`
- `TextEditor`
- `Picker`
- `.searchable(text:)`
- Sorting
- Filtering
- `modelContext.insert`
- `modelContext.save`
- `modelContext.delete`
- CRUD
- Swipe-to-delete
- Swipe actions
- Context menus
- `@AppStorage`
- `@FocusState`
- `@Observable`
- Foundation Models
- `SystemLanguageModel`
- `LanguageModelSession`
- Swift concurrency with `async/await`
- AVFoundation playback helper
- SwiftUI previews with in-memory SwiftData containers

## Assignment Requirements Checklist

| Requirement | Status |
| --- | --- |
| SwiftData model | Complete |
| modelContainer | Complete |
| modelContext | Complete |
| @Query | Complete |
| List | Complete |
| Create | Complete |
| Read | Complete |
| Update | Complete |
| Delete | Complete |
| Search | Complete |
| Title/body search | Complete |
| Newest-first sorting | Complete |
| Oldest sorting enhancement | Complete |
| NavigationStack | Complete |
| Categories | Complete |
| Category filtering | Complete |
| Favorite | Complete |
| Swipe actions | Complete |
| Archive | Complete |
| Archived entries | Complete |
| Restore | Complete |
| Professional UI | Complete |
| SwiftData-only persistence | Complete |
| Settings screen | Complete |
| Layout customization | Complete |
| Standard layout | Complete |
| Compact layout | Complete |
| Card layout | Complete |
| Theme selection | Complete |
| Light/Dark/System appearance | Complete |
| Persistent UI preferences | Complete |
| Animations | Complete |
| Reduce Motion support | Complete |
| Journal statistics | Complete |
| Haptic preference | Complete |
| Sound feedback preference | Complete |
| Save sound selection | Code complete; audio assets required |
| Journal Font preference | Complete |
| Expanded font collection | Complete |
| Native font fallbacks | Complete |
| Font preview selection screen | Complete |
| Default category | Complete |
| Entry preview preference | Complete |
| Favorite indicator preference | Complete |
| Writing statistics preferences | Complete |
| Enable Writing Assistant preference | Complete |
| Apple Intelligence Writing Assistant | Build complete; generation not verified |
| Reset preferences without deleting entries | Complete |
| Save-success overlay | Complete |
| Duplicate save protection | Complete |
| MVVM architecture | Complete |
| Source file comments | Complete |

## Final Course Rubric Checklist

| Requirement | Status |
| --- | --- |
| Screen showing all journal entries | Complete |
| Add entries | Complete |
| Edit entries | Complete |
| Delete entries | Complete |
| Search title/body | Complete |
| Sorting using @Query | Complete |
| Category filtering | Complete |
| Settings screen | Complete |
| At least 3 @AppStorage settings | Complete |
| SwiftData persistence | Complete |
| VStack layout | Complete |
| MVVM architecture | Complete |
| All Swift files documented | Complete |
| Colors / visual styling | Complete |
| Rounded corners | Complete |
| Padding / spacing | Complete |

## Build Verification

The project was built with Xcode's build system after the Apple Intelligence implementation. The build succeeded with no build errors, and `GetBuildLog` reported no warnings.

Live Xcode diagnostics were checked for the new and modified AI files:

- `Models/JournalWritingAssistant.swift`
- `ViewModels/WritingAssistantViewModel.swift`
- `Views/WritingAssistantView.swift`
- `Views/AddEntryView.swift`
- `Views/SettingsView.swift`

No live diagnostics were reported in those files before the final build.

## Apple Intelligence Verification

### Build Verified

The Foundation Models integration compiles successfully. `import FoundationModels` is wrapped with `#if canImport(FoundationModels)`, and runtime usage is guarded with `#available(iOS 26.0, *)`.

### Availability Verified

A code snippet checked `JournalWritingAssistant.availability` in the current environment and reported `available`.

### Generation Verified

Actual response generation was attempted with the Help Me Start prompt `Had a long but productive day at work.`, but the tool timed out before a response completed. Therefore, actual AI text generation is not claimed as verified.

## Verification Notes

The following were verified with build and code-level checks:

- Final Xcode build succeeded
- Warning log had no warnings
- SwiftData architecture remains unchanged
- `@Query(sort: \JournalEntry.date, order: .reverse)` remains visible in `EntryListView`
- Standard layout still uses a real SwiftUI `List`
- `.searchable(text:)` remains visible in `EntryListView`
- Title/body search logic exists in `JournalViewModel`
- `modelContext.insert(...)` remains visible in `AddEntryView`
- `modelContext.delete(...)` remains visible in list/detail/archive delete paths
- `@AppStorage` remains visible in Settings and preference-consuming views
- Writing Assistant setting compiles and controls editor button visibility
- Assistant suggestions require explicit Insert or Replace
- Every Swift file has a brief header comment

The following require live simulator/device review:

- Actual Apple Intelligence generation response
- Help Me Start, Continue Writing, Improve Writing, Reflective, Grammar, and Notes to Entry actions
- Insert appends without deleting existing writing
- Replace only changes body after explicit tap
- Try Again does not modify the journal text
- Cancel/Done changes nothing
- Disabled Writing Assistant setting hides editor controls
- Unavailable Apple Intelligence states in Settings and the assistant sheet
- Create/edit/delete flows after the assistant integration
- Settings preference persistence after relaunch
