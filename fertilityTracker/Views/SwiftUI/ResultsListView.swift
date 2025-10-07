//
//  ResultsListView.swift
//  fertilityTracker
//
//  Created by User on 26/09/25.
//

import SwiftUI
import Charts

struct TestSection: Identifiable {
    let id = UUID()
    let date: String
    let tests: [TestModel]
}


struct ResultsListView: View {
    @EnvironmentObject var resultsVM: ResultsViewModel
    @State private var selectedTab: String = "Results"
    
    private var sections: [TestSection] {
        let grouped = Dictionary(grouping: resultsVM.tests) { test in
            String(test.created_at.prefix(10)) // take only YYYY-MM-DD
        }
        return grouped.keys.sorted(by: >).map { date in
            TestSection(date: date, tests: grouped[date] ?? [])
        }
    }
    
    
    // Helper: Group tests by date string
    private var groupedTests: [String: [TestModel]] {
        Dictionary(grouping: resultsVM.tests) { test in
            String(test.created_at.prefix(10)) // assuming created_at is "YYYY-MM-DD..."
        }
    }
    
    // Sorted keys (dates)
    private var sortedDates: [String] {
        groupedTests.keys.sorted(by: >) // latest first
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Menu buttons
                Picker("", selection: $selectedTab) {
                    Text("All Results").tag("Results")
                    Text("Graph").tag("Graph")
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                ZStack {
                    if selectedTab == "Results" {
                        resultsList
                    } else {
                        ScrollView {
                                    graphView
                                        .frame(maxWidth: .infinity)
                                }
                    }
                    
                    if resultsVM.isLoading {
                        Loader()
                    }
                }
                Spacer()
            }
            .navigationTitle("Results")
            .onAppear { resultsVM.fetchTests() }
            if resultsVM.isLoading {
                Loader()
            }
        }
    }
    
    private var resultsList: some View{
        
            ZStack {
                List {
                    ForEach(sections) { section in
                        Section(header: Text(section.date).font(.headline)) {
                            ForEach(section.tests) { test in
                                NavigationLink(destination: ResultView(test: test)) {
                                    TestRow(test: test)
                                }
                            }
                        }
                    }
                }
                
                
            }
            
        
    }
    private var graphView: some View {
        let relevantTests = resultsVM.relevantTests
        
        return VStack{
            Chart {
                ForEach(relevantTests) { test in
                    if let date = parseDate(test.created_at),
                       let results = test.results {
                        ForEach(results.keys.sorted(), id: \.self) { key in
                            if let value = results[key] {
                                LineMark(
                                    x: .value("Date", dayOnly(from: date)),
                                    y: .value("Value", value),
                                    series: .value("Hormone", key)
                                )
                                .foregroundStyle(by: .value("Hormone", key))
                            }
                        }
                    }
                }
            }
            .chartYScale(domain: 0...40)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { value in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.day().month())
                }
            }
            .chartYAxis {
                AxisMarks(values: Array(stride(from: 0, through: 50, by: 5))) { value in
                    AxisGridLine()
                    AxisValueLabel()
                }
            }
            .frame(height: 300)
            .padding()
            
            
            Text("Note: This graph displays data for only the relevant tests for each date. For complete data see the results list.")
                .padding()
                .multilineTextAlignment(.leading)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundColor(Color.gray)
                .font(.body)
        }
        
    }
    
    
    func color(for rating: FertilityRating?) -> Color {
        switch rating {
        case .low: return .red
        case .high: return .orange
        case .peak: return .green
        default: return .gray
        }
    }
    
    private func dayOnly(from date: Date) -> Date {
        Calendar.current.startOfDay(for: date)
    }

    
    
    private func parseDate(_ isoString: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: isoString) ??
        ISO8601DateFormatter().date(from: isoString)
    }
}

struct TestRow: View {
    let test: TestModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(localTimeString(from: test.created_at))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text(test.fertility_rating?.rawValue.capitalized ?? "Pending")
                    .foregroundColor(color(for: test.fertility_rating))
                    .fontWeight(.semibold)
            }
            
            if let results = test.results {
                ForEach(results.keys.sorted(), id: \.self) { key in
                    HStack {
                        Text(key.uppercased())
                        Spacer()
                        if let value = results[key] {
                            Text(String(format: "%.1f", value)) // 1 decimal place
                        }
                    }
                    
                }
            }
        }
    }
    
    private func color(for rating: FertilityRating?) -> Color {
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
        outFormatter.dateFormat = "HH:mm"
        
        return outFormatter.string(from: date)
    }
}


#Preview {
    ResultsListView()
}
