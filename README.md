# 📖 My Journal

**My Journal** is a modern iOS journaling application built entirely with **SwiftUI and SwiftData**. It provides a clean, customizable writing experience for creating, organizing, searching, editing, favoriting, and archiving personal journal entries.

The project was designed around native Apple frameworks and demonstrates a complete local persistence workflow using SwiftData while providing a polished, production-style SwiftUI interface.

---

## ✨ Features

### 📝 Journal Entries

* Create new journal entries
* View saved entries
* Edit existing entries
* Delete entries
* Automatic local persistence with SwiftData
* Entry title and body
* Date tracking
* Writing-focused editor
* Word count
* Character count
* Save confirmation animation
* Optional save haptics
* Optional save sound effects

---

## 🔍 Search & Organization

Journal entries can be searched directly from the main Journal screen.

Search matches both:

* Entry titles
* Entry body text

Entries can also be filtered by category:

* All
* 💼 Work
* 👤 Personal
* 🎓 School
* ⭐ Favorites

---

## ↕️ Sorting

Entries support multiple sorting options:

* Newest First
* Oldest First

The preferred default sort order can also be saved in Settings.

---

## ⭐ Favorites

Entries can be marked as favorites from several locations throughout the app.

Favorite functionality includes:

* Favorite during entry creation
* Favorite from the entry editor
* Swipe actions
* Context menus
* Favorite-only filtering
* Animated favorite indicator

Favorite status is persisted directly on the SwiftData journal entry.

---

## 📦 Archive

My Journal includes a complete archive system.

Users can:

* Archive active entries
* View archived entries in a dedicated tab
* Restore archived entries
* Permanently delete archived entries

Archiving does not delete the journal entry from SwiftData.

---

## 🎨 Customizable Interface

My Journal includes several persistent appearance preferences.

### Journal Layouts

Choose between three entry layouts:

**Standard**

The default layout using a native SwiftUI `List` with detailed entry previews.

**Compact**

A denser `List` designed for quickly scanning more journal entries.

**Cards**

A larger card-based presentation using `ScrollView` and `LazyVStack`.

---

## 🌈 Accent Themes

The app includes several visual themes:

* System Blue
* Sage
* Indigo
* Plum
* Warm Amber

The selected theme affects accent colors, controls, category presentation, and the subtle atmospheric background.

The interface intentionally avoids overwhelming full-screen gradients. Theme colors are used as restrained visual accents while journal content remains the primary focus.

---

## ☀️ Appearance

My Journal supports:

* System
* Light
* Dark

Appearance preferences persist between launches.

---

## ✍️ Journal Fonts

Journal writing can be personalized with multiple typography styles.

### Modern

* System
* Rounded
* Monospaced

### Classic

* Serif
* Classic
* Typewriter

### Handwritten

* Handwritten
* Cursive
* Elegant Script
* Casual Script

Native iOS fonts are used where possible, including:

* Hoefler Text
* American Typewriter
* Noteworthy
* Snell Roundhand
* Marker Felt

Custom font selections affect journal content while the application's navigation and controls retain Apple's system typography.

Font fallbacks are included if a native font cannot be resolved.

---

## 🔤 Journal Text Size

Users can choose between:

* Small
* Standard
* Large

Text size works together with the selected Journal Font.

The typography system maintains different sizing for:

* Entry titles
* Editor text
* Entry previews
* Journal cards

---

## 🔔 Save Feedback

Saving a new journal entry provides a short confirmation experience.

The save sequence includes:

1. Entry validation
2. SwiftData insertion
3. SwiftData save
4. Optional success haptic
5. Optional save sound
6. Animated checkmark confirmation
7. Automatic return to the Journal

Duplicate save taps are prevented while the save operation is running.

---

## 🔊 Sound Feedback

My Journal supports optional save sounds using **AVFoundation**.

Available sound styles:

* Soft Chime
* Page
* Minimal

Sound feedback and haptic feedback can be enabled or disabled independently.

> **Note:** The `.m4a` sound files must be included in the application target for sound playback.

Expected files:

```text
soft-chime.m4a
page.m4a
minimal.m4a
```

---

## ⚙️ Settings

The Settings tab provides centralized customization.

### Appearance

* Journal Layout
* App Appearance
* Accent Theme
* Journal Font
* Journal Text Size

### Journal

* Default Sort
* Default Category
* Show Entry Previews
* Show Favorite Indicators

### Writing

* Show Word Count
* Show Character Count

### Feedback

* Haptic Feedback
* Sound Feedback
* Save Sound
* Preview Sound

Preferences are persisted using `@AppStorage`.

Journal entries themselves are **not** stored using `@AppStorage`.

---

## 💾 SwiftData

Journal entries are stored locally using Apple's **SwiftData** framework.

The primary model is:

```swift
@Model
final class JournalEntry {
    var title: String
    var body: String
    var date: Date
    var category: JournalCategory
    var isFavorite: Bool
    var isArchived: Bool
}
```

