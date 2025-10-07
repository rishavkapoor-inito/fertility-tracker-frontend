//
//  TakeTestEntryView.swift
//  fertilityTracker
//
//  Created by User on 26/09/25.
//


import SwiftUI
import Combine

struct TakeTestEntryView: View {
    @EnvironmentObject var flowVM: TestFlowViewModel
    @State private var showPicker = false
    var body: some View {
        NavigationStack{
            VStack {
                Spacer()
                
                
                Button(action:{showPicker=true}){
                    Text("Start Test")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(red: 0/255, green: 174/255, blue: 204/255))
                        .foregroundColor(.white)
                        .cornerRadius(25)
                }
                
                
                
                
                Spacer()
            }
            .padding()
            .navigationTitle("Take Test")
            .sheet(isPresented: $showPicker) {
#if targetEnvironment(simulator)
                ImagePicker(sourceType: .photoLibrary) { image in
                    flowVM.capturedImage = image
                    
                    flowVM.startTestUpload()
                }
#else
                ImagePicker(sourceType: .camera) { image in
                    flowVM.capturedImage = image
                    
                    flowVM.startTestUpload()
                }
#endif
                
            }
            .fullScreenCover(isPresented: $flowVM.isProcessingViewActive) {
                ProcessingView()
                    .environmentObject(flowVM)
                    .interactiveDismissDisabled(true) // blocks going back
            }
            
        }
    }
    
    
    
}

#Preview {
    TakeTestEntryView()
}
