//
//  ProfileView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-22.
//

import SwiftUI
import Auth // ✅ Add this to access User properties

struct ProfileView: View {
    @Environment(AuthViewModel.self) private var authViewModel
    @State private var showSignOutAlert: Bool = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.xxl) {
                    // Header Section
                    headerSection
                        .padding(.top, Theme.Spacing.xxl)
                    
                    // Settings Groups
                    settingsGroups
                        .padding(.horizontal, Theme.Spacing.base)
                    
                    // Sign Out Button
                    signOutButton
                        .padding(.horizontal, Theme.Spacing.base)
                        .padding(.bottom, Theme.Spacing.xxl)
                }
            }
            .background(Theme.background)
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.large)
        }
        .alert("Sign Out", isPresented: $showSignOutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Sign Out", role: .destructive) {
                handleSignOut()
            }
        } message: {
            Text("Are you sure you want to sign out?")
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: Theme.Spacing.lg) {
            if authViewModel.isAuthenticated {
                // Authenticated User Header
                authenticatedHeader
            } else if authViewModel.isGuest {
                // Guest Mode Header
                guestHeader
            } else {
                // Fallback (should not happen in normal flow)
                Text("Not authenticated")
                    .foregroundStyle(Theme.mutedForeground)
            }
        }
        .padding(.horizontal, Theme.Spacing.base)
    }
    
    private var authenticatedHeader: some View {
        VStack(spacing: Theme.Spacing.base) {
            // Avatar
            Image(systemName: "person.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(Theme.primary)
            
            // User Info
            VStack(spacing: Theme.Spacing.xs) {
                Text(authViewModel.currentUser?.email ?? "User")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
                
                // Member Badge
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 12))
                    Text("Member")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(Theme.primary)
                .padding(.horizontal, Theme.Spacing.base)
                .padding(.vertical, Theme.Spacing.xs)
                .background(
                    Capsule()
                        .fill(Theme.primary.opacity(0.15))
                )
            }
        }
    }
    
    private var guestHeader: some View {
        VStack(spacing: Theme.Spacing.base) {
            // Guest Avatar
            Image(systemName: "person.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(Theme.mutedForeground)
            
            // Guest Info
            VStack(spacing: Theme.Spacing.sm) {
                Text("Guest Mode")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.foreground)
                
                Text("Limited access. Sign up for full features.")
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundStyle(Theme.mutedForeground)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.base)
                
                // Sign Up Button
                Button(action: {
                    handleSignOutToSignUp()
                }) {
                    Text("Sign Up Now")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            RoundedRectangle(cornerRadius: Theme.Radius.button)
                                .fill(Theme.primary)
                        )
                }
                .buttonStyle(LoginButtonStyle())
                .padding(.horizontal, Theme.Spacing.xxl)
                .padding(.top, Theme.Spacing.sm)
            }
        }
    }
    
    // MARK: - Settings Groups
    
    private var settingsGroups: some View {
        VStack(spacing: Theme.Spacing.lg) {
            // Account Settings
            settingsSection(
                title: "Account Settings",
                items: [
                    SettingsItem(icon: "person.circle", title: "Edit Profile", action: {}),
                    SettingsItem(icon: "key.fill", title: "Change Password", action: {}),
                    SettingsItem(icon: "bell.fill", title: "Email Notifications", action: {})
                ]
            )
            
            // Preferences
            settingsSection(
                title: "Preferences",
                items: [
                    SettingsItem(icon: "ruler.fill", title: "Units", subtitle: "Metric", action: {}),
                    SettingsItem(icon: "bell.badge.fill", title: "Push Notifications", action: {})
                ]
            )
            
            // Support
            settingsSection(
                title: "Support",
                items: [
                    SettingsItem(icon: "questionmark.circle.fill", title: "Help Center", action: {}),
                    SettingsItem(icon: "envelope.fill", title: "Contact Us", action: {}),
                    SettingsItem(icon: "doc.text.fill", title: "Terms & Privacy", action: {})
                ]
            )
        }
    }
    
    private func settingsSection(title: String, items: [SettingsItem]) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.mutedForeground)
                .padding(.horizontal, Theme.Spacing.base)
                .padding(.top, Theme.Spacing.base)
            
            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    settingsRow(item: item)
                    
                    if index < items.count - 1 {
                        Divider()
                            .background(Theme.border.opacity(0.3))
                            .padding(.leading, Theme.Spacing.xxxl)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .fill(Theme.cardBackground.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.Radius.card)
                            .stroke(Theme.border.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }
    
    private func settingsRow(item: SettingsItem) -> some View {
        Button(action: item.action) {
            HStack(spacing: Theme.Spacing.base) {
                Image(systemName: item.icon)
                    .font(.system(size: 18))
                    .foregroundStyle(Theme.primary)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.foreground)
                    
                    if let subtitle = item.subtitle {
                        Text(subtitle)
                            .font(.system(size: 14, weight: .regular, design: .rounded))
                            .foregroundStyle(Theme.mutedForeground)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.mutedForeground)
            }
            .padding(Theme.Spacing.base)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Sign Out Button
    
    private var signOutButton: some View {
        Button(action: {
            showSignOutAlert = true
        }) {
            HStack {
                Image(systemName: "arrow.right.square.fill")
                    .font(.system(size: 18))
                
                Text("Sign Out")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.button)
                    .fill(Theme.destructive)
            )
        }
        .buttonStyle(LoginButtonStyle())
        .disabled(authViewModel.isLoading)
    }
    
    // MARK: - Actions
    
    private func handleSignOut() {
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        Task {
            do {
                try await authViewModel.signOut()
            } catch {
                print("❌ Sign out failed: \(error)")
            }
        }
    }
    
    private func handleSignOutToSignUp() {
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
        
        // Sign out to return to login screen
        Task {
            do {
                try await authViewModel.signOut()
            } catch {
                print("❌ Sign out failed: \(error)")
            }
        }
    }
}

// MARK: - Settings Item Model

struct SettingsItem {
    let icon: String
    let title: String
    let subtitle: String?
    let action: () -> Void
    
    init(icon: String, title: String, subtitle: String? = nil, action: @escaping () -> Void) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.action = action
    }
}

// MARK: - Preview

#Preview {
    ProfileView()
        .environment(AuthViewModel())
}

