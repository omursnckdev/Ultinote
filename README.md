# 🌿 LeafNotes

**LeafNotes** is a beautiful, production-quality note-taking app built with SwiftUI and Firebase. It features realtime synchronization across iOS, macOS, and watchOS with a stunning "Olive Garden Feast" design language.

![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20macOS%20%7C%20watchOS-blue)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![Firebase](https://img.shields.io/badge/Firebase-10.0-yellow)
![License](https://img.shields.io/badge/license-MIT-green)

## ✨ Features

### 🔐 Authentication
- **Firebase Auth** with Email/Password
- **Sign in with Apple** integration
- Secure user profile management in Firestore

### ☁️ Realtime Sync
- Notes sync instantly across all devices
- Offline persistence with Firestore caching
- Background updates for seamless experience

### 🤝 Shared Notes
- Collaborate with others in realtime
- Share notes via email/user ID
- Granular access control with Firebase Security Rules

### 📱 Multi-Platform
- **iOS** (iPhone + iPad) - Full-featured TabView interface
- **macOS** - Native SwiftUI with sidebar navigation
- **watchOS** - Companion app with dictation support

### 📊 Widgets
- **Small Widget**: Latest note with title and snippet
- **Medium Widget**: List of 5 latest notes
- **Large Widget**: Scrollable list of 10+ notes
- Auto-refresh every 15 minutes via App Groups

### 🎨 Design Language

**Olive Garden Feast Color Palette:**
- **Cream** (#FEFAE0) → Background
- **Deep Olive** (#283618) → Text, Navigation
- **Golden Sand** (#DDA15E) → Primary Buttons
- **Burnt Amber** (#BC6C25) → Highlights, Accents
- **Earthy Green** (#606C38) → Secondary UI, Shadows

**Typography:**
- Rounded SF Pro with medium weights
- Large spacing and card-based layouts
- Glassy backgrounds with subtle shadows

**Animations:**
- Spring animations (`spring(response: 0.5, dampingFraction: 0.7)`)
- `matchedGeometryEffect` for smooth transitions

## 🚀 Getting Started

### Prerequisites

- **Xcode 15.0+** (for iOS 17.0+, macOS 14.0+, watchOS 10.0+)
- **Swift 5.9+**
- **Firebase Account** (free tier works!)
- **CocoaPods** or **Swift Package Manager**

### 1️⃣ Firebase Setup

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project (or use existing)
3. Add **iOS**, **macOS**, and **watchOS** apps with these bundle IDs:
   - iOS: `com.leafnotes.app`
   - macOS: `com.leafnotes.app.macos`
   - watchOS: `com.leafnotes.app.watchos`
   - Widgets: `com.leafnotes.app.widgets`

4. Download `GoogleService-Info.plist` for each platform
5. Enable these Firebase services:
   - **Authentication** (Email/Password + Sign in with Apple)
   - **Firestore Database**
   - **Storage** (optional, for future features)

### 2️⃣ Xcode Project Setup

1. **Create a new Xcode project:**
   ```bash
   # This codebase provides all the Swift files
   # You need to create the Xcode project structure
   ```

2. **Add Firebase SDK via Swift Package Manager:**
   - In Xcode: File → Add Package Dependencies
   - URL: `https://github.com/firebase/firebase-ios-sdk`
   - Select these products:
     - `FirebaseAuth`
     - `FirebaseFirestore`
     - `FirebaseStorage`

3. **Create App Targets:**
   - **iOS App Target**: `LeafNotes`
   - **macOS App Target**: `LeafNotes macOS`
   - **watchOS App Target**: `LeafNotes Watch`
   - **Widget Extension**: `LeafNotesWidget` (iOS + macOS)

4. **Configure App Groups:**
   - Go to Signing & Capabilities
   - Add **App Groups** capability
   - Use: `group.com.leafnotes.shared`
   - Add to all targets (iOS, macOS, Widgets)

5. **Add Source Files:**
   - Copy files from `LeafNotes/Shared/` to all targets
   - Add platform-specific files:
     - `LeafNotes/iOS/` → iOS Target
     - `LeafNotes/macOS/` → macOS Target
     - `LeafNotes/watchOS/` → watchOS Target
     - `LeafNotes/Widgets/` → Widget Extension

6. **Add `GoogleService-Info.plist`:**
   - Add the downloaded plist to each target's root
   - Ensure it's included in "Copy Bundle Resources"

### 3️⃣ Firebase Security Rules

Deploy the Firestore and Storage rules:

```bash
cd Firebase
firebase login
firebase init firestore
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes
firebase deploy --only storage
```

Alternatively, copy the rules from `Firebase/firestore.rules` and `Firebase/storage.rules` directly in Firebase Console.

### 4️⃣ Sign in with Apple Configuration

1. In Xcode, go to **Signing & Capabilities**
2. Add **Sign in with Apple** capability
3. In Firebase Console:
   - Go to Authentication → Sign-in method
   - Enable **Apple** provider
   - Follow Apple's documentation to configure Service ID

### 5️⃣ Run the App

1. Select the target (iOS / macOS / watchOS)
2. Choose a simulator or device
3. Press **Cmd + R** to build and run

## 📂 Project Structure

```
LeafNotes/
├── Shared/
│   ├── Models/
│   │   ├── Note.swift              # Note model with Firestore integration
│   │   └── User.swift              # User profile model
│   ├── Services/
│   │   ├── FirebaseService.swift   # Firebase configuration
│   │   ├── AuthService.swift       # Authentication logic
│   │   └── NotesService.swift      # Firestore CRUD operations
│   ├── ViewModels/
│   │   └── NotesViewModel.swift    # Shared business logic
│   └── Theme/
│       └── LeafTheme.swift         # Color palette and styles
├── iOS/
│   ├── App/
│   │   ├── LeafNotesApp.swift      # App entry point
│   │   └── ContentView.swift       # Root view
│   └── Views/
│       ├── AuthenticationView.swift
│       ├── MainTabView.swift
│       ├── NotesListView.swift
│       ├── NoteEditorView.swift
│       ├── SharedNotesView.swift
│       └── SettingsView.swift
├── macOS/
│   ├── LeafNotesApp_macOS.swift
│   └── Views/
│       ├── ContentView_macOS.swift
│       └── NotesListView_macOS.swift
├── watchOS/
│   ├── LeafNotesApp_watchOS.swift
│   └── Views/
│       ├── ContentView_watchOS.swift
│       ├── NotesListView_watchOS.swift
│       ├── NoteDetailView_watchOS.swift
│       └── NewNoteView_watchOS.swift
├── Widgets/
│   └── LeafNotesWidget.swift      # iOS/macOS widgets
└── Firebase/
    ├── firestore.rules            # Firestore security rules
    ├── storage.rules              # Storage security rules
    ├── firebase.json              # Firebase config
    └── firestore.indexes.json     # Firestore indexes
```

## 🔒 Security

LeafNotes implements robust Firebase Security Rules:

- **User Isolation**: Users can only read/write their own notes
- **Shared Access**: Notes can be shared with specific users via UID
- **Owner Protection**: Only owners can delete notes or change ownership
- **Authenticated Only**: All operations require authentication

See `Firebase/firestore.rules` for complete rules.

## 🎨 Customization

### Colors

Edit `LeafNotes/Shared/Theme/LeafTheme.swift` to customize the color palette:

```swift
static let cream = Color(hex: "FEFAE0")
static let deepOlive = Color(hex: "283618")
static let goldenSand = Color(hex: "DDA15E")
static let burntAmber = Color(hex: "BC6C25")
static let earthyGreen = Color(hex: "606C38")
```

### Typography

Modify font sizes and weights in `LeafTheme.roundedFont()`:

```swift
static func roundedFont(size: CGFloat, weight: Font.Weight = .medium) -> Font {
    return .system(size: size, weight: weight, design: .rounded)
}
```

## 🧪 Testing

### Unit Tests
```bash
# Run tests in Xcode
Cmd + U
```

### UI Tests
- Use Xcode's UI Testing framework
- Test authentication flows
- Verify note CRUD operations
- Check widget rendering

## 🚢 Deployment

### iOS App Store

1. Archive the iOS target
2. Submit to App Store Connect
3. Fill in metadata (screenshots, description, etc.)
4. Submit for review

### Mac App Store

1. Archive the macOS target
2. Ensure proper sandboxing and entitlements
3. Submit to App Store Connect

### TestFlight

Use TestFlight for beta testing:
```bash
# Archive and upload to TestFlight
# Invite testers via email or public link
```

## 📝 Roadmap

- [ ] Rich text editing with Markdown support
- [ ] Voice notes and audio attachments
- [ ] Tags and folders organization
- [ ] Dark mode support
- [ ] Export notes to PDF/Markdown
- [ ] Siri Shortcuts integration
- [ ] iCloud backup (in addition to Firebase)
- [ ] Handwriting recognition (Apple Pencil)

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- **Firebase** for backend infrastructure
- **Apple** for SwiftUI and Sign in with Apple
- **SF Symbols** for beautiful iconography
- **Olive Garden Feast** color palette inspiration

## 📧 Contact

For questions or feedback:
- Open an issue on GitHub
- Email: support@leafnotes.app (configure your own)

---

**Built with 🌿 and SwiftUI**
