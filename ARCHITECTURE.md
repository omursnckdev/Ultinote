# 🏗️ LeafNotes Architecture

This document explains the architecture and design decisions behind LeafNotes.

## 📐 Architecture Overview

LeafNotes follows a **MVVM (Model-View-ViewModel)** architecture with **Firebase as Backend-as-a-Service**.

```
┌─────────────────────────────────────────────────────────┐
│                         View Layer                       │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌─────────┐ │
│  │   iOS    │  │  macOS   │  │ watchOS  │  │ Widgets │ │
│  └──────────┘  └──────────┘  └──────────┘  └─────────┘ │
└─────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────┐
│                    ViewModel Layer                       │
│  ┌──────────────────────────────────────────────────┐  │
│  │            NotesViewModel                        │  │
│  │  • Selected note state                           │  │
│  │  • Editing state                                 │  │
│  │  • Search query                                  │  │
│  └──────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────┐
│                     Service Layer                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │ AuthService  │  │NotesService  │  │FirebaseService│ │
│  │              │  │              │  │              │  │
│  │• Sign In/Up  │  │• CRUD Ops    │  │• DB Config   │  │
│  │• Sign Out    │  │• Real-time   │  │• References  │  │
│  │• Profile     │  │• Sharing     │  │              │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────┐
│                      Model Layer                         │
│  ┌──────────────┐  ┌──────────────┐                    │
│  │     Note     │  │ UserProfile  │                    │
│  │              │  │              │                    │
│  │• Identifiable│  │• Identifiable│                    │
│  │• Codable     │  │• Codable     │                    │
│  │• Equatable   │  │              │                    │
│  └──────────────┘  └──────────────┘                    │
└─────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────┐
│                  Firebase Backend                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │    Auth      │  │  Firestore   │  │   Storage    │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
└─────────────────────────────────────────────────────────┘
```

## 🧩 Component Breakdown

### 1. Models

**Location**: `LeafNotes/Shared/Models/`

#### Note.swift
```swift
struct Note: Identifiable, Codable, Equatable {
    @DocumentID var id: String?
    var title: String
    var content: String
    var ownerId: String
    var sharedWith: [String]
    var timestamp: Date
    var isPinned: Bool
    var tags: [String]
}
```

**Design Decisions**:
- Uses `@DocumentID` for automatic Firestore ID binding
- Implements `Codable` for JSON serialization
- Implements `Equatable` for SwiftUI diffing
- Includes computed properties (`snippet`, `isShared`)

#### UserProfile.swift
```swift
struct UserProfile: Identifiable, Codable {
    @DocumentID var id: String?
    var email: String
    var displayName: String
    var photoURL: String?
    var createdAt: Date
}
```

### 2. Services

**Location**: `LeafNotes/Shared/Services/`

#### FirebaseService.swift
- **Singleton pattern** (`shared` instance)
- Configures Firebase on first access
- Provides database references
- Enables offline persistence

```swift
class FirebaseService {
    static let shared = FirebaseService()

    func notesCollection(for userId: String) -> CollectionReference
    func userDocument(for userId: String) -> DocumentReference
}
```

#### AuthService.swift
- **ObservableObject** for reactive UI updates
- Manages authentication state
- Handles Sign in with Apple
- Auto-syncs user profile to Firestore

```swift
@MainActor
class AuthService: ObservableObject {
    @Published var currentUser: User?
    @Published var userProfile: UserProfile?
    @Published var isAuthenticated = false

    func signIn(email: String, password: String) async throws
    func signUp(email: String, password: String, displayName: String) async throws
    func signInWithApple(credential: ASAuthorizationAppleIDCredential) async throws
    func signOut() throws
}
```

**Design Decisions**:
- Uses `@MainActor` to ensure UI updates on main thread
- Async/await for modern concurrency
- Custom `AuthError` enum for better error handling

#### NotesService.swift
- **ObservableObject** for reactive note lists
- Real-time Firestore listeners
- CRUD operations
- Sharing functionality
- App Groups integration for widgets

