//
//  SupabaseManager.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import Foundation
import Supabase
import Auth

/// Supabase 管理器单例
/// 确保在首次访问前就锁定配置，消除运行时警告
final class SupabaseManager: @unchecked Sendable {
    nonisolated static let shared = SupabaseManager()
    
    // 使用 let 确保 client 在初始化时就被创建，配置被锁定
    // SupabaseClient 是 Sendable，不需要 nonisolated(unsafe) 修饰符
    let client: SupabaseClient?
    
    private init() {
        // 单例初始化：只初始化一次，确保线程安全
        // 从 Info.plist 或环境变量读取配置
        var supabaseURLString: String? = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String
        var supabaseKey: String? = Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String
        
        // 如果 Info.plist 中没有，尝试从环境变量读取
        if supabaseURLString == nil {
            supabaseURLString = ProcessInfo.processInfo.environment["SUPABASE_URL"]
        }
        if supabaseKey == nil {
            supabaseKey = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"]
        }
        
        // 如果都没有，使用默认值（开发环境）
        // 注意：生产环境应该移除默认值，强制配置
        if supabaseURLString == nil {
            supabaseURLString = "https://jqivbjdtgfjwyyiovmso.supabase.co"
        }
        if supabaseKey == nil {
            supabaseKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpxaXZiamR0Z2Zqd3l5aW92bXNvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU1NzMwMTIsImV4cCI6MjA4MTE0OTAxMn0.polBgFoE3VFY8zD7geVxMefe4H1UpUhnY_WBx5XKYjs"
        }
        
        // ✅ 使用类型推断 (.init) 来配置，绕过作用域解析错误
        // 确保配置在初始化时就被锁定
        // 注意：Supabase 默认使用 UserDefaults 进行本地会话持久化，无需显式指定 storage
        let options = SupabaseClientOptions(
            auth: .init(
                emitLocalSessionAsInitialSession: true // ✅ 这解决了紫色运行时警告
            )
        )
        
        // 初始化客户端 - 只在凭证有效时初始化
        if let urlString = supabaseURLString,
           let key = supabaseKey,
           !urlString.isEmpty,
           !key.isEmpty,
           let url = URL(string: urlString),
           url.scheme == "https" || url.scheme == "http" {
            // 立即创建 client，配置已锁定
            self.client = SupabaseClient(
                supabaseURL: url,
                supabaseKey: key,
                options: options
            )
            print("✅ Supabase client initialized successfully with AuthClient configuration (emitLocalSessionAsInitialSession: true)")
        } else {
            // 如果凭证无效，不初始化客户端，避免后续错误
            self.client = nil
            print("⚠️ Supabase credentials not configured or invalid.")
            print("   The app will continue to work in offline mode.")
        }
    }
    
    /// 检查网络连接是否可用
    nonisolated func isNetworkAvailable() -> Bool {
        // 简单的网络检查，实际项目中可以使用 Network 框架进行更详细的检查
        // 这里假设如果 client 存在就认为网络可用
        return client != nil
    }
}
