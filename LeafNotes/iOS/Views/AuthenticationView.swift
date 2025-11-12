//
//  AuthenticationView.swift
//  LeafNotes iOS
//
//  Authentication view with Email/Password and Sign in with Apple
//

import SwiftUI
import AuthenticationServices

struct AuthenticationView: View {
    @EnvironmentObject var authService: AuthService

    @State private var email = ""
    @State private var password = ""
    @State private var displayName = ""
    @State private var isSignUp = false
    @State private var showingError = false
    @State private var errorMessage = ""

    var body: some View {
        ZStack {
            // Background
            LeafTheme.cream
                .ignoresSafeArea()

            VStack(spacing: 40) {
                // Logo and Title
                VStack(spacing: 16) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 80))
                        .foregroundColor(LeafTheme.earthyGreen)

                    Text("LeafNotes")
                        .font(LeafTheme.roundedFont(size: 42, weight: .bold))
                        .foregroundColor(LeafTheme.deepOlive)

                    Text("Your thoughts, beautifully organized")
                        .font(LeafTheme.roundedFont(size: 16, weight: .regular))
                        .foregroundColor(LeafTheme.earthyGreen)
                }
                .padding(.top, 60)

                // Auth Form
                VStack(spacing: 20) {
                    if isSignUp {
                        CustomTextField(
                            text: $displayName,
                            placeholder: "Display Name",
                            icon: "person.fill"
                        )
                    }

                    CustomTextField(
                        text: $email,
                        placeholder: "Email",
                        icon: "envelope.fill",
                        keyboardType: .emailAddress
                    )
                    .textInputAutocapitalization(.never)

                    CustomTextField(
                        text: $password,
                        placeholder: "Password",
                        icon: "lock.fill",
                        isSecure: true
                    )

                    // Sign In/Up Button
                    Button {
                        handleEmailAuth()
                    } label: {
                        HStack {
                            if authService.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text(isSignUp ? "Create Account" : "Sign In")
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .primaryButton()
                    .disabled(authService.isLoading || !isFormValid)

                    // Toggle Sign Up/In
                    Button {
                        withAnimation {
                            isSignUp.toggle()
                        }
                    } label: {
                        Text(isSignUp ? "Already have an account? Sign In" : "Don't have an account? Sign Up")
                            .font(LeafTheme.roundedFont(size: 14))
                            .foregroundColor(LeafTheme.earthyGreen)
                    }
                }
                .padding(.horizontal, 32)

                // Divider
                HStack {
                    Rectangle()
                        .fill(LeafTheme.earthyGreen.opacity(0.3))
                        .frame(height: 1)

                    Text("or")
                        .font(LeafTheme.roundedFont(size: 14))
                        .foregroundColor(LeafTheme.earthyGreen)

                    Rectangle()
                        .fill(LeafTheme.earthyGreen.opacity(0.3))
                        .frame(height: 1)
                }
                .padding(.horizontal, 32)

                // Sign in with Apple
                SignInWithAppleButton(.signIn) { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { result in
                    handleAppleSignIn(result)
                }
                .signInWithAppleButtonStyle(.black)
                .frame(height: 50)
                .cornerRadius(12)
                .padding(.horizontal, 32)

                Spacer()
            }
        }
        .alert("Error", isPresented: $showingError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Computed Properties

    private var isFormValid: Bool {
        if isSignUp {
            return !email.isEmpty && !password.isEmpty && !displayName.isEmpty && password.count >= 6
        }
        return !email.isEmpty && !password.isEmpty
    }

    // MARK: - Methods

    private func handleEmailAuth() {
        Task {
            do {
                if isSignUp {
                    try await authService.signUp(email: email, password: password, displayName: displayName)
                } else {
                    try await authService.signIn(email: email, password: password)
                }
            } catch let error as AuthError {
                errorMessage = error.errorDescription ?? "An error occurred"
                showingError = true
            } catch {
                errorMessage = error.localizedDescription
                showingError = true
            }
        }
    }

    private func handleAppleSignIn(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
                Task {
                    do {
                        try await authService.signInWithApple(credential: credential)
                    } catch let error as AuthError {
                        errorMessage = error.errorDescription ?? "An error occurred"
                        showingError = true
                    } catch {
                        errorMessage = error.localizedDescription
                        showingError = true
                    }
                }
            }
        case .failure(let error):
            errorMessage = error.localizedDescription
            showingError = true
        }
    }
}

// MARK: - Custom TextField

struct CustomTextField: View {
    @Binding var text: String
    let placeholder: String
    let icon: String
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(LeafTheme.earthyGreen)
                .frame(width: 20)

            if isSecure {
                SecureField(placeholder, text: $text)
                    .font(LeafTheme.roundedFont(size: 16))
            } else {
                TextField(placeholder, text: $text)
                    .font(LeafTheme.roundedFont(size: 16))
                    .keyboardType(keyboardType)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: LeafTheme.earthyGreen.opacity(0.1), radius: 4, x: 0, y: 2)
        )
    }
}

#Preview {
    AuthenticationView()
        .environmentObject(AuthService())
}