```swift
@MainActor
class NotesService: ObservableObject {
    @Published var notes: [Note] = []
    @Published var sharedNotes: [Note] = []

    func startListening(userId: String)
    func createNote(_ note: Note) async throws
    func updateNote(_ note: Note) async throws
    func deleteNote(_ note: Note) async throws
    func shareNote(_ note: Note, withUserId: String) async throws
}
```

**Design Decisions**:
- Separate `notes` and `sharedNotes` arrays for clarity
- Uses Firestore snapshot listeners for real-time updates
- Automatically saves to App Groups for widget access

### 3. ViewModels

**Location**: `LeafNotes/Shared/ViewModels/`

#### NotesViewModel.swift
- **ObservableObject** for UI state
- Manages selected note
- Handles search filtering
- Coordinates with NotesService

```swift
@MainActor
class NotesViewModel: ObservableObject {
    @Published var selectedNote: Note?
    @Published var isEditing = false
    @Published var searchQuery = ""

    var filteredNotes: [Note] { ... }

    func createNewNote()
    func saveNote(_ note: Note) async
    func deleteNote(_ note: Note) async
}
```

**Design Decisions**:
- Thin viewmodels (business logic in services)
- Computed properties for derived state
- Async operations delegated to services

### 4. Views

**Platform-Specific Locations**:
- iOS: `LeafNotes/iOS/Views/`
- macOS: `LeafNotes/macOS/Views/`
- watchOS: `LeafNotes/watchOS/Views/`

#### View Hierarchy (iOS)

```
LeafNotesApp
  └── ContentView
        ├── (if authenticated) MainTabView
        │     ├── NotesListView
        │     │     ├── SearchBar
        │     │     ├── NoteCard (list)
        │     │     └── NoteEditorView (sheet)
        │     ├── SharedNotesView
        │     │     └── SharedNoteCard (list)
        │     └── SettingsView
        │           ├── ProfileCard
        │           └── ThemePreviewView
        └── (if not authenticated) AuthenticationView
                └── CustomTextField
```

**Design Decisions**:
- **Composition over inheritance**: Small, focused views
- **Namespace pollution**: Use of `@Namespace` for `matchedGeometryEffect`
- **Environment objects**: Pass services down the hierarchy
- **Sheet modals**: For full-screen editing experience

### 5. Theme

**Location**: `LeafNotes/Shared/Theme/LeafTheme.swift`

```swift
struct LeafTheme {
    static let cream = Color(hex: "FEFAE0")
    static let deepOlive = Color(hex: "283618")
    static let goldenSand = Color(hex: "DDA15E")
    static let burntAmber = Color(hex: "BC6C25")
    static let earthyGreen = Color(hex: "606C38")

    static func roundedFont(size: CGFloat, weight: Font.Weight = .medium) -> Font
    static let springAnimation = Animation.spring(...)
}
```

**View Modifiers**:
- `GlassyCard`: Rounded rectangle with shadow
- `PrimaryButton`: Golden sand button style

**Design Decisions**:
- Centralized theme for consistency
- Hex color extension for easy customization
- Reusable view modifiers

## 🔄 Data Flow

### Creating a Note

```
1. User taps "+" button
   └─> NotesListView

2. ViewModel creates empty note
   └─> NotesViewModel.createNewNote()

3. Show editor sheet
   └─> NoteEditorView

4. User edits and taps "Save"
   └─> NotesViewModel.saveNote()

5. ViewModel calls service
   └─> NotesService.createNote()

6. Service writes to Firestore
   └─> FirebaseService.notesCollection().addDocument()

7. Firestore snapshot listener fires
   └─> NotesService.notes array updated

8. SwiftUI re-renders view
   └─> NotesListView shows new note
```

### Real-time Sync

```
Device A: User creates note
   └─> Firestore update

Firestore: Broadcast change to all listeners
   ├─> Device A: Snapshot listener
   ├─> Device B: Snapshot listener
   └─> Device C: Snapshot listener

All devices: Update local @Published array
   └─> SwiftUI automatically re-renders
```

## 🔐 Security Architecture

### Firestore Rules

```
users/{userId}/notes/{noteId}
  └─> Read: if owner OR in sharedWith array
  └─> Write: if owner OR in sharedWith array (with restrictions)
  └─> Delete: if owner only
```

