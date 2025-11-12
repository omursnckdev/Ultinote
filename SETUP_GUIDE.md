# 🚀 LeafNotes Setup Guide

This guide will walk you through setting up LeafNotes from scratch in Xcode.

## 📋 Prerequisites Checklist

- [ ] macOS Sonoma (14.0+) or later
- [ ] Xcode 15.0+
- [ ] Active Apple Developer account (for Sign in with Apple)
- [ ] Firebase account (free tier is sufficient)

## 🔥 Step 1: Firebase Project Setup

### 1.1 Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **"Add project"**
3. Enter project name: `LeafNotes`
4. Disable Google Analytics (optional)
5. Click **"Create project"**

### 1.2 Enable Authentication

1. In Firebase Console, go to **Authentication**
2. Click **"Get started"**
3. Enable these sign-in methods:
   - **Email/Password**: Click Enable
   - **Apple**: Click Enable
     - Service ID: `com.leafnotes.auth`
     - Follow Apple's configuration steps

### 1.3 Create Firestore Database

1. Go to **Firestore Database**
2. Click **"Create database"**
3. Select **"Start in production mode"**
4. Choose your preferred location
5. Click **"Enable"**

### 1.4 Add iOS App

1. In Project Settings, click **"Add app"** → iOS
2. Bundle ID: `com.leafnotes.app`
3. App nickname: `LeafNotes iOS`
4. Download **GoogleService-Info.plist**
5. Save it for later

### 1.5 Add macOS App

1. Click **"Add app"** → iOS (yes, iOS for macOS too!)
2. Bundle ID: `com.leafnotes.app.macos`
3. App nickname: `LeafNotes macOS`
4. Download **GoogleService-Info.plist**
5. Rename it to **GoogleService-Info-macOS.plist**

### 1.6 Add Widget Extension

1. Click **"Add app"** → iOS
2. Bundle ID: `com.leafnotes.app.widgets`
3. App nickname: `LeafNotes Widgets`
4. Download **GoogleService-Info.plist**
5. Rename it to **GoogleService-Info-Widgets.plist**

### 1.7 Deploy Security Rules

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firestore
cd Firebase
firebase init firestore

# Select your project
# Use existing firestore.rules and firestore.indexes.json

# Deploy rules
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes
firebase deploy --only storage
```

## 🛠️ Step 2: Xcode Project Setup

### 2.1 Create New Xcode Project

1. Open Xcode
2. **File → New → Project**
3. Select **iOS → App**
4. Configuration:
   - Product Name: `LeafNotes`
   - Team: Your development team
   - Organization Identifier: `com.leafnotes`
   - Bundle Identifier: `com.leafnotes.app`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **None**
5. Click **"Next"** and choose location

### 2.2 Add Firebase SDK

1. In Xcode: **File → Add Package Dependencies**
2. Enter URL: `https://github.com/firebase/firebase-ios-sdk`
3. Version: **Up to Next Major: 10.0.0**
4. Click **"Add Package"**
5. Select these products for **LeafNotes** target:
   - `FirebaseAuth`
   - `FirebaseFirestore`
   - `FirebaseStorage`
6. Click **"Add Package"**

### 2.3 Add Source Files

1. **Delete** the default `ContentView.swift` and `LeafNotesApp.swift`
2. Right-click on project → **Add Files to "LeafNotes"...**
3. Add folders:
   - `LeafNotes/Shared/` → Check "Create groups", Add to target: **LeafNotes**
   - `LeafNotes/iOS/` → Check "Create groups", Add to target: **LeafNotes**

### 2.4 Add GoogleService-Info.plist

1. Drag **GoogleService-Info.plist** into `LeafNotes/iOS/App/`
2. Ensure **"Copy items if needed"** is checked
3. Add to target: **LeafNotes**

### 2.5 Configure Signing & Capabilities

1. Select **LeafNotes** project
2. Select **LeafNotes** target
3. Go to **Signing & Capabilities**
4. Select your development team
5. Click **"+ Capability"**
6. Add **Sign in with Apple**
7. Add **App Groups**
   - Group ID: `group.com.leafnotes.shared`
8. Add **Background Modes** (optional)
   - Remote notifications

## 📱 Step 3: Add macOS Target

### 3.1 Create macOS Target

1. **File → New → Target**
2. Select **macOS → App**
3. Product Name: `LeafNotes macOS`
4. Bundle Identifier: `com.leafnotes.app.macos`
5. Click **"Finish"**

### 3.2 Add Source Files

1. Right-click on **LeafNotes macOS** group
2. **Add Files to "LeafNotes"...**
3. Add folders:
   - `LeafNotes/Shared/` (already added, just check the target)
   - `LeafNotes/macOS/`

