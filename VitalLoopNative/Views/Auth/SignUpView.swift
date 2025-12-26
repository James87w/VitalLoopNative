//
//  SignUpView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//

import SwiftUI

struct SignUpView: View {
    @Environment(AuthViewModel.self) private var authViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var fullName: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var showPassword: Bool = false
    @State private var showConfirmPassword: Bool = false
    @State private var opacity: Double = 0
    @State private var validationError: String?
    
    var body: some View {
        ZStack {
            // Background: Dark mesh gradient (same as LoginView)
            backgroundGradient
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: Theme.Spacing.xxl) {
                    Spacer()
                        .frame(height: 60)
                    
                    // Logo Section
                    logoSection
                    
                    // Input Fields
                    inputFieldsSection
                        .padding(.horizontal, Theme.Spacing.base)
                    
                    // Validation Error
                    if let validationError = validationError {
                        validationErrorMessage(validationError)
                            .padding(.horizontal, Theme.Spacing.base)
                    }
                    
                    // Primary Action Button
                    createAccountButton
                        .padding(.horizontal, Theme.Spacing.base)
                    
                    // Back to Login Link
                    backToLoginLink
                        .padding(.horizontal, Theme.Spacing.base)
                    
                    // Error Message
                    if let errorMessage = authViewModel.errorMessage {
                        errorMessageView(errorMessage)
                            .padding(.horizontal, Theme.Spacing.base)
                    }
                    
                    Spacer()
                        .frame(height: 40)
                }
            }
            
