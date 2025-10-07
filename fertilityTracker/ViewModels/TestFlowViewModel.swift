//
//  TestFlowViewModel.swift
//  fertilityTracker
//
//  Created by User on 27/09/25.
//

import Foundation
import Combine
import UIKit

final class TestFlowViewModel: ObservableObject {
    @Published var capturedImage: UIImage?
    @Published var isUploading = false
    @Published var progress: Double = 0.0   
    @Published var processingStatus: String = "Not started"
    @Published var result: TestModel?
    @Published var errorMessage: String?
    @Published var isProcessingViewActive: Bool = false
    
    private var pollingNotStarted = true
    private var currentTestId: Int?
    private var cancellables = Set<AnyCancellable>()
    private var progressTimerCancellable: AnyCancellable?
    private var pollingTimerCancellable: AnyCancellable?
    private var startTime: Date?


    func startTestUpload() {
        guard let image = capturedImage else { return }
        isUploading = true
        processingStatus = "Test Processing"
        isProcessingViewActive = true
        progress = 0
        startTime = Date()
        result = nil
        errorMessage = nil
        pollingNotStarted = true
        
        // Cancel previous timers
        progressTimerCancellable?.cancel()
        pollingTimerCancellable?.cancel()
        
        // Start PROGRESS timer (always runs)
        progressTimerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self, let start = self.startTime else { return }
                let elapsed = Date().timeIntervalSince(start)
                self.progress = min(1.0, elapsed / 35.0)
                
                // If 35s pass and still no result: error
                if self.progress >= 1.0, self.result == nil {
                    self.progressTimerCancellable?.cancel()
                    self.processingStatus = "Result Pending Review"
                    self.isUploading = false
                    self.errorMessage = "No result received within expected time. Please check later in results list."
                }
                
                // Start polling at 20s
                if elapsed >= 20, self.currentTestId != nil, self.pollingNotStarted {
                    self.pollingNotStarted = false
                    self.processingStatus = "Fetching Results..."
                    self.startPolling()
                }
            }
        
        // Start UPLOAD
        TestService.shared.startTest(with: image)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let err) = completion {
                    self.errorMessage = "Upload failed: \(err)"
                    self.isUploading = false
                    self.processingStatus = "Result Pending Review"
                    self.progressTimerCancellable?.cancel()
                    self.pollingTimerCancellable?.cancel()
                }
            } receiveValue: { [weak self] resp in
                self?.currentTestId = resp.testId
            }
            .store(in: &cancellables)
    }



    private func startPolling() {
        guard let testId = currentTestId else { return }

        // Cancel old polling
        pollingTimerCancellable?.cancel()
        
        pollingTimerCancellable = Timer.publish(every: 5, on: .main, in: .common)
            .autoconnect()
            .flatMap { _ in
                TestService.shared.fetchTest(id: testId)
                    .catch { _ in Empty<TestModel, Never>() }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] test in
                guard let self = self else { return }
                let hasValidResult = (test.fertility_rating != nil) ||
                                                 (test.results != nil && !(test.results?.isEmpty ?? true))
                            
                            if hasValidResult {
                                self.result = test
                                self.processingStatus = test.status == "success" ? "Completed" : "Result Pending Review"
                                self.isUploading = false
                                self.pollingTimerCancellable?.cancel()
                                self.progressTimerCancellable?.cancel()
                            } else {
                                // Keep polling, don’t show result yet
                                self.processingStatus = "Fetching Results..."
                            }
            }
    }


}



