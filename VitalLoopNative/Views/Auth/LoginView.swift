//
//  LoginView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//

import SwiftUI

struct LoginView: View {
    @Environment(AuthViewModel.self) private var authViewModel
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showPassword: Bool = false
    @State private var opacity: Double = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background: Dark mesh gradient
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
                        
                        // Primary Action Button
                        signInButton
                            .padding(.horizontal, Theme.Spacing.base)
                        
                        // Guest Entrance Button
                        guestButton
                            .padding(.horizontal, Theme.Spacing.base)
                        
                        // Sign Up Link
                        signUpLink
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
            
            Text("Your Personal Fitness Journey")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.mutedForeground)
        }
        .padding(.top, Theme.Spacing.xxxl)
    }
    
    // MARK: - Input Fields
    
    private var inputFieldsSection: some View {
        VStack(spacing: Theme.Spacing.lg) {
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
                        .textContentType(.password)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .submitLabel(.go)
                        .foregroundStyle(Theme.foreground)
                } else {
                    SecureField("Password", text: $password)
                        .textContentType(.password)
                        .submitLabel(.go)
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
        }
    }
    
    // MARK: - Primary Action Button
    
    private var signInButton: some View {
        Button(action: {
            handleSignIn()
        }) {
            HStack {
                Text("Sign In")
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
        .disabled(authViewModel.isLoading || email.isEmpty || password.isEmpty)
    }
    
    // MARK: - Guest Button
    
    private var guestButton: some View {
        Button(action: {
            handleGuestAccess()
        }) {
            Text("Continue as Guest")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.mutedForeground)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(authViewModel.isLoading)
    }
    
    // MARK: - Sign Up Link
    
    private var signUpLink: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Text("Don't have an account?")
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundStyle(Theme.mutedForeground)
            
            NavigationLink(destination: SignUpView()) {
                Text("Sign Up")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.primary)
            }
        }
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
                
                Text("Signing in...")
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
    
    // MARK: - Actions
    
    private func handleSignIn() {
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        // Dismiss keyboard
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        
        // Sign in
        Task {
            do {
                try await authViewModel.signIn(email: email, password: password)
            } catch {
                // Error is handled by authViewModel.errorMessage
                print("❌ Sign in failed: \(error)")
            }
        }
    }
    
    private func handleGuestAccess() {
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        authViewModel.enterAsGuest()
    }
}

// MARK: - Button Style

struct LoginButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Preview

#Preview {
    LoginView()
        .environment(AuthViewModel())
}

