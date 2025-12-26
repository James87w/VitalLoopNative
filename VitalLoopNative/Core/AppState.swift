//
//  AppState.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-24.
//
//  ✅ App 全局状态机
//  控制 Splash -> Main 的流转

import Foundation

enum AppLifecycleState {
    case launching  // 显示 Splash，加载数据
    case running    // 显示主界面 (RootView)
}

@Observable
class AppState {
    var state: AppLifecycleState = .launching
    
    // 启动任务完成，切换到主页
    @MainActor
    func finishLaunch() {
        self.state = .running
    }
}