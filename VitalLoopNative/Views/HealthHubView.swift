//
//  HealthHubView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import SwiftUI

struct HealthHubView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 占位符内容
                    VStack(spacing: 16) {
                        Image(systemName: "heart.text.square.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.red)
                            .padding(.top, 40)
                        
                        Text("健康数据")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("追踪你的健康指标和进度")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                }
            }
            .navigationTitle("健康")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

#Preview {
    HealthHubView()
}

