//
//  AuthViewModel.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import Foundation
import Supabase
import Observation

@Observable
@MainActor
final class AuthViewModel {
    var isAuthenticated: Bool = false
    var isGuest: Bool = false
    var currentUser: User?
    var isLoading: Bool = false
    var errorMessage: String?
    
    private let supabase: SupabaseClient?
    
    init() {
        self.supabase = SupabaseManager.shared.client
        // 延迟检查认证状态，等待 Supabase Auth 完成本地会话恢复
        // 这可以减少 "Initial session emitted after attempting to refresh" 警告
        Task { @MainActor in
            // 等待一小段时间，让 Supabase Auth 完成本地会话恢复和刷新
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1秒
            await checkAuthStatus()
        }
    }
    
    /// 进入访客模式（跳过登录，仅本地使用）
    /// 状态：isGuest = true, isAuthenticated = false, currentUser = nil
    func enterAsGuest() {
        self.isGuest = true
        self.isAuthenticated = false
        self.currentUser = nil
        self.errorMessage = nil
        print("✅ Entered Guest mode (local-only access)")
    }
    
    /// 检查当前认证状态（用于手动刷新）
    /// ✅ 强制刷新会话，确保同步可以正常工作
    func checkAuthStatus() async {
        guard let supabase = supabase else {
            isAuthenticated = false
            isGuest = false
            print("⚠️ Auth check skipped: Supabase not configured")
            return
        }
        
        do {
            // ✅ 强制获取会话（这会触发 Supabase 的本地会话恢复和刷新）
            let session = try await supabase.auth.session
            // 检查会话是否过期（根据警告要求）
            if session.isExpired {
                self.isAuthenticated = false
                self.isGuest = false
                self.currentUser = nil
                print("⚠️ Session is expired")
            } else {
                self.currentUser = session.user
                self.isAuthenticated = true
                self.isGuest = false // 如果已认证，则不是访客模式
                print("✅ Auth status restored: User authenticated (\(session.user.email ?? "no email"))")
            }
        } catch {
            // 如果没有会话，用户未登录
            self.isAuthenticated = false
            self.isGuest = false
            self.currentUser = nil
            print("ℹ️ No active session found (user not logged in)")
        }
    }
    
    /// 使用邮箱和密码登录
    func signIn(email: String, password: String) async throws {
        guard let supabase = supabase else {
            throw AuthError.supabaseNotConfigured
        }
        
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            // No more casting needed as session is definitively 'Session'
            let session = try await supabase.auth.signIn(email: email, password: password)
            
            self.currentUser = session.user
            if session.isExpired {
                // Handle expiration logic
                self.isAuthenticated = false
                self.isGuest = false
                self.currentUser = nil
                throw AuthError.sessionExpired
            } else {
                self.isAuthenticated = true
                self.isGuest = false // 登录成功，退出访客模式
            }
        } catch {
            self.errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// 注册新用户
    func signUp(email: String, password: String, fullName: String) async throws {
        guard let supabase = supabase else {
            throw AuthError.supabaseNotConfigured
        }
        
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            // 准备用户元数据
            // Supabase Swift SDK 接受 [String: AnyJSON] 或 [String: String] 格式
            let metadata: [String: AnyJSON] = [
                "full_name": .string(fullName)
            ]
            
            // Treat the result as an AuthResponse wrapper
            let response = try await supabase.auth.signUp(
                email: email,
                password: password,
                data: metadata // ✅ 传递元数据
            )
            
            // Access user and session status through the AuthResponse structure
            self.currentUser = response.session?.user ?? response.user
            if response.session?.isExpired ?? true {
                // logic for handling expired or initial session
                self.isAuthenticated = false
                self.isGuest = false
                self.currentUser = nil
                throw AuthError.sessionExpired
            } else {
                self.isAuthenticated = true
                self.isGuest = false // 注册成功，退出访客模式
            }
        } catch {
            self.errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// 登出
    /// 重置所有认证状态，包括访客模式
    func signOut() async throws {
        guard let supabase = supabase else {
            throw AuthError.supabaseNotConfigured
        }
        
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            try await supabase.auth.signOut()
            // 重置所有状态
            self.currentUser = nil
            self.isAuthenticated = false
            self.isGuest = false
        } catch {
            self.errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// 获取当前用户 ID
    var currentUserId: String? {
        return currentUser?.id.uuidString
    }
}

enum AuthError: LocalizedError {
    case supabaseNotConfigured
    case sessionExpired
    
    var errorDescription: String? {
        switch self {
        case .supabaseNotConfigured:
            return "Supabase 未配置。请检查 SupabaseManager 配置。"
        case .sessionExpired:
            return "会话已过期，请重新登录。"
        }
    }
}