### 3.3 Add Firebase SDK

1. Select **LeafNotes macOS** target
2. Go to **Frameworks, Libraries, and Embedded Content**
3. Click **"+"** and add same Firebase products

### 3.4 Add GoogleService-Info.plist

1. Drag **GoogleService-Info-macOS.plist** into `LeafNotes macOS/`
2. Rename it to **GoogleService-Info.plist**
3. Add to target: **LeafNotes macOS**

### 3.5 Configure Capabilities

- Add **App Groups**: `group.com.leafnotes.shared`
- Add **Sign in with Apple**

## ⌚ Step 4: Add watchOS Target

### 4.1 Create watchOS Target

1. **File → New → Target**
2. Select **watchOS → Watch App for iOS App**
3. Product Name: `LeafNotes Watch`
4. Bundle Identifier: `com.leafnotes.app.watchos`
5. Click **"Finish"**

### 4.2 Add Source Files

1. Right-click on **LeafNotes Watch** group
2. Add files from:
   - `LeafNotes/Shared/`
   - `LeafNotes/watchOS/`

### 4.3 Configure Firebase

- Add Firebase SDK to watch target (same products)
- Add **GoogleService-Info.plist** for watchOS

### 4.4 Configure Capabilities

- Add **App Groups**: `group.com.leafnotes.shared`

## 🔔 Step 5: Add Widget Extension

### 5.1 Create Widget Extension

1. **File → New → Target**
2. Select **iOS → Widget Extension**
3. Product Name: `LeafNotesWidget`
4. Bundle Identifier: `com.leafnotes.app.widgets`
5. Click **"Finish"**

### 5.2 Replace Widget Code

1. Delete default widget files
2. Add `LeafNotes/Widgets/LeafNotesWidget.swift`

### 5.3 Configure Widget

1. Add **App Groups**: `group.com.leafnotes.shared`
2. Add Firebase SDK (only `FirebaseFirestore` needed)
3. Add shared source files

## ✅ Step 6: Build & Run

### 6.1 Build All Targets

```bash
# iOS
Cmd + B (with LeafNotes scheme selected)

# macOS
Cmd + B (with LeafNotes macOS scheme selected)

# watchOS
Cmd + B (with LeafNotes Watch scheme selected)

# Widgets
Cmd + B (with LeafNotesWidget scheme selected)
```

### 6.2 Run on Simulator

1. Select **LeafNotes** scheme
2. Choose **iPhone 15 Pro** simulator
3. Press **Cmd + R**
4. App should launch with sign-in screen

### 6.3 Test Authentication

1. Tap **"Sign Up"**
2. Enter test credentials:
   - Email: `test@leafnotes.app`
   - Password: `test123`
   - Display Name: `Test User`
3. Tap **"Create Account"**
4. You should be signed in and see the notes tab view

### 6.4 Test Note Creation

1. Tap the **"+"** button
2. Enter a note title and content
3. Tap **"Save"**
4. Note should appear in the list

### 6.5 Test Widget

1. Long-press on home screen (iOS simulator)
2. Tap **"+"** in top-left
3. Search for **"LeafNotes"**
4. Add small, medium, or large widget
5. Widget should display your latest notes

## 🐛 Troubleshooting

### Build Errors

**Error: "No such module 'Firebase'"**
- Solution: Clean build folder (Cmd + Shift + K) and rebuild

**Error: "GoogleService-Info.plist not found"**
- Solution: Ensure the plist is added to the correct target

**Error: "App Groups entitlement not found"**
- Solution: Re-add App Groups capability in Signing & Capabilities

### Runtime Errors

**Firebase not initializing**
- Check that `GoogleService-Info.plist` is in the bundle
- Verify bundle IDs match Firebase console

**Sign in with Apple not working**
- Ensure capability is added
- Check that Apple sign-in is enabled in Firebase

**Notes not syncing**
- Verify Firestore security rules are deployed
- Check internet connection
- Look for errors in Xcode console

### Widget Issues

**Widget shows "No Notes"**
- Ensure App Groups are configured correctly
- Check that notes are being saved to shared UserDefaults
- Verify widget has access to shared container

## 🎉 Success!

You should now have a fully functional LeafNotes app running on iOS, macOS, and watchOS with working widgets!

## 📚 Next Steps

- [ ] Customize colors in `LeafTheme.swift`
- [ ] Add your own features
- [ ] Test on physical devices
- [ ] Submit to App Store
- [ ] Share with friends!

## 🆘 Need Help?

- Check the [main README](README.md)
- Review Firebase documentation
- Open an issue on GitHub

---

**Happy Note-Taking! 🌿**
