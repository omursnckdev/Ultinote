# Contributing to LeafNotes 🌿

Thank you for your interest in contributing to LeafNotes! This document provides guidelines for contributing to the project.

## 🤝 How to Contribute

### Reporting Bugs

1. Check if the bug has already been reported in [Issues](https://github.com/yourusername/leafnotes/issues)
2. If not, create a new issue with:
   - Clear, descriptive title
   - Steps to reproduce
   - Expected vs actual behavior
   - Screenshots if applicable
   - Device/OS information
   - Xcode version

### Suggesting Features

1. Search existing issues for similar suggestions
2. Open a new issue with:
   - Clear feature description
   - Use cases and benefits
   - Mockups or examples (if applicable)

### Code Contributions

1. **Fork** the repository
2. **Clone** your fork:
   ```bash
   git clone https://github.com/yourusername/leafnotes.git
   cd leafnotes
   ```
3. **Create a branch** for your feature:
   ```bash
   git checkout -b feature/amazing-feature
   ```
4. **Make your changes**
5. **Test thoroughly** on all platforms
6. **Commit** with descriptive messages:
   ```bash
   git commit -m "Add amazing feature for better UX"
   ```
7. **Push** to your fork:
   ```bash
   git push origin feature/amazing-feature
   ```
8. **Open a Pull Request**

## 📝 Code Style Guidelines

### Swift Style

Follow [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/):

```swift
// Good
func createNote(title: String, content: String) async throws -> Note

// Bad
func create_note(t: String, c: String) -> Note?
```

### SwiftUI Best Practices

1. **Use descriptive names**:
   ```swift
   // Good
   struct NoteEditorView: View { }

   // Bad
   struct EditorView: View { }
   ```

2. **Keep views small**:
   - Max ~200 lines per view
   - Extract subviews when needed

3. **Use computed properties**:
   ```swift
   var filteredNotes: [Note] {
       notes.filter { $0.title.contains(searchQuery) }
   }
   ```

4. **Prefer composition**:
   ```swift
   // Good
   VStack {
       HeaderView()
       ContentView()
       FooterView()
   }

   // Bad
   // One massive 500-line view
   ```

### File Organization

```
LeafNotes/
├── Shared/
│   ├── Models/          # Data models
│   ├── Services/        # Business logic
│   ├── ViewModels/      # View models
│   └── Theme/           # Styling
├── iOS/                 # iOS-specific
├── macOS/               # macOS-specific
└── watchOS/             # watchOS-specific
```

### Naming Conventions

- **Types**: `PascalCase` (e.g., `NoteEditorView`)
- **Variables**: `camelCase` (e.g., `selectedNote`)
- **Constants**: `camelCase` (e.g., `maxNoteLength`)
- **Enums**: `PascalCase` with lowercase cases (e.g., `AuthError.invalidEmail`)

### Comments

Use comments sparingly, prefer self-documenting code:

```swift
// Good (clear without comments)
func shareNote(_ note: Note, withUserId userId: String) async throws

// Bad (needs comment to explain)
// Shares a note with another user
func share(_ n: Note, _ u: String) async throws
```

Use `// MARK:` for organization:

```swift
// MARK: - Properties
// MARK: - Initialization
// MARK: - Public Methods
// MARK: - Private Methods
```

## 🧪 Testing Requirements

All contributions should include tests where applicable:

### Unit Tests

```swift
@Test("Note should initialize with default values")
func testNoteInitialization() async throws {
    let note = Note(title: "Test")
    #expect(note.content == "")
    #expect(note.isPinned == false)
}
```

### UI Tests

```swift
@Test("User can create a new note")
func testCreateNote() async throws {
    let app = XCUIApplication()
    app.launch()

    app.buttons["Add Note"].tap()
    app.textFields["Title"].typeText("New Note")
    app.buttons["Save"].tap()

    #expect(app.staticTexts["New Note"].exists)
}
```

### Integration Tests

Test Firebase integration with Firebase Emulator Suite.

## 🎨 Design Guidelines

### Color Palette

Stick to the "Olive Garden Feast" palette:
- Cream: `#FEFAE0`
- Deep Olive: `#283618`
- Golden Sand: `#DDA15E`
- Burnt Amber: `#BC6C25`
- Earthy Green: `#606C38`

### Typography

- Use `LeafTheme.roundedFont()` for consistency
- Headings: 20-32pt, semibold/bold
- Body: 14-16pt, regular/medium
- Captions: 10-12pt, regular

### Spacing

- Use multiples of 4: `4, 8, 12, 16, 24, 32`
- Consistent padding: `12-16pt` for cards
- Consistent margins: `16-24pt` for screens

### Animations

- Use `LeafTheme.springAnimation` for consistency
- Keep animations subtle (200-500ms)
- Use `matchedGeometryEffect` for transitions

## 🔒 Security Considerations

1. **Never commit**:
   - `GoogleService-Info.plist`
   - API keys
   - Passwords or secrets

2. **Always validate**:
   - User input
   - Firebase responses
   - Authentication states

3. **Follow principle of least privilege**:
   - Firestore rules should be restrictive
   - Only expose necessary data

## 📋 Pull Request Checklist

Before submitting a PR, ensure:

- [ ] Code follows Swift style guidelines
- [ ] All tests pass on iOS, macOS, and watchOS
- [ ] No compiler warnings
- [ ] Firebase rules still secure
- [ ] Documentation updated (if needed)
- [ ] Screenshots included (for UI changes)
- [ ] Tested on multiple device sizes
- [ ] No merge conflicts with main branch

## 🚀 Development Workflow

### Setting Up Development Environment

1. Install Firebase CLI:
   ```bash
   npm install -g firebase-tools
   ```

2. Start Firebase emulators (optional):
   ```bash
   firebase emulators:start
   ```

3. Open in Xcode:
   ```bash
   open LeafNotes.xcodeproj
   ```

### Testing Changes

```bash
# Build all targets
xcodebuild -scheme LeafNotes -destination 'platform=iOS Simulator,name=iPhone 15' build

# Run tests
xcodebuild -scheme LeafNotes -destination 'platform=iOS Simulator,name=iPhone 15' test
```

### Code Review Process

1. Maintainers will review your PR within 3-5 days
2. Address feedback with new commits
3. Once approved, a maintainer will merge

## 🌟 Recognition

Contributors will be:
- Listed in README contributors section
- Mentioned in release notes
- Given credit in commit history

## 📞 Getting Help

- **Questions**: Open a discussion
- **Bugs**: Open an issue
- **Security**: Email security@leafnotes.app (replace with your email)

## 📜 Code of Conduct

Be respectful, inclusive, and constructive. We want LeafNotes to be a welcoming community for everyone.

### Our Standards

- Use welcoming and inclusive language
- Be respectful of differing viewpoints
- Gracefully accept constructive criticism
- Focus on what's best for the community

### Unacceptable Behavior

- Harassment or discriminatory language
- Trolling or insulting comments
- Public or private harassment
- Publishing others' private information

---

**Thank you for contributing to LeafNotes! 🌿**