            // Loading Overlay
            if authViewModel.isLoading {
                loadingOverlay
            }
        }
        .opacity(opacity)
        .onAppear {
            withAnimation(.easeIn(duration: 0.5)) {
                opacity = 1.0
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    // MARK: - Background
    
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Theme.background,
                Color(h: 222.2, s: 84, l: 8),
                Theme.background
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay {
            // Subtle mesh effect
            RadialGradient(
                colors: [
                    Theme.primary.opacity(0.1),
                    Color.clear
                ],
                center: .topTrailing,
                startRadius: 100,
                endRadius: 400
            )
        }
    }
    
    // MARK: - Logo Section
    
    private var logoSection: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Text("VitalLoop")
                .font(.system(size: 40, weight: .black, design: .rounded))
                .foregroundStyle(Theme.foreground)
            
            Text("Create Your Account")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.mutedForeground)
        }
        .padding(.top, Theme.Spacing.xxxl)
    }
    
    // MARK: - Input Fields
    
    private var inputFieldsSection: some View {
        VStack(spacing: Theme.Spacing.lg) {
            // Full Name Field
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: "person.fill")
                    .foregroundStyle(Theme.mutedForeground)
                    .frame(width: 20)
                
                TextField("Full Name", text: $fullName)
                    .textContentType(.name)
                    .autocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.next)
                    .foregroundStyle(Theme.foreground)
            }
            .padding(Theme.Spacing.base)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.button)
                    .fill(Theme.cardBackground.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.Radius.button)
                            .stroke(Theme.border.opacity(0.3), lineWidth: 1)
                    )
            )
            
            // Email Field
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: "envelope.fill")
                    .foregroundStyle(Theme.mutedForeground)
                    .frame(width: 20)
                
                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
                    .submitLabel(.next)
                    .foregroundStyle(Theme.foreground)
            }
            .padding(Theme.Spacing.base)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.button)
                    .fill(Theme.cardBackground.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.Radius.button)
                            .stroke(Theme.border.opacity(0.3), lineWidth: 1)
                    )
            )
            
            // Password Field
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: "lock.fill")
                    .foregroundStyle(Theme.mutedForeground)
                    .frame(width: 20)
                
                if showPassword {
                    TextField("Password", text: $password)
                        .textContentType(.newPassword)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .submitLabel(.next)
                        .foregroundStyle(Theme.foreground)
                } else {
                    SecureField("Password", text: $password)
                        .textContentType(.newPassword)
                        .submitLabel(.next)
                        .foregroundStyle(Theme.foreground)
                }
                
                Button(action: {
                    showPassword.toggle()
                }) {
                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                        .foregroundStyle(Theme.mutedForeground)
                        .frame(width: 20)
                }
            }
            .padding(Theme.Spacing.base)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.button)
                    .fill(Theme.cardBackground.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.Radius.button)
                            .stroke(Theme.border.opacity(0.3), lineWidth: 1)
                    )
            )
            
            // Confirm Password Field
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: "lock.fill")
                    .foregroundStyle(Theme.mutedForeground)
                    .frame(width: 20)
                
                if showConfirmPassword {
                    TextField("Confirm Password", text: $confirmPassword)
                        .textContentType(.newPassword)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .submitLabel(.go)
                        .foregroundStyle(Theme.foreground)
                } else {
                    SecureField("Confirm Password", text: $confirmPassword)
                        .textContentType(.newPassword)
                        .submitLabel(.go)
                        .foregroundStyle(Theme.foreground)
                }
                
                Button(action: {
                    showConfirmPassword.toggle()
                }) {
                    Image(systemName: showConfirmPassword ? "eye.slash.fill" : "eye.fill")
                        .foregroundStyle(Theme.mutedForeground)
                        .frame(width: 20)
                }
            }
            .padding(Theme.Spacing.base)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.button)
                    .fill(Theme.cardBackground.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.Radius.button)
                            .stroke(Theme.border.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }
    
    // MARK: - Validation Error Message
    
    private func validationErrorMessage(_ message: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(Theme.warning)
            
            Text(message)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Theme.warning)
        }
        .padding(Theme.Spacing.base)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.button)
                .fill(Theme.warning.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.button)
                        .stroke(Theme.warning.opacity(0.3), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Primary Action Button
    
    private var createAccountButton: some View {
        Button(action: {
            handleSignUp()
        }) {
            HStack {
                Text("Create Account")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.button)
                    .fill(Theme.primary)
            )
        }
        .buttonStyle(LoginButtonStyle())
        .disabled(authViewModel.isLoading || !isFormValid)
    }
    
    // MARK: - Back to Login Link
    
    private var backToLoginLink: some View {
        Button(action: {
            dismiss()
        }) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "arrow.left")
                    .font(.system(size: 14, weight: .medium))
                
                Text("Back to Sign In")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
            }
            .foregroundStyle(Theme.mutedForeground)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(authViewModel.isLoading)
    }
    
    // MARK: - Error Message
    
    private func errorMessageView(_ message: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(Theme.destructive)
            
            Text(message)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Theme.destructive)
        }
        .padding(Theme.Spacing.base)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.button)
                .fill(Theme.destructive.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.button)
                        .stroke(Theme.destructive.opacity(0.3), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Loading Overlay
    
    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
            
            VStack(spacing: Theme.Spacing.base) {
                ProgressView()
                    .scaleEffect(1.2)
                    .tint(Theme.primary)
                
                Text("Creating account...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Theme.foreground)
            }
            .padding(Theme.Spacing.xxl)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .fill(Theme.cardBackground)
                    .shadow(color: Theme.Shadow.strong, radius: 20, x: 0, y: 10)
            )
        }
    }
    
    // MARK: - Validation
    
    private var isFormValid: Bool {
        !fullName.isEmpty &&
        !email.isEmpty &&
        !password.isEmpty &&
        !confirmPassword.isEmpty &&
        password == confirmPassword &&
        password.count >= 6
    }
    
    // MARK: - Actions
    
    private func handleSignUp() {
        // Clear previous validation errors
        validationError = nil
        
        // Validate form
        guard !fullName.isEmpty else {
            validationError = "Please enter your full name"
            return
        }
        
        guard !email.isEmpty else {
            validationError = "Please enter your email"
            return
        }
        
        guard !password.isEmpty else {
            validationError = "Please enter a password"
            return
        }
        
        guard password.count >= 6 else {
            validationError = "Password must be at least 6 characters"
            return
        }
        
        guard password == confirmPassword else {
            validationError = "Passwords do not match"
            return
        }
        
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        // Dismiss keyboard
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        
        // Sign up
        Task {
            do {
                try await authViewModel.signUp(email: email, password: password, fullName: fullName)
            } catch {
                // Error is handled by authViewModel.errorMessage
                print("❌ Sign up failed: \(error)")
            }
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        SignUpView()
            .environment(AuthViewModel())
    }
}