The application demonstrates:

```swift
@Model
@Query
@Environment(\.modelContext)
.modelContainer(for:)
modelContext.insert(...)
modelContext.save()
modelContext.delete(...)
```

No Core Data, FileManager, JSON database, Firebase, CloudKit, Realm, or third-party database is used for journal-entry persistence.

---

## 🗂️ Project Structure

```text
MyJournal/
│
├── Models/
│   ├── JournalEntry.swift
│   ├── AppSettings.swift
│   └── SoundManager.swift
│
├── Views/
│   ├── JournalHomeView.swift
│   ├── EntryListView.swift
│   ├── AddEntryView.swift
│   ├── EntryDetailView.swift
│   ├── ArchivedEntriesView.swift
│   ├── EntryRowView.swift
│   ├── CategoryBadgeView.swift
│   ├── EmptyStateView.swift
│   ├── FontSelectionView.swift
│   ├── SettingsView.swift
│   │
│   └── Components/
│       ├── CategoryPickerPill.swift
│       ├── FilterChip.swift
│       ├── JournalBackgroundView.swift
│       ├── JournalCardView.swift
│       ├── JournalStatView.swift
│       └── SaveSuccessView.swift
│
├── Documentation/
│   └── Implementation Report.md
│
├── ContentView.swift
└── MyJournalApp.swift
```

---

## 🧭 Navigation

The application uses `NavigationStack` and a three-tab `TabView`.

### Journal

Displays active journal entries.

### Archived

Displays archived entries with restore and permanent-delete functionality.

### Settings

Controls appearance, typography, journal behavior, and feedback preferences.

`NavigationLink` is used to navigate from journal entries to the entry editor.

---

## 🎬 Animations

My Journal uses restrained SwiftUI animations throughout the interface.

Animations include:

* Save-success checkmark
* Favorite symbol transitions
* Archive and restore transitions
* Category filter transitions
* Layout changes
* Empty-state transitions
* Card press feedback

The app respects the user's **Reduce Motion** accessibility preference.

---

## ♿ Accessibility

Accessibility considerations include:

* Dynamic Type support
* Reduce Motion support
* Semantic system colors
* Light and Dark Mode
* Accessibility labels for icon controls
* Text and symbols in addition to category colors
* Native SwiftUI controls
* Font fallbacks
* Adaptive layouts for larger text sizes
* Independent sound and haptic preferences

---

## 🛠️ Technologies

* Swift
* SwiftUI
* SwiftData
* AVFoundation
* SF Symbols
* `@AppStorage`
* `@FocusState`
* Xcode

---

## 📱 Requirements

* iOS 17.0+
* Xcode 15.0+
* SwiftData-compatible deployment target

A newer version of Xcode/iOS may be required depending on the SwiftUI APIs used by the current project.

---

## 🚀 Running the Project

1. Clone the repository.
2. Open the project in Xcode.
3. Select the **MyJournal** application target.
4. Select an iPhone simulator or connected device.
5. Build and run with `⌘R`.

If using sound feedback, verify that:

```text
soft-chime.m4a
page.m4a
minimal.m4a
```

are included in the application's target membership.

---

## 🧪 Core Concepts Demonstrated

This project demonstrates practical usage of:

* SwiftData models
* Local persistence
* CRUD operations
* SwiftUI `List`
* `@Query`
* `NavigationStack`
* `NavigationLink`
* Search
* Sorting
* Filtering
* Swipe actions
* Context menus
* Forms
* Sheets
* `@AppStorage`
* `@FocusState`
* Dynamic layouts
* Reusable SwiftUI components
* Native typography
* AVFoundation audio
* Haptic feedback
* Accessibility-aware animations

---

## 📚 CRUD Support

| Operation  | Implementation                               |
| ---------- | -------------------------------------------- |
| **Create** | Create and insert new `JournalEntry` objects |
| **Read**   | Fetch entries using SwiftData `@Query`       |
| **Update** | Edit existing entries through `@Bindable`    |
| **Delete** | Delete entries using `modelContext.delete()` |

---

## 🔐 Data & Privacy

Journal entries are stored locally using SwiftData.

The application does not require:

* User accounts
* Login credentials
* Firebase
* Cloud database storage
* Analytics services
* Third-party tracking

Application preferences are stored separately using `@AppStorage`.

---

## 📸 Screenshots

Add screenshots here after uploading them to the repository.

```markdown
![Journal](Screenshots/journal.png)
![New Entry](Screenshots/new-entry.png)
![Font Selection](Screenshots/fonts.png)
![Settings](Screenshots/settings.png)
```

A recommended repository structure is:

```text
Screenshots/
├── journal.png
├── new-entry.png
├── fonts.png
└── settings.png
```

---

## 👨‍💻 Author

**Michael Deal**

Built as an iOS development project using SwiftUI and SwiftData.

---

## 📄 License

This project is intended for educational and portfolio use.
