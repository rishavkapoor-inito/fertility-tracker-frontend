//
//  ResultView.swift
//  fertilityTracker
//
//  Created by User on 29/09/25.
//

import SwiftUI

struct ResultView: View {
    let test: TestModel

        var body: some View {
            VStack(spacing: 16) {
                Text("Test Result")
                    .font(.title)
                Text("Fertility Rating: \(test.fertility_rating?.rawValue.capitalized ?? "Pending")")
                    .font(.headline)
                    .foregroundColor(color(for: test.fertility_rating))
                Text("Test Time: \(localTimeString(from: test.created_at))")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                if let results = test.results {
                    ForEach(results.keys.sorted(), id: \.self) { key in
                        HStack {
                            Text(key.uppercased())
                            Spacer()
                            Text("\(results[key] ?? 0)")
                        }
                    }
                }
                Spacer()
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
    
    private func localTimeString(from dateTime: String) -> String {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            
            // Try parse date
            guard let date = formatter.date(from: dateTime) ??
                    ISO8601DateFormatter().date(from: dateTime) else {
                return dateTime
            }
            
            // Add 5h30m for IST
            let ist = TimeZone(secondsFromGMT: 19800)! // 5h30m = 19800s
            let outFormatter = DateFormatter()
            outFormatter.timeZone = ist
            outFormatter.dateFormat = "HH:mm, dd MMM yyyy" // you can customize format
            
            return outFormatter.string(from: date)
        }
}


