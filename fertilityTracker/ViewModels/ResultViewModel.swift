//
//  ResultViewModel.swift
//  fertilityTracker
//
//  Created by User on 29/09/25.
//

import Foundation
import Combine

final class ResultsViewModel: ObservableObject {
    @Published var tests: [TestModel] = []
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    @Published var relevantTests: [TestModel] = []

    private var cancellables = Set<AnyCancellable>()

    func fetchTests() {
        isLoading = true
        TestService.shared.listTests()
            .receive(on: DispatchQueue.main)
            .sink { completion in
                self.isLoading = false
                if case .failure(let err) = completion {
                    self.errorMessage = "\(err)"
                }
                self.relevantTests = self.tests.filter { $0.is_relevant == true }
                    .sorted { $0.created_at < $1.created_at }
            } receiveValue: { tests in
                self.isLoading = false
                self.tests = tests.sorted(by: { $0.created_at > $1.created_at })
            }
            .store(in: &cancellables)
    }
}
