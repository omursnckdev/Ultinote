//
//  SettingsView.swift
//  LeafNotes iOS
//
//  Settings and profile view
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authService: AuthService
    @State private var showingSignOutAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LeafTheme.cream
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Profile Card
                        if let profile = authService.userProfile {
                            ProfileCard(profile: profile)
                        }

                        // Settings Sections
                        VStack(spacing: 16) {
                            // Theme Preview
                            SettingsSection(title: "Theme Preview") {
                                ThemePreviewView()
                            }

                            // About Section
                            SettingsSection(title: "About") {
                                VStack(spacing: 12) {
                                    SettingsRow(
                                        icon: "info.circle",
                                        title: "Version",
                                        value: "1.0.0"
                                    )

                                    Divider()

                                    SettingsRow(
                                        icon: "leaf.fill",
                                        title: "LeafNotes",
                                        value: "Production Ready"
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

    var body: some View {
        VStack(spacing: 16) {
            // Profile Picture
            Circle()
                .fill(LeafTheme.earthyGreen.opacity(0.2))
                .frame(width: 100, height: 100)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 50))
                        .foregroundColor(LeafTheme.earthyGreen)
                )

            VStack(spacing: 6) {
                Text(profile.displayName)
                    .font(LeafTheme.roundedFont(size: 24, weight: .semibold))
                    .foregroundColor(LeafTheme.deepOlive)

                Text(profile.email)
                    .font(LeafTheme.roundedFont(size: 14))
                    .foregroundColor(LeafTheme.earthyGreen)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .glassyCard()
    }
}

// MARK: - Settings Section

struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(LeafTheme.roundedFont(size: 18, weight: .semibold))
                .foregroundColor(LeafTheme.deepOlive)
                .padding(.horizontal)

            content()
                .padding()
                .glassyCard()
                .padding(.horizontal)
        }
    }
}

// MARK: - Settings Row

struct SettingsRow: View {
    let icon: String
    let title: String
    let value: String?

    init(icon: String, title: String, value: String? = nil) {
        self.icon = icon
        self.title = title
        self.value = value
    }

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(LeafTheme.earthyGreen)
                .frame(width: 24)

            Text(title)
                .font(LeafTheme.roundedFont(size: 16))
                .foregroundColor(LeafTheme.deepOlive)

            Spacer()

            if let value = value {
                Text(value)
                    .font(LeafTheme.roundedFont(size: 14))
                    .foregroundColor(LeafTheme.earthyGreen)
            }
        }
    }
}

// MARK: - Theme Preview

struct ThemePreviewView: View {
    var body: some View {
        VStack(spacing: 12) {
            ForEach([
                ("Cream", LeafTheme.cream),
                ("Deep Olive", LeafTheme.deepOlive),
                ("Golden Sand", LeafTheme.goldenSand),
                ("Burnt Amber", LeafTheme.burntAmber),
                ("Earthy Green", LeafTheme.earthyGreen)
            ], id: \.0) { name, color in
                HStack {
                    Circle()
                        .fill(color)
                        .frame(width: 40, height: 40)
                        .shadow(color: color.opacity(0.3), radius: 4)

                    Text(name)
                        .font(LeafTheme.roundedFont(size: 16))
                        .foregroundColor(LeafTheme.deepOlive)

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
