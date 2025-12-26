//
//  DietHubView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import SwiftUI

struct DietHubView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 占位符内容
                    VStack(spacing: 16) {
                        Image(systemName: "fork.knife")
                            .font(.system(size: 60))
                            .foregroundColor(.orange)
                            .padding(.top, 40)
                        
                        Text("饮食管理")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("记录你的饮食和营养摄入")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                }
            }
            .navigationTitle("饮食")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

#Preview {
    DietHubView()
}

