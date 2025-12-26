//
//  ProfileHubView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import SwiftUI

/// ProfileHubView 现在使用 ProfileView 作为主要内容
struct ProfileHubView: View {
    var body: some View {
        ProfileView()
    }
}

#Preview {
    ProfileHubView()
        .environment(AuthViewModel())
}

