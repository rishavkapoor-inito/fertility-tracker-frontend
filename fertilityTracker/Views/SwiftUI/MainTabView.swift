//
//  MainTabView.swift
//  fertilityTracker
//
//  Created by User on 26/09/25.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 1
    @StateObject var flowVM = TestFlowViewModel()
    @StateObject var resultsVM = ResultsViewModel()
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ResultsListView()
                .environmentObject(resultsVM)
                .tabItem { Label("Results", systemImage: "list.bullet") }
                .tag(0)
            
            TakeTestEntryView()
                .environmentObject(flowVM)
                .tabItem { Label("Home", systemImage: "house") }
                .tag(1)
            
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person") }
                .tag(2)
            
            
            
            
        }
    }
}

#Preview {
    MainTabView()
}
