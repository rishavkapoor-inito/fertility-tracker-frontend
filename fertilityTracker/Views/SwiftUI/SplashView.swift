//
//  SplashView.swift
//  fertilityTracker
//
//  Created by User on 26/09/25.
//

import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            Color.white.edgesIgnoringSafeArea(.all)
            Text("fertility tracker")
                .font(.largeTitle)
                .foregroundColor(.black)
        }
    }
}

#Preview {
    SplashView()
}