**Principle**: **Zero-trust architecture**
- All security enforced server-side
- Client-side checks are UX only
- User can only access their own data + shared notes

### Authentication Flow

```
1. User signs in with Apple
   └─> AuthService.signInWithApple()

2. Get Apple credential
   └─> ASAuthorizationAppleIDCredential

3. Exchange for Firebase token
   └─> OAuthProvider.credential()

4. Sign in to Firebase
   └─> Auth.auth().signIn(with: credential)

5. Create/fetch user profile
   └─> Firestore users/{uid}

6. Update UI
   └─> @Published isAuthenticated = true
```

## 📦 Multi-Platform Strategy

### Shared Code

**100% shared**:
- Models (`Note`, `UserProfile`)
- Services (`AuthService`, `NotesService`, `FirebaseService`)
- ViewModels (`NotesViewModel`)
- Theme (`LeafTheme`)

**Platform-specific**:
- Views (iOS, macOS, watchOS have different UX patterns)
- App entry points
- Platform capabilities (widgets, complications)

### Conditional Compilation

```swift
#if os(iOS)
    import UIKit
#elseif os(macOS)
    import AppKit
#elseif os(watchOS)
    import WatchKit
#endif
```

Used sparingly, mostly for platform-specific UI components.

## 🔔 Widget Architecture

### Data Flow

```
1. NotesService updates notes
   └─> saveNotesToAppGroup()

2. Write to shared UserDefaults
   └─> UserDefaults(suiteName: "group.com.leafnotes.shared")

3. Widget timeline refreshes (every 15 min)
   └─> LeafNotesWidgetProvider.getTimeline()

4. Widget reads from App Groups
   └─> NotesService.loadNotesFromAppGroup()

5. Widget renders with latest data
   └─> SmallWidgetView / MediumWidgetView / LargeWidgetView
```

**Design Decisions**:
- App Groups for data sharing (required by Apple)
- 15-minute refresh policy (balance freshness vs battery)
- Limited to 10 latest notes (memory constraints)

## 🎯 Performance Optimizations

### Firestore

1. **Offline Persistence**: `isPersistenceEnabled = true`
2. **Composite Indexes**: For sorting by pinned + timestamp
3. **Pagination**: Limit queries to recent notes
4. **Collection Group Queries**: For shared notes

### SwiftUI

1. **Lazy Stacks**: `LazyVStack` for large lists
2. **Equatable**: Custom `Note` equality for diffing
3. **@StateObject**: Correct ownership of view models
4. **matchedGeometryEffect**: Smooth animations

### Networking

1. **Background Modes**: For remote notifications
2. **Caching**: Firestore automatic caching
3. **Optimistic Updates**: UI updates before server confirmation

## 🧪 Testing Strategy

### Unit Tests

- Models: Codable, Equatable
- Services: Mock Firestore
- ViewModels: Mock services

### UI Tests

- Authentication flow
- Note CRUD operations
- Widget rendering

### Integration Tests

- Firebase connection
- Real-time sync
- Sharing workflow

## 🚀 Deployment Considerations

### Environment Variables

- **Development**: Use Firebase emulator
- **Staging**: Separate Firebase project
- **Production**: Main Firebase project

### CI/CD

```yaml
# Example GitHub Actions
- Build iOS
- Build macOS
- Build watchOS
- Run tests
- Archive
- Upload to TestFlight
```

## 📈 Scalability

### Current Limits

- **Firestore**: 1M writes/day (free tier)
- **Auth**: Unlimited users
- **Storage**: 5GB (free tier)

### Scaling Strategies

1. **Pagination**: Load notes on demand
2. **Lazy Loading**: Images and attachments
3. **Cloud Functions**: Server-side processing
4. **Indexes**: Optimize common queries

## 🔮 Future Architecture

### Planned Improvements

1. **Offline-First**: Local database + sync queue
2. **Rich Text**: Prosemirror or similar
3. **Attachments**: Firebase Storage integration
4. **Search**: Algolia or Meilisearch
5. **Analytics**: Firebase Analytics
6. **Crashlytics**: Crash reporting

---

**Questions?** Open an issue on GitHub!
