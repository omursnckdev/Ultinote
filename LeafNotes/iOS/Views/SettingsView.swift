//
//  SettingsView.swift
//  LeafNotes iOS
//
//  Settings and profile view
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var themeManager: ThemeManager
    @State private var showingSignOutAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LeafTheme.background(isDarkMode: themeManager.isDarkMode)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Profile Card
                        if let profile = authService.userProfile {
                            ProfileCard(profile: profile, isDarkMode: themeManager.isDarkMode)
                        }

                        // Settings Sections
                        VStack(spacing: 16) {
                            // Appearance Section
                            SettingsSection(title: "Appearance", isDarkMode: themeManager.isDarkMode) {
                                VStack(spacing: 12) {
                                    Toggle(isOn: $themeManager.isDarkMode) {
                                        HStack {
                                            Image(systemName: themeManager.isDarkMode ? "moon.fill" : "sun.max.fill")
                                                .foregroundColor(LeafTheme.secondaryText(isDarkMode: themeManager.isDarkMode))
                                                .frame(width: 24)

                                            Text("Dark Mode")
                                                .font(LeafTheme.roundedFont(size: 16))
                                                .foregroundColor(LeafTheme.primaryText(isDarkMode: themeManager.isDarkMode))
                                        }
                                    }
                                    .tint(LeafTheme.goldenSand)
                                }
                            }

                            // Theme Preview
                            SettingsSection(title: "Theme Preview", isDarkMode: themeManager.isDarkMode) {
                                ThemePreviewView(isDarkMode: themeManager.isDarkMode)
                            }

                            // About Section
                            SettingsSection(title: "About", isDarkMode: themeManager.isDarkMode) {
                                VStack(spacing: 12) {
                                    SettingsRow(
                                        icon: "info.circle",
                                        title: "Version",
                                        value: "1.0.0",
                                        isDarkMode: themeManager.isDarkMode
                                    )

                                    Divider()

                                    SettingsRow(
                                        icon: "leaf.fill",
                                        title: "LeafNotes",
                                        value: "Production Ready",
                                        isDarkMode: themeManager.isDarkMode
                                    )
                                }
                            }

                            // Sign Out Button
                            Button {
                                showingSignOutAlert = true
                            } label: {
                                HStack {
                                    Image(systemName: "rectangle.portrait.and.arrow.right")
                                    Text("Sign Out")
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .primaryButton()
                            .padding(.horizontal)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .alert("Sign Out", isPresented: $showingSignOutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    do {
                        try authService.signOut()
                    } catch {
                        print("Error signing out: \(error.localizedDescription)")
                    }
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
        }
    }
}

// MARK: - Profile Card

struct ProfileCard: View {
    let profile: UserProfile
    let isDarkMode: Bool

    var body: some View {
        VStack(spacing: 16) {
            // Profile Picture
            Circle()
                .fill(LeafTheme.secondaryText(isDarkMode: isDarkMode).opacity(0.2))
                .frame(width: 100, height: 100)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 50))
                        .foregroundColor(LeafTheme.secondaryText(isDarkMode: isDarkMode))
                )

            VStack(spacing: 6) {
                Text(profile.displayName)
                    .font(LeafTheme.roundedFont(size: 24, weight: .semibold))
                    .foregroundColor(LeafTheme.primaryText(isDarkMode: isDarkMode))

                Text(profile.email)
                    .font(LeafTheme.roundedFont(size: 14))
                    .foregroundColor(LeafTheme.secondaryText(isDarkMode: isDarkMode))
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(LeafTheme.cardBackground(isDarkMode: isDarkMode))
                .shadow(color: LeafTheme.shadow(isDarkMode: isDarkMode).opacity(0.2), radius: 8, x: 0, y: 4)
        )
    }
}

// MARK: - Settings Section

struct SettingsSection<Content: View>: View {
    let title: String
    let isDarkMode: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(LeafTheme.roundedFont(size: 18, weight: .semibold))
                .foregroundColor(LeafTheme.primaryText(isDarkMode: isDarkMode))
                .padding(.horizontal)

            content()
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(LeafTheme.cardBackground(isDarkMode: isDarkMode))
                        .shadow(color: LeafTheme.shadow(isDarkMode: isDarkMode).opacity(0.2), radius: 8, x: 0, y: 4)
                )
                .padding(.horizontal)
        }
    }
}

// MARK: - Settings Row

struct SettingsRow: View {
    let icon: String
    let title: String
    let value: String?
    let isDarkMode: Bool

    init(icon: String, title: String, value: String? = nil, isDarkMode: Bool = false) {
        self.icon = icon
        self.title = title
        self.value = value
        self.isDarkMode = isDarkMode
    }

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(LeafTheme.secondaryText(isDarkMode: isDarkMode))
                .frame(width: 24)

            Text(title)
                .font(LeafTheme.roundedFont(size: 16))
                .foregroundColor(LeafTheme.primaryText(isDarkMode: isDarkMode))

            Spacer()

            if let value = value {
                Text(value)
                    .font(LeafTheme.roundedFont(size: 14))
                    .foregroundColor(LeafTheme.secondaryText(isDarkMode: isDarkMode))
            }
        }
    }
}

// MARK: - Theme Preview

struct ThemePreviewView: View {
    let isDarkMode: Bool

    var body: some View {
        VStack(spacing: 12) {
            ForEach([
                ("Background", LeafTheme.background(isDarkMode: isDarkMode)),
                ("Card", LeafTheme.cardBackground(isDarkMode: isDarkMode)),
                ("Primary Text", LeafTheme.primaryText(isDarkMode: isDarkMode)),
                ("Secondary Text", LeafTheme.secondaryText(isDarkMode: isDarkMode)),
                ("Primary Button", LeafTheme.primaryButton(isDarkMode: isDarkMode))
            ], id: \.0) { name, color in
                HStack {
                    Circle()
                        .fill(color)
                        .frame(width: 40, height: 40)
                        .shadow(color: color.opacity(0.3), radius: 4)

                    Text(name)
                        .font(LeafTheme.roundedFont(size: 16))
                        .foregroundColor(LeafTheme.primaryText(isDarkMode: isDarkMode))

                    Spacer()
                }
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthService())
}
