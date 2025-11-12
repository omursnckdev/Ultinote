//
//  AuthService.swift
//  LeafNotes
//
//  Authentication service with Firebase Auth and Sign in with Apple
//

import Foundation
import Firebase
import FirebaseAuth
import AuthenticationServices
import Combine

enum AuthError: LocalizedError {
    case invalidEmail
    case weakPassword
    case userNotFound
    case wrongPassword
    case emailAlreadyInUse
    case networkError
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .invalidEmail:
            return "Please enter a valid email address."
        case .weakPassword:
            return "Password should be at least 6 characters."
        case .userNotFound:
            return "No account found with this email."
        case .wrongPassword:
            return "Incorrect password. Please try again."
        case .emailAlreadyInUse:
            return "This email is already registered."
        case .networkError:
            return "Network error. Please check your connection."
        case .unknown(let message):
            return message
        }
    }
}

@MainActor
class AuthService: ObservableObject {
    @Published var currentUser: Firebase.User?
    @Published var userProfile: UserProfile?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var authStateListener: AuthStateDidChangeListenerHandle?
    private let firebaseService = FirebaseService.shared

    init() {
        setupAuthStateListener()
    }

    deinit {
        if let listener = authStateListener {
            Auth.auth().removeStateDidChangeListener(listener)
        }
    }

    // MARK: - Auth State Listener

    private func setupAuthStateListener() {
        authStateListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                self?.currentUser = user
                self?.isAuthenticated = user != nil

                if let user = user {
                    await self?.fetchUserProfile(userId: user.uid)
                } else {
                    self?.userProfile = nil
                }
            }
        }
    }

    // MARK: - Sign In with Email

    func signIn(email: String, password: String) async throws {
        isLoading = true
        errorMessage = nil

        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            await fetchUserProfile(userId: result.user.uid)
            isLoading = false
        } catch let error as NSError {
            isLoading = false
            throw mapAuthError(error)
        }
    }

    // MARK: - Sign Up with Email

    func signUp(email: String, password: String, displayName: String) async throws {
        isLoading = true
        errorMessage = nil

        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)

            // Update display name
            let changeRequest = result.user.createProfileChangeRequest()
            changeRequest.displayName = displayName
            try await changeRequest.commitChanges()

            // Create user profile in Firestore
            let profile = UserProfile(
                id: result.user.uid,
                email: email,
                displayName: displayName,
                createdAt: Date()
            )

            try await createUserProfile(profile)
            isLoading = false
        } catch let error as NSError {
            isLoading = false
            throw mapAuthError(error)
        }
    }

    // MARK: - Sign In with Apple

    func signInWithApple(credential: ASAuthorizationAppleIDCredential) async throws {
        isLoading = true
        errorMessage = nil

        guard let token = credential.identityToken,
              let tokenString = String(data: token, encoding: .utf8) else {
            isLoading = false
            throw AuthError.unknown("Failed to get Apple ID token")
        }

        do {
            let firebaseCredential = OAuthProvider.credential(
                providerID: AuthProviderID.apple,
                idToken: tokenString,
                rawNonce: nil
            )

            let result = try await Auth.auth().signIn(with: firebaseCredential)

            // Check if user profile exists, if not create one
            let userExists = try await checkUserProfileExists(userId: result.user.uid)

            if !userExists {
                let displayName = credential.fullName.map {
                    "\($0.givenName ?? "") \($0.familyName ?? "")".trimmingCharacters(in: .whitespaces)
                } ?? result.user.displayName ?? "User"

                let profile = UserProfile(
                    id: result.user.uid,
                    email: result.user.email ?? "",
                    displayName: displayName,
                    photoURL: result.user.photoURL?.absoluteString,
                    createdAt: Date()
                )

                try await createUserProfile(profile)
            } else {
                await fetchUserProfile(userId: result.user.uid)
            }

            isLoading = false
        } catch let error as NSError {
            isLoading = false
            throw mapAuthError(error)
        }
    }

    // MARK: - Sign Out

    func signOut() throws {
        do {
            try Auth.auth().signOut()
            currentUser = nil
            userProfile = nil
            isAuthenticated = false
        } catch {
            throw AuthError.unknown("Failed to sign out")
        }
    }

    // MARK: - User Profile Management

    private func createUserProfile(_ profile: UserProfile) async throws {
        guard let userId = profile.id else { return }

        try await firebaseService.userDocument(for: userId)
            .setData(profile.toDictionary())
    }

    private func fetchUserProfile(userId: String) async {
        do {
            let document = try await firebaseService.userDocument(for: userId).getDocument()

            if document.exists,
               let data = document.data(),
               let profile = UserProfile.fromDictionary(data, id: userId) {
                self.userProfile = profile
            }
        } catch {
            print("Error fetching user profile: \(error.localizedDescription)")
        }
    }

    private func checkUserProfileExists(userId: String) async throws -> Bool {
        let document = try await firebaseService.userDocument(for: userId).getDocument()
        return document.exists
    }

    // MARK: - Error Mapping

    private func mapAuthError(_ error: NSError) -> AuthError {
        guard let authErrorCode = AuthErrorCode.Code(rawValue: error.code) else {
            return .unknown(error.localizedDescription)
        }

        switch authErrorCode {
        case .invalidEmail:
            return .invalidEmail
        case .weakPassword:
            return .weakPassword
        case .userNotFound:
            return .userNotFound
        case .wrongPassword:
            return .wrongPassword
        case .emailAlreadyInUse:
            return .emailAlreadyInUse
        case .networkError:
            return .networkError
        default:
            return .unknown(error.localizedDescription)
        }
    }

    // MARK: - Password Reset

    func resetPassword(email: String) async throws {
        isLoading = true
        errorMessage = nil

        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
            isLoading = false
        } catch let error as NSError {
            isLoading = false
            throw mapAuthError(error)
        }
    }
}
