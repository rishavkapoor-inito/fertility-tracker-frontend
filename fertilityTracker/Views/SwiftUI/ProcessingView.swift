//
//  ProcessingView.swift
//  fertilityTracker
//
//  Created by User on 29/09/25.
//

import SwiftUI

struct ProcessingView: View {
    @EnvironmentObject var flowVM: TestFlowViewModel

    var body: some View {
        VStack(spacing: 20) {
            if let res = flowVM.result {
                // Show result
                ResultSummaryView(test: res)
                    .environmentObject(flowVM)
            } else if let err = flowVM.errorMessage {
                // Show error
                Text(err)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding()
                Button(action: {
                    flowVM.isProcessingViewActive = false
                }) {
                    Text("Done")
                }
                .padding(.horizontal, 40)
            } else {
                // Show progress while processing
                Text(flowVM.processingStatus)
                    .font(.title)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                ProgressView(value: flowVM.progress)
                    .progressViewStyle(LinearProgressViewStyle())
                    .padding()
                
                Text("Processing... This may take up to 3 minutes")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
    }
}

struct ResultSummaryView: View {
    @EnvironmentObject var flowVM: TestFlowViewModel
    let test: TestModel
    
    var body: some View {
        VStack(spacing: 30) {
            // Fertility Rating Badge
            Text(test.fertility_rating?.rawValue.capitalized ?? "N/A")
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(.white)
                .padding(50)
                .background(color(for: test.fertility_rating))
                .clipShape(Circle())
            
            // Description below the badge
            Text("Your fertility rating is \(test.fertility_rating?.rawValue.capitalized ?? "N/A")")
                .font(.title2)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
            // Results
            VStack{
                if let results = test.results { ForEach(results.keys.sorted(), id: \.self) { key in if let value = results[key] { Text("\(key): \(String(format: "%.1f", value))") } } }
            }
            
            // Done button
            Button(action: {
                flowVM.isProcessingViewActive = false
            }) {
                Text("Done")
            }
            .padding(.horizontal, 40)
        }
        .padding()
    }
    
    func color(for rating: FertilityRating?) -> Color {
        switch rating {
        case .low: return .red
        case .high: return .orange
        case .peak: return .green
        default: return .gray
        }
    }
}


