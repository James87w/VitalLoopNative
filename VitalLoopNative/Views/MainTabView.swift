//
//  MainTabView.swift
//  VitalLoopNative
//
//  Created by James Wang on 2025-12-21.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeHubView()
                .tabItem {
                    Image(systemName: "house.fill")
                }
                .tag(0)
            
            TrainingHubView()
                .tabItem {
                    Image(systemName: "figure.run")
                }
                .tag(1)
            
            DietHubView()
                .tabItem {
                    Image(systemName: "fork.knife")
                }
                .tag(2)
            
            HealthHubView()
                .tabItem {
                    Image(systemName: "heart.text.square.fill")
                }
                .tag(3)
            
            ProfileHubView()
                .tabItem {
                    Image(systemName: "person.fill")
                }
                .tag(4)
        }
        .accentColor(.primary)
    }
}

#Preview {
    MainTabView()
}

